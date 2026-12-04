defmodule StackBridge.Learning.ResourcesTest do
  use ExUnit.Case, async: true
  alias StackBridge.Learning.{Catalog, Resources, Study, Profile}

  test "every available skill has an attributed HTTPS starting resource" do
    ids = Enum.map(Catalog.skills(), & &1["id"]) |> Enum.sort()
    resources = Resources.search()
    assert Enum.sort(Enum.map(resources, & &1.id)) == ids

    for resource <- resources do
      uri = URI.parse(resource.url)
      assert uri.scheme == "https" and is_binary(uri.host)
      assert resource.title != "" and resource.provider != ""
      assert resource.research_method in ["page", "search"]
    end

    assert Resources.for_skill("invented") == nil
    assert Catalog.learning_task("invented") == nil
  end

  test "search finds skills and providers without replacing canonical source URLs" do
    assert [%{id: "elixir"}] = Resources.search(" elixir school basics ")
    assert Enum.any?(Resources.search("microsoft"), &(&1.id == "91"))
    assert Resources.search("nothing-matches-this") == []
  end

  test "study validation rejects malformed flags and oversized notes" do
    assert {:ok, %{"read" => true, "practiced" => false}} =
             Study.validate(%{"read" => "true", "practiced" => "false"})

    assert {:error, _} = Study.validate(%{"read" => "yes"})
    assert {:error, _} = Study.validate(%{"notes" => String.duplicate("x", 10_001)})
    assert {:error, _} = Study.validate(%{"evidence" => []})
    assert {:error, _} = Study.validate(nil)
    assert Study.get(%Profile{}, "elixir")["notes"] == ""
  end
end
