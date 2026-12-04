defmodule StackBridgeWeb.Layouts do
  use StackBridgeWeb, :html
  embed_templates "layouts/*"
  attr :flash, :map, required: true
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <header class="site-header">
      <a href="/" class="brand"><span class="brand-mark"><.icon name="hero-square-3-stack-3d" class="size-6" /></span>StackBridge<span class="brand-dot">.</span></a><span class="header-caption">A little further, every day.</span><span class="workspace-badge"><span></span>Your workspace</span>
    </header>
    <main class="site-main">{render_slot(@inner_block)}</main>
    <footer class="site-footer">
      <span>Built for the next thing you want to build.</span><span>StackBridge / Proxify Hackathon 2026</span>
    </footer>
    <.flash_group flash={@flash} />
    """
  end

  attr :flash, :map, required: true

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
