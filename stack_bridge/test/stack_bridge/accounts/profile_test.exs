defmodule StackBridge.Accounts.ProfileTest do
  use StackBridge.DataCase
  import StackBridge.AccountsFixtures
  alias StackBridge.Accounts.{Profile, Scope, Social}
  alias StackBridge.Accounts

  test "failed email delivery rolls back name changes and retains the active email" do
    user = user_fixture()
    scope = Scope.for_user(user)
    # Replace only the delivery boundary to verify rollback without a network outage.
    failed_delivery = fn _user, _old, _url -> {:error, :smtp_unavailable} end

    assert {:error, :email_delivery} =
             Profile.save_details(
               scope,
               %{"name" => "Unsaved", "email" => unique_user_email()},
               & &1,
               failed_delivery
             )

    assert Accounts.get_user!(user.id).name == nil
    assert Accounts.get_user!(user.id).email == user.email
    assert Profile.pending_email(scope) == nil
  end

  test "only the newest requested email can be confirmed and the account ID stays the same" do
    user = user_fixture()
    scope = Scope.for_user(user)
    ref = make_ref()
    # Capture synthetic tokens at URL generation; only the local test mailer receives messages.
    url = fn token ->
      send(self(), {ref, token})
      "https://example.test/confirm/" <> token
    end

    assert {:ok, _} =
             Profile.save_details(
               scope,
               %{"name" => "First", "email" => unique_user_email()},
               url
             )

    assert_received {^ref, first}
    email = unique_user_email()
    assert {:ok, _} = Profile.save_details(scope, %{"name" => "Second", "email" => email}, url)
    assert_received {^ref, second}
    assert Profile.pending_email(scope) == email
    assert {:error, _} = Accounts.update_user_email(user, first)
    assert {:ok, updated} = Accounts.update_user_email(user, second)
    assert updated.id == user.id
    assert Accounts.get_user!(user.id).email == email
    assert Accounts.get_user!(user.id).name == "Second"
  end

  test "name changes preserve credentials and cannot target another account" do
    user = user_fixture()
    other = user_fixture()

    {:ok, updated} =
      Profile.update(Scope.for_user(user), %{
        "name" => "  Ada Lovelace ",
        "email" => other.email,
        "id" => other.id
      })

    assert updated.name == "Ada Lovelace"
    assert updated.email == user.email
    assert Accounts.get_user!(other.id).name == nil

    assert {:error, _} =
             Profile.update(Scope.for_user(updated), %{"name" => String.duplicate("a", 101)})

    assert {:ok, %{name: nil}} = Profile.update(Scope.for_user(updated), %{"name" => ""})
  end

  test "external pictures require explicit selection and provider-owned URLs" do
    user = user_fixture()
    scope = Scope.for_user(%{user | authenticated_at: DateTime.utc_now(:second)})
    assert Profile.avatar_url(user) == nil
    assert {:error, :unavailable_avatar} = Profile.select_avatar(scope, "google")

    assert {:ok, _} =
             Social.authenticate(
               "google",
               %{
                 "sub" => "profile-google",
                 "picture" => "https://lh3.googleusercontent.com/photo"
               },
               scope
             )

    assert Profile.avatar_url(Accounts.get_user!(user.id)) == nil
    assert {:ok, selected} = Profile.select_avatar(scope, "google")
    assert Profile.avatar_url(selected) == "https://lh3.googleusercontent.com/photo"
    assert {:ok, gravatar} = Profile.select_avatar(scope, "gravatar")
    assert Profile.avatar_url(gravatar) =~ "https://www.gravatar.com/avatar/"
    refute Profile.avatar_url(gravatar) =~ user.email
    assert Profile.identities(Scope.for_user(user_fixture())) == []

    for url <- [
          "javascript:alert(1)",
          "https://lh3.googleusercontent.com.evil.test/x",
          "http://avatars.githubusercontent.com/x",
          "https://user@avatars.githubusercontent.com/x"
        ] do
      assert Profile.provider_photo("github", url) == nil
    end
  end

  test "all three provider identities can belong to the same account" do
    user = user_fixture()
    scope = Scope.for_user(%{user | authenticated_at: DateTime.utc_now(:second)})
    assert {:ok, _} = Social.authenticate("google", %{"sub" => "all-google"}, scope)
    assert {:ok, _} = Social.authenticate("github", %{"sub" => "all-github"}, scope)

    assert {:ok, _} =
             Social.authenticate("microsoft", %{"tid" => "tenant", "sub" => "all-ms"}, scope)

    assert Profile.identities(scope) |> Enum.map(& &1.provider) |> Enum.sort() ==
             ~w(github google microsoft)
  end

  test "bad crop payloads and unowned source choices never persist" do
    scope = Scope.for_user(user_fixture())

    for bad <- [
          nil,
          "data:image/svg+xml;base64,AAAA",
          "data:image/png;base64,bad!",
          "data:image/png;base64," <> String.duplicate("A", 400_001)
        ] do
      assert {:error, :invalid_crop} = Profile.save_crop(scope, bad)
    end

    assert {:error, :unavailable_avatar} = Profile.select_avatar(scope, "upload")
    assert Accounts.get_user!(scope.user.id).avatar_png == nil
  end

  test "a saved crop survives reload and is deleted when switching to initials" do
    user = user_fixture()
    data = File.read!(Path.expand("../../fixtures/avatar.png", __DIR__))

    assert {:ok, updated} =
             Profile.save_crop(
               Scope.for_user(user),
               "data:image/png;base64," <> Base.encode64(data)
             )

    assert updated.avatar_source == "upload"
    reloaded = Accounts.get_user!(user.id)
    assert reloaded.avatar_png == data
    assert Profile.avatar_url(reloaded) == "data:image/png;base64," <> Base.encode64(data)
    assert {:ok, cleared} = Profile.select_avatar(Scope.for_user(reloaded), "initials")
    assert cleared.avatar_png == nil
    assert Profile.avatar_url(cleared) == nil
  end
end
