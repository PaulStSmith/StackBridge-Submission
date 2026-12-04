defmodule StackBridge.Accounts.SocialTest do
  use StackBridge.DataCase
  alias StackBridge.{Accounts, Repo}
  alias StackBridge.Accounts.{Social, Identity, Scope}
  import StackBridge.AccountsFixtures

  test "verified social identities create and revisit one account without retained tokens" do
    claims = %{
      "sub" => "google-subject",
      "email" => unique_user_email(),
      "email_verified" => true
    }

    assert {:ok, user} = Social.authenticate("google", claims)
    assert user.confirmed_at

    assert {:ok, same} =
             Social.authenticate("google", %{claims | "email" => "changed@example.com"})

    assert same.id == user.id
    assert Repo.aggregate(Identity, :count) == 1
  end

  test "matching emails never merge accounts without an explicit authenticated link" do
    user = user_fixture()
    claims = %{"sub" => "github-subject", "email" => user.email, "email_verified" => true}
    assert {:error, :use_email_login} = Social.authenticate("github", claims)
    user = %{user | authenticated_at: DateTime.utc_now(:second)}
    assert {:ok, linked} = Social.authenticate("github", claims, Scope.for_user(user))
    assert linked.id == user.id
    assert {:ok, signed_in} = Social.authenticate("github", claims)
    assert signed_in.id == user.id
    other = user_fixture() |> Map.put(:authenticated_at, DateTime.utc_now(:second))

    assert {:error, :already_linked} =
             Social.authenticate("github", claims, Scope.for_user(other))

    assert {:error, :reauthenticate} =
             Social.authenticate(
               "google",
               claims,
               Scope.for_user(%{user | authenticated_at: nil})
             )
  end

  test "Microsoft unverified emails require confirmation and include tenant in identity" do
    claims = %{"sub" => "ms-subject", "tid" => "tenant-a", "email" => unique_user_email()}
    assert {:error, {:confirm_email, user}} = Social.authenticate("microsoft", claims)
    assert user.confirmed_at == nil
    assert Repo.get_by!(Identity, provider: "microsoft").subject == "tenant-a:ms-subject"
    assert {:error, {:confirm_email, _}} = Social.authenticate("microsoft", claims)

    assert {:error, :invalid_identity} =
             Social.authenticate("microsoft", Map.delete(claims, "tid"))

    assert {:error, :invalid_identity} = Social.authenticate("invented", claims)
    assert Accounts.get_user_by_email(String.upcase(user.email)).id == user.id
  end
end
