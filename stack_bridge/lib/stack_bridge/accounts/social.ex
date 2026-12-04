defmodule StackBridge.Accounts.Social do
  @moduledoc "Maps validated provider claims to accounts without silently merging matching emails."
  alias StackBridge.{Accounts, Repo}
  alias StackBridge.Accounts.{Identity, Scope, User, Profile}

  @doc "Logs in a stable identity, creates a new account, or explicitly links a recently authenticated account."
  def authenticate(provider, claims, scope \\ nil) do
    with true <- provider in ~w(google github microsoft),
         {:ok, subject} <- subject(provider, claims) do
      identity =
        Repo.get_by(Identity, provider: provider, subject: subject) |> Repo.preload(:user)

      resolve(identity, provider, subject, claims, scope)
    else
      _ -> {:error, :invalid_identity}
    end
  end

  # Microsoft subjects are scoped by validated tenant, avoiding cross-issuer ambiguity.
  defp subject("microsoft", %{"tid" => tenant, "sub" => sub})
       when is_binary(tenant) and is_binary(sub) and byte_size(sub) > 0,
       do: {:ok, tenant <> ":" <> sub}

  # Numeric GitHub subjects are normalized after their trusted API response.
  defp subject(provider, %{"sub" => sub})
       when provider in ~w(google github) and (is_binary(sub) or is_integer(sub)) do
    value = to_string(sub)
    if value != "", do: {:ok, value}, else: {:error, :invalid_subject}
  end

  # Missing or malformed claims cannot create an account or link an identity.
  defp subject(_, _), do: {:error, :invalid_subject}

  # Explicit linking requires recent authentication; email matching is irrelevant here.
  defp resolve(identity, provider, subject, claims, %Scope{user: user}) do
    cond do
      not Accounts.sudo_mode?(user) -> {:error, :reauthenticate}
      identity && identity.user_id != user.id -> {:error, :already_linked}
      identity -> refresh_photo(identity, provider, claims, user)
      true -> insert_identity(user, provider, subject, claims)
    end
  end

  # An identity only authenticates its recorded owner, never another matching email.
  defp resolve(%Identity{user: user} = identity, provider, _, claims, nil) do
    with {:ok, user} <- refresh_photo(identity, provider, claims, user), do: confirmed(user)
  end

  # Creating a new provider account and its identity is a single transaction.
  defp resolve(nil, provider, subject, claims, nil) do
    Repo.transact(fn ->
      attrs = %{"email" => Map.get(claims, "email")}

      cond do
        not is_binary(attrs["email"]) ->
          {:error, :missing_email}

        Accounts.get_user_by_email(attrs["email"]) ->
          {:error, :use_email_login}

        true ->
          changeset = User.email_changeset(%User{}, attrs)
          # Import a bounded display name only on creation; later sign-ins preserve user edits.
          name = claims["name"]

          changeset =
            if is_binary(name),
              do: Ecto.Changeset.put_change(changeset, :name, String.slice(name, 0, 100)),
              else: changeset

          changeset =
            if claims["email_verified"] == true,
              do: Ecto.Changeset.put_change(changeset, :confirmed_at, DateTime.utc_now(:second)),
              else: changeset

          with {:ok, user} <- Repo.insert(changeset),
               {:ok, _} <- Repo.insert(identity_changeset(user, provider, subject, claims)) do
            {:ok, user}
          end
      end
    end)
    |> case do
      {:ok, user} -> confirmed(user)
      error -> error
    end
  end

  # An unverified provider email must be confirmed through the application's email flow.
  defp confirmed(%User{confirmed_at: nil} = user), do: {:error, {:confirm_email, user}}
  # Verified identities enter the same revocable application session flow as email login.
  defp confirmed(user), do: {:ok, user}

  # A database uniqueness constraint closes concurrent linking races.
  defp insert_identity(user, provider, subject, claims) do
    case Repo.insert(identity_changeset(user, provider, subject, claims)) do
      {:ok, _} -> {:ok, user}
      error -> error
    end
  end

  # Photo claims are untrusted URLs even after identity validation; restrict image hosts.
  defp identity_changeset(user, provider, subject, claims) do
    Identity.changeset(user, provider, subject)
    |> Ecto.Changeset.put_change(:avatar_url, Profile.provider_photo(provider, claims["picture"]))
  end

  # Refresh provider artwork without changing the selected avatar or stored display name.
  defp refresh_photo(identity, provider, claims, user) do
    changes = [avatar_url: Profile.provider_photo(provider, claims["picture"])]
    # The photo field is internal binary output from our Graph fetch, never a provider URL.
    photo = claims[:microsoft_photo]

    changes =
      if provider == "microsoft" and valid_photo?(photo),
        do: Keyword.put(changes, :avatar_photo, photo),
        else: changes

    identity
    |> Ecto.Changeset.change(changes)
    |> Repo.update()
    |> case do
      {:ok, _} -> {:ok, user}
      error -> error
    end
  end

  # Keep imported JPEGs bounded and inert; Graph fetches use a fixed endpoint and no redirects.
  defp valid_photo?(<<255, 216, 255, _::binary>> = photo),
    do: byte_size(photo) <= 300_000 and String.ends_with?(photo, <<255, 217>>)

  # Missing/failed imports retain the prior photo instead of breaking social sign-in.
  defp valid_photo?(_), do: false
end
