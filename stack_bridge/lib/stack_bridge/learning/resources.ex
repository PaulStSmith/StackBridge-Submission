defmodule StackBridge.Learning.Resources do
  @moduledoc "Attributed starting resources, curated offline rather than invented by the coach."
  alias StackBridge.Learning.Catalog
  @external_resource Path.expand("../../../priv/learning_resources.tsv", __DIR__)
  @resources @external_resource
             |> File.read!()
             |> String.split("\n", trim: true)
             |> Enum.map(fn line ->
               # Fixed reviewed columns contain only curated source URLs.
               [id, title, provider, url, format, access, method] =
                 String.split(String.trim(line), "|")

               %{
                 id: id,
                 title: title,
                 provider: provider,
                 url: url,
                 format: format,
                 access: access,
                 research_method: method,
                 reviewed_on: "2026-12-04",
                 language: "English"
               }
             end)

  @doc "Returns the starting resource for a skill, or nil for an unknown ID."
  def for_skill(id), do: Enum.find(@resources, &(&1.id == id))

  @doc "Searches skill names, providers and resource titles locally."
  def search(query \\ "") do
    needle = query |> String.trim() |> String.downcase()

    @resources
    |> Enum.map(&Map.put(&1, :skill_name, Catalog.skill(&1.id)["name"]))
    |> Enum.filter(fn resource ->
      # Search input is text only, never a URL or executable query.
      String.contains?(
        String.downcase(Enum.join([resource.skill_name, resource.title, resource.provider], " ")),
        needle
      )
    end)
    |> Enum.sort_by(&String.downcase(&1.skill_name))
  end

  @doc "Separates access to learning material from external execution costs."
  def access_note(%{access: "usage"}),
    do: "Free learning material. External software, cloud/API usage or optional labs may cost."

  # Provider accounts are separate from the local StackBridge workspace.
  def access_note(%{access: "account"}),
    do: "Free learning material. An external account may be needed for exercises or enrollment."

  # Public sources remain with their providers, rather than being copied locally.
  def access_note(_), do: "Free learning material on the provider's website."
end
