defmodule StackBridge.AccountIsolationTest do
  use StackBridge.DataCase
  alias StackBridge.{Learning, Repo}
  alias StackBridge.Learning.Profile
  import StackBridge.AccountsFixtures

  test "accounts own independent plans, completion and notebooks" do
    a = user_scope_fixture()
    b = user_scope_fixture()

    {:ok, first} =
      Learning.save_profile(a, Learning.get_profile(a), %{
        experience: "private A",
        user_id: b.user.id
      })

    assert first.user_id == a.user.id
    {:ok, first} = Learning.save_study(a, first, "elixir", %{"notes" => "A notebook"}, true)
    {:ok, second} = Learning.save_profile(b, Learning.get_profile(b), %{goal: "frontend"})
    assert second.experience == "" and second.completed == [] and second.study_records == %{}
    assert Learning.get_profile(a).study_records["elixir"]["notes"] == "A notebook"
    assert {:error, :unauthorized} = Learning.save_profile(b, first, %{experience: "attack"})

    assert {:error, :unauthorized} =
             Learning.save_study(b, first, "elixir", %{"notes" => "attack"})

    assert {:error, :unauthorized} = Learning.toggle_step(b, first, "elixir")
    assert {:error, :unauthorized} = Learning.include_requirement(b, first, "277")
    assert {:error, :unauthorized} = Learning.exclude_requirement(b, first, "elixir")
    assert {:error, :unauthorized} = Learning.apply_order(b, first, [])
    # Even a forged owner field cannot bypass the owner filter in SQL UPDATE.
    assert {:error, _} =
             Learning.save_profile(b, %{first | user_id: b.user.id}, %{experience: "forged"})

    assert Learning.get_profile(a).experience == "private A"
  end

  test "anonymous callers and new users cannot claim the old shared workspace" do
    legacy = Repo.insert!(%Profile{experience: "unowned legacy", completed: ["elixir"]})
    scope = user_scope_fixture()
    assert Learning.get_profile(nil) == nil
    assert {:error, :unauthorized} = Learning.save_study(nil, legacy, "elixir", %{})
    assert Learning.get_profile(scope).experience == ""
    {:ok, owned} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    assert owned.id != legacy.id
    assert Repo.get!(Profile, legacy.id).user_id == nil
  end
end
