defmodule StackBridgeWeb.SkillIconsTest do
  use ExUnit.Case, async: true
  alias StackBridge.Learning.Catalog
  alias StackBridgeWeb.SkillIcons

  test "every catalog skill has existing local artwork or a supported concept symbol" do
    mapped_ids =
      "priv/skill_icons.tsv"
      |> File.read!()
      |> String.split("\n", trim: true)
      |> Enum.map(&(String.split(&1, "|") |> hd()))

    assert Enum.sort(mapped_ids) == Enum.sort(Enum.map(Catalog.skills(), & &1["id"]))

    for skill <- Catalog.skills() do
      case SkillIcons.get(skill["id"]) do
        {:logo, path} ->
          assert File.exists?(Path.join("priv/static", path))

        {:symbol, "hero-" <> name} ->
          assert File.exists?("deps/heroicons/optimized/24/outline/#{name}.svg")
      end
    end

    assert {:symbol, "hero-code-bracket"} = SkillIcons.get("untrusted/unknown")
    assert {:logo, "/images/skills/elixir-original.svg"} = SkillIcons.get("elixir")
  end
end
