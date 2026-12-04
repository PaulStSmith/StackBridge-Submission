defmodule StackBridge.LearningTest do
  use StackBridge.DataCase
  alias StackBridge.Learning

  test "experience can be cleared without violating persistence constraints" do
    {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{experience: "APIs"})
    assert {:ok, updated} = Learning.save_profile(profile, %{experience: ""})
    assert updated.experience == ""
  end

  test "profiles, proficiency and completion persist across reloads and edits" do
    assert {:ok, profile} =
             Learning.save_profile(Learning.get_profile(), %{
               experience: "C# APIs",
               skills: %{"91" => 3},
               daily_minutes: 30,
               goal: "elixir_web"
             })

    assert {:ok, _} = Learning.toggle_step(profile, "233")
    reloaded = Learning.get_profile()
    assert reloaded.completed == ["233"]
    assert reloaded.skills == %{"91" => 3}
    assert {:ok, _} = Learning.save_profile(reloaded, %{goal: "api_service"})
    assert Learning.get_profile().completed == ["233"]
  end

  test "invalid input and stale edits cannot overwrite a newer profile" do
    assert {:error, _} = Learning.save_profile(Learning.get_profile(), %{daily_minutes: 0})

    assert {:error, _} =
             Learning.save_profile(Learning.get_profile(), %{skills: %{"unknown" => 3}})

    assert {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{})
    assert {:ok, _} = Learning.save_profile(profile, %{daily_minutes: 60})
    assert {:error, _} = Learning.save_profile(profile, %{daily_minutes: 15})
    assert Learning.get_profile().daily_minutes == 60
  end
end
