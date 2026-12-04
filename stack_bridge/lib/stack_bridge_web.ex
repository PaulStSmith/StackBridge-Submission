defmodule StackBridgeWeb do
  @moduledoc """
  The entrypoint for defining your web interface, such
  as controllers, components, channels, and so on.

  This can be used in your application as:

      use StackBridgeWeb, :controller
      use StackBridgeWeb, :html

  The definitions below will be executed for every controller,
  component, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  # Allow only these asset directories and files through the endpoint's static plug.
  @doc "Allow only these asset directories and files through the endpoint's static plug."
  def static_paths, do: ~w(assets fonts images favicon.ico robots.txt)

  # Provide route macros and connection/controller imports inside router modules.
  @doc "Provide route macros and connection/controller imports inside router modules."
  def router do
    quote do
      use Phoenix.Router, helpers: false

      # Import common connection and controller functions to use in pipelines
      import Plug.Conn
      import Phoenix.Controller
      import Phoenix.LiveView.Router
    end
  end

  # Provide the Phoenix channel behavior for channel modules.
  @doc "Provide the Phoenix channel behavior for channel modules."
  def channel do
    quote do
      use Phoenix.Channel
    end
  end

  # Configure HTML/JSON controllers and verified routes without importing view-only helpers.
  @doc "Configure HTML/JSON controllers and verified routes without importing view-only helpers."
  def controller do
    quote do
      use Phoenix.Controller, formats: [:html, :json]

      import Plug.Conn

      unquote(verified_routes())
    end
  end

  # Provide the LiveView behavior together with shared components, layouts and verified routes.
  @doc "Provide the LiveView behavior together with shared components, layouts and verified routes."
  def live_view do
    quote do
      use Phoenix.LiveView

      unquote(html_helpers())
    end
  end

  # Provide shared view helpers to any stateful LiveComponents introduced later.
  @doc "Provide shared view helpers to any stateful LiveComponents introduced later."
  def live_component do
    quote do
      use Phoenix.LiveComponent

      unquote(html_helpers())
    end
  end

  # Provide function-component support and the controller helpers needed by root templates.
  @doc "Provide function-component support and the controller helpers needed by root templates."
  def html do
    quote do
      use Phoenix.Component

      # Import convenience functions from controllers
      import Phoenix.Controller,
        only: [get_csrf_token: 0, view_module: 1, view_template: 1]

      # Include general helpers for rendering HTML
      unquote(html_helpers())
    end
  end

  # Build the quoted imports and aliases shared by templates and live modules; keep runtime business logic outside these macros.
  defp html_helpers do
    quote do
      # HTML escaping functionality
      import Phoenix.HTML
      # Core UI components
      import StackBridgeWeb.CoreComponents

      # Common modules used in templates
      alias Phoenix.LiveView.JS
      alias StackBridgeWeb.Layouts

      # Routes generation with the ~p sigil
      unquote(verified_routes())
    end
  end

  # Bind compile-time route verification to this application's endpoint, router and allowed static paths.
  @doc "Bind compile-time route verification to this application's endpoint, router and allowed static paths."
  def verified_routes do
    quote do
      use Phoenix.VerifiedRoutes,
        endpoint: StackBridgeWeb.Endpoint,
        router: StackBridgeWeb.Router,
        statics: StackBridgeWeb.static_paths()
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/live_view/etc.
  """
  # Dispatch a module's `use StackBridgeWeb, :kind` declaration to the corresponding quoted setup.
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
