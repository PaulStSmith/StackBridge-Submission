defmodule StackBridge.Accounts.Identity do
  @moduledoc "A stable OAuth identity owned by one account; provider tokens are deliberately not stored."
  use Ecto.Schema
  import Ecto.Changeset

  schema "user_identities" do
    field :avatar_photo, :binary, redact: true
    field :avatar_url, :string
    field :provider, :string
    field :subject, :string, redact: true
    belongs_to :user, StackBridge.Accounts.User
    timestamps(type: :utc_datetime)
  end

  @doc "Builds an identity from server-validated claims and a trusted account ID."
  def changeset(user, provider, subject) do
    %__MODULE__{}
    |> change(user_id: user.id, provider: provider, subject: subject)
    |> validate_required([:user_id, :provider, :subject])
    |> validate_length(:subject, max: 500)
    |> unique_constraint([:provider, :subject])
    |> unique_constraint([:user_id, :provider])
    |> foreign_key_constraint(:user_id)
  end
end
