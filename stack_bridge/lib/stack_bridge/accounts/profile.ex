defmodule StackBridge.Accounts.Profile do
  @moduledoc "Account-scoped profile edits and explicit, privacy-conscious avatar selection."
  import Ecto.Query
  import Ecto.Changeset, except: [change: 2]
  alias StackBridge.Accounts.{Identity, Scope, User}
  alias StackBridge.Repo

  @doc "List only the authenticated account's connected providers."
  def identities(%Scope{user: user}),
    do: Repo.all(from i in Identity, where: i.user_id == ^user.id)

  @doc "Build a name-only changeset; email and credentials use their separate verified flows."
  def change(user, attrs \\ %{}) do
    user
    |> cast(attrs, [:name])
    |> update_change(:name, &trim_name/1)
    |> validate_length(:name, max: 100)
  end

  # Ecto casts blank optional names to nil before normalization.
  defp trim_name(nil), do: nil
  # Strip surrounding whitespace without requiring a legal or public name.
  defp trim_name(name), do: String.trim(name)

  @doc "Persist an optional display name for the current account only."
  def update(%Scope{user: user}, attrs), do: user |> change(attrs) |> Repo.update()

  @doc "Validate name and email together without requiring an unchanged email to change."
  def details_changeset(user, attrs \\ %{}) do
    name = change(user, attrs)
    email = User.email_changeset(user, attrs, validate_unique: false)
    email = if get_change(email, :email), do: User.email_changeset(user, attrs), else: email
    merge(name, email)
  end

  @doc "Save a name and queue a verified email change; the active address remains unchanged."
  def save_details(
        %Scope{user: user},
        attrs,
        confirmation_url,
        deliver \\ &StackBridge.Accounts.deliver_user_update_email_instructions/3
      ) do
    changeset = details_changeset(user, attrs)

    if changeset.valid? do
      # SMTP is queued inside this short transaction so a reported delivery failure rolls
      # back the name and token changes. External delivery itself is not transactional.
      Repo.transact(fn ->
        with {:ok, saved} <- user |> change(%{name: get_field(changeset, :name)}) |> Repo.update(),
             {:ok, pending} <-
               request_email(saved, get_change(changeset, :email), confirmation_url, deliver) do
          {:ok, %{user: saved, pending_email: pending}}
        end
      end)
    else
      {:error, changeset}
    end
  end

  # Name-only saves neither send email nor invalidate an already requested email change.
  defp request_email(_user, nil, _confirmation_url, _deliver), do: {:ok, nil}

  # A newer request invalidates older confirmation links for the same active email.
  defp request_email(user, email, confirmation_url, deliver) do
    context = "change:#{user.email}"

    Repo.delete_all(
      from t in StackBridge.Accounts.UserToken,
        where: t.user_id == ^user.id and t.context == ^context
    )

    case deliver.(
           %{user | email: email},
           user.email,
           confirmation_url
         ) do
      {:ok, _} -> {:ok, email}
      _ -> {:error, :email_delivery}
    end
  end

  @doc "Find this account's newest unexpired email-change request after reload."
  def pending_email(%Scope{user: user}) do
    context = "change:#{user.email}"

    Repo.one(
      from t in StackBridge.Accounts.UserToken,
        where: t.user_id == ^user.id and t.context == ^context and t.inserted_at > ago(7, "day"),
        order_by: [desc: t.inserted_at, desc: t.id],
        limit: 1,
        select: t.sent_to
    )
  end

  @doc "Select initials, opt-in Gravatar, an existing crop, or a connected provider's available photo."
  def select_avatar(%Scope{user: user} = scope, source) do
    available =
      for i <- identities(scope), i.avatar_url != nil or i.avatar_photo != nil, do: i.provider

    if source in ["initials", "gravatar"] or source in available or
         (source == "upload" and user.avatar_png != nil) do
      # Switching away from an upload removes the old image, rather than retaining unused photos.
      user
      |> Ecto.Changeset.change(
        avatar_source: source,
        avatar_png: if(source == "upload", do: user.avatar_png)
      )
      |> Repo.update()
    else
      {:error, :unavailable_avatar}
    end
  end

  @doc "Store only a bounded 256-pixel PNG crop, never a file path or original image."
  def save_crop(%Scope{user: user}, "data:image/png;base64," <> encoded)
      when byte_size(encoded) <= 400_000 do
    # PNG-only data URIs cannot introduce active SVG/HTML. Dimension and size limits bound
    # database/rendering costs; the browser re-encodes the source to remove original metadata.
    with {:ok, png} <- Base.decode64(encoded),
         <<137, 80, 78, 71, 13, 10, 26, 10, 13::32, "IHDR", 256::32, 256::32, _::binary>> <- png,
         true <- byte_size(png) <= 300_000,
         {:ok, png} <- normalize_png(png) do
      user |> Ecto.Changeset.change(avatar_source: "upload", avatar_png: png) |> Repo.update()
    else
      _ -> {:error, :invalid_crop}
    end
  end

  # Malformed or oversized event payloads never become stored avatar content.
  def save_crop(_scope, _data), do: {:error, :invalid_crop}

  # Retain only critical image chunks with valid CRCs; forged ancillary metadata is discarded.
  defp normalize_png(<<signature::binary-size(8), rest::binary>>) do
    with {:ok, chunks} <- png_chunks(rest, [], false),
         do: {:ok, signature <> IO.iodata_to_binary(chunks)}
  end

  # The first chunk must describe a non-interlaced 8-bit RGB/RGBA crop of the fixed size.
  defp png_chunks(
         <<13::32, "IHDR", 256::32, 256::32, 8, color, 0, 0, 0, crc::32, rest::binary>>,
         [],
         false
       )
       when color in [2, 6] do
    data = <<256::32, 256::32, 8, color, 0, 0, 0>>
    chunk = <<13::32, "IHDR", data::binary, crc::32>>

    if :erlang.crc32("IHDR" <> data) == crc,
      do: png_chunks(rest, [chunk], false),
      else: {:error, :invalid_crop}
  end

  # Require image bytes and an exact terminal IEND; appended payloads are not accepted.
  defp png_chunks(<<0::32, "IEND", 174, 66, 96, 130>>, chunks, true),
    do: {:ok, Enum.reverse(chunks) ++ [<<0::32, "IEND", 174, 66, 96, 130>>]}

  # Check each chunk boundary/CRC before retaining IDAT or discarding optional metadata.
  defp png_chunks(
         <<size::32, kind::binary-size(4), data::binary-size(size), crc::32, rest::binary>>,
         [_ | _] = chunks,
         seen
       ) do
    cond do
      :erlang.crc32(kind <> data) != crc ->
        {:error, :invalid_crop}

      kind == "IDAT" and size > 0 ->
        png_chunks(rest, [<<size::32, kind::binary, data::binary, crc::32>> | chunks], true)

      # The PNG ancillary bit marks optional chunks; do not persist source metadata.
      :binary.at(kind, 0) in ?a..?z ->
        png_chunks(rest, chunks, seen)

      true ->
        {:error, :invalid_crop}
    end
  end

  # Truncation, duplicate headers and unsupported critical chunks all fail closed.
  defp png_chunks(_, _, _), do: {:error, :invalid_crop}

  @doc "Resolve the selected image; external requests occur only after explicit selection."
  def avatar_url(%User{avatar_source: "upload", avatar_png: png}) when is_binary(png),
    do: "data:image/png;base64," <> Base.encode64(png)

  # Gravatar uses the current normalized email; no request is made for the initials default.
  def avatar_url(%User{avatar_source: "gravatar", email: email}) do
    hash =
      :crypto.hash(:sha256, String.downcase(String.trim(email))) |> Base.encode16(case: :lower)

    "https://www.gravatar.com/avatar/#{hash}?s=256&d=mp"
  end

  # Connected provider URLs are admitted at ingestion, never entered as arbitrary user URLs.
  def avatar_url(%User{avatar_source: source} = user)
      when source in ~w(google github microsoft) do
    case Repo.get_by(Identity, user_id: user.id, provider: source) do
      nil ->
        nil

      %{avatar_photo: photo} when is_binary(photo) ->
        "data:image/jpeg;base64," <> Base.encode64(photo)

      identity ->
        identity.avatar_url
    end
  end

  # Missing photos, old accounts and explicit initials selection all have a local fallback.
  def avatar_url(_user), do: nil

  @doc "Produce at most two readable initials without exposing an email in image requests."
  def initials(user) do
    (user.name || user.email)
    |> String.split(~r/\s+/, trim: true)
    |> Enum.take(2)
    |> Enum.map_join(&(&1 |> String.first() |> String.upcase()))
  end

  @doc "Accept bounded HTTPS photo URLs only from the provider's established image host."
  def provider_photo(provider, url) when is_binary(url) and byte_size(url) <= 2048 do
    uri = URI.parse(url)

    allowed =
      case provider do
        "google" ->
          uri.host == "lh3.googleusercontent.com" or uri.host == "lh4.googleusercontent.com" or
            uri.host == "lh5.googleusercontent.com" or uri.host == "lh6.googleusercontent.com"

        "github" ->
          uri.host == "avatars.githubusercontent.com"

        _ ->
          false
      end

    if allowed and uri.scheme == "https" and is_nil(uri.userinfo) and uri.port == 443, do: url
  end

  # Microsoft basic OIDC may not supply a photo; do not request extra Graph permissions.
  def provider_photo(_provider, _url), do: nil
end
