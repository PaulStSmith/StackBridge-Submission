defmodule StackBridgeWeb.Layouts do
  use StackBridgeWeb, :html
  embed_templates "layouts/*"
  attr :flash, :map, required: true
  slot :inner_block, required: true

  # Render the shared header, appearance selector, content shell and flash messages for the workspace.
  @doc "Render the shared header, appearance selector, content shell and flash messages for the workspace."
  def app(assigns) do
    ~H"""
    <header class="site-header">
      <a href="/" class="brand"><span class="brand-mark"><.icon name="hero-square-3-stack-3d" class="size-6" /></span>StackBridge<span class="brand-dot">.</span></a><span class="header-caption">A little further, every day.</span>
      <div class="header-actions">
        <nav class="learning-nav" aria-label="Learning workspace">
          <.link navigate={~p"/"}>My path</.link><.link navigate={~p"/library"}>Library</.link>
        </nav>
        <span class="workspace-badge"><span></span>Your workspace</span>
        <div id="theme-control" phx-update="ignore" class="theme-control">
          <.icon name="hero-swatch" class="size-4" />
          <.input
            id="theme-selector"
            name="theme"
            type="select"
            label="Appearance"
            value="system"
            options={[{"System", "system"}, {"Light", "light"}, {"Dark", "dark"}]}
            class="sb-input theme-selector"
          />
        </div>
      </div>
    </header>
    <main class="site-main">{render_slot(@inner_block)}</main>
    <footer class="site-footer">
      <span>Built for the next thing you want to build.</span><span>StackBridge / Proxify Hackathon 2026</span>
    </footer>
    <.flash_group flash={@flash} />
    """
  end

  attr :current, :string, required: true
  attr :in_library, :boolean, default: false

  @doc "Renders a consistent route back to the path from library and study pages."
  def breadcrumbs(assigns) do
    ~H"""
    <nav id="breadcrumbs" class="study-breadcrumb" aria-label="Breadcrumb">
      <.link navigate={~p"/"}>My path</.link><span aria-hidden="true">/</span>
      <.link :if={@in_library} navigate={~p"/library"}>Library</.link>
      <span :if={@in_library} aria-hidden="true">/</span>
      <span aria-current="page">{@current}</span>
    </nav>
    """
  end

  # Allow only supported appearance cookie values on the initial HTML response; missing or tampered values fall back to System.
  @doc "Allow only supported appearance cookie values on the initial HTML response; missing or tampered values fall back to System."
  def theme_preference(conn) do
    case conn.cookies["stackbridge_theme"] do
      theme when theme in ["system", "light", "dark"] -> theme
      _ -> "system"
    end
  end

  attr :flash, :map, required: true

  # Render dismissible notifications and connection status in one accessible live region.
  @doc "Render dismissible notifications and connection status in one accessible live region."
  def flash_group(assigns) do
    ~H"""
    <div id="flash-group" aria-live="polite" class="flash-group">
      <div
        :for={kind <- [:info, :error]}
        :if={Phoenix.Flash.get(@flash, kind)}
        id={"flash-#{kind}"}
        role="status"
        class={["flash-message", kind == :error && "flash-error"]}
      >
        {Phoenix.Flash.get(@flash, kind)}<button
          phx-click="lv:clear-flash"
          phx-value-key={kind}
          aria-label="Dismiss notification"
        ><.icon name="hero-x-mark" class="size-4" /></button>
      </div>
      <div
        id="connection-status"
        hidden
        phx-disconnected={JS.remove_attribute("hidden", to: "#connection-status")}
        phx-connected={JS.set_attribute({"hidden", ""}, to: "#connection-status")}
        class="flash-message flash-error"
      >
        Connection interrupted. Reconnecting…
      </div>
    </div>
    """
  end
end
