defmodule StackBridgeWeb.LibraryLive do
  @moduledoc "Searchable, attributed course and tutorial discovery for every available skill."
  use StackBridgeWeb, :live_view
  alias StackBridge.Learning.Resources

  @impl true
  # Discovery is local and available even if the model or provider sites are offline.
  def mount(_, _, socket) do
    {:ok,
     socket
     |> assign(
       page_title: "Resource library",
       total_count: length(Resources.search()),
       search_form: to_form(%{"query" => ""}, as: :search)
     )
     |> results("")}
  end

  @impl true
  # Bound search text before matching the fixed catalog; no request is sent to providers.
  def handle_event("search", %{"search" => %{"query" => query}}, socket) do
    query = String.slice(query, 0, 200)

    {:noreply,
     socket |> assign(search_form: to_form(%{"query" => query}, as: :search)) |> results(query)}
  end

  # Keep the empty/count state separate because streams are not enumerable.
  defp results(socket, query) do
    resources = Resources.search(query)

    socket
    |> assign(result_count: length(resources))
    |> stream(:resources, resources, reset: true)
  end
end
