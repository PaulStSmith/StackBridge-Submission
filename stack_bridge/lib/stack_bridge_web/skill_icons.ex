defmodule StackBridgeWeb.SkillIcons do
  @moduledoc "Explicit skill artwork identities, independent of user input and provider content."
  @external_resource Path.expand("../../priv/skill_icons.tsv", __DIR__)
  @icons @external_resource
         |> File.read!()
         |> String.split("\n", trim: true)
         |> Map.new(fn line ->
           # Each taxonomy ID has one reviewed local logo or a conceptual Heroicon.
           # Trim CRLF as well as LF so Windows checkouts preserve exact asset paths.
           [id, icon] = line |> String.trim() |> String.split("|")
           {id, icon}
         end)

  @doc "Returns reviewed badge artwork; unknown IDs receive a neutral code symbol."
  def get(id) do
    case Map.get(@icons, id, "hero-code-bracket") do
      "hero-" <> _ = icon -> {:symbol, icon}
      filename -> {:logo, "/images/skills/" <> filename}
    end
  end
end
