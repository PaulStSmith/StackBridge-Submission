defmodule StackBridgeWeb.Layouts do
  use StackBridgeWeb, :html
  embed_templates "layouts/*"
  attr :flash, :map, required: true
  attr :current_scope, :any, default: nil
  slot :inner_block, required: true

  # Render the shared header, appearance selector, content shell and flash messages for the workspace.
  @doc "Render the shared header, appearance selector, content shell and flash messages for the workspace."
  def app(assigns) do
    ~H"""
    <header class="site-header">
      <a href="/" class="brand"><img
        src={~p"/images/stackbridge-logo.png"}
        class="brand-mark"
        width="52"
        height="52"
        alt=""
      />StackBridge<span class="brand-dot">.</span></a><span class="header-caption">A little further, every day.</span>
      <div class="header-actions">
        <nav class="learning-nav" aria-label="Learning workspace">
          <.link navigate={~p"/"}>My path</.link><.link navigate={~p"/library"}>Library</.link>
          <details
            :if={@current_scope}
            id="profile-menu"
            class="profile-menu"
            phx-click-away={JS.remove_attribute("open", to: "#profile-menu")}
            phx-window-keydown={JS.remove_attribute("open", to: "#profile-menu")}
            phx-key="Escape"
          >
            <summary
              class="profile-avatar-link"
              aria-label={"Profile menu for #{@current_scope.user.email}"}
              title="Your profile"
            >
              <.avatar user={@current_scope.user} />
            </summary>

            <div class="profile-menu-items">
              <.link navigate={~p"/users/settings"}>Edit Profile</.link>
              <.link navigate={~p"/users/skills"}>Edit Skills</.link>
              <.link href={~p"/users/log-out"} method="delete">Logout</.link>
            </div>
          </details>
          <.link :if={!@current_scope} navigate={~p"/users/log-in"}>Sign in</.link>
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
      <nav aria-label="About and policies" class="flex gap-4">
        <.link navigate={~p"/about"}>About</.link> <.link navigate={~p"/privacy"}>Privacy</.link>
        <.link navigate={~p"/terms"}>Terms</.link>
      </nav>

      <span>Built for the next thing you want to build.</span><span>StackBridge / Proxify Hackathon 2026</span>
    </footer>
    <.flash_group flash={@flash} />
    """
  end

  attr :user, :any, required: true

  @doc "Render a circular selected photo with local initials underneath as a loading/error fallback."
  def avatar(assigns) do
    assigns = assign(assigns, :avatar_url, StackBridge.Accounts.Profile.avatar_url(assigns.user))

    ~H"""
    <span class="profile-avatar">
      <span>{StackBridge.Accounts.Profile.initials(@user)}</span>
      <img :if={@avatar_url} src={@avatar_url} alt="" referrerpolicy="no-referrer" />
    </span>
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
      <span :if={@in_library} aria-hidden="true">/</span> <span aria-current="page">{@current}</span>
    </nav>
    """
  end

  attr :skill_id, :string, required: true
  attr :class, :string, default: ""

  @doc "Renders a decorative hex sticker beside an already visible skill name."
  def skill_badge(assigns) do
    assigns = assign(assigns, :artwork, StackBridgeWeb.SkillIcons.get(assigns.skill_id))

    ~H"""
    <span class={["skill-badge", @class]} data-skill-icon={@skill_id} aria-hidden="true">
      <span class="skill-badge-face">
        <%= case @artwork do %>
          <% {:logo, path} -> %>
            <img src={path} alt="" width="40" height="40" loading="lazy" />
          <% {:symbol, name} -> %>
            <.icon name={name} class="size-8" />
        <% end %>
      </span>
    </span>
    """
  end

  attr :linked, :list, default: []
  attr :intent, :string, default: "login", values: ~w(login link)

  @doc "Renders configured social providers with CSRF-protected POST initiation."
  def social_sign_in(assigns) do
    assigns = assign(assigns, :providers, StackBridge.Accounts.OAuth.providers())

    ~H"""
    <div
      :if={@providers != []}
      id={"social-#{@intent}"}
      class={["social-providers", @intent == "link" && "provider-connections"]}
    >
      <.link
        :for={provider <- @providers}
        id={"oauth-#{@intent}-#{provider.id}"}
        href={~p"/auth/#{provider.id}?intent=#{@intent}"}
        method="post"
        class={if @intent == "link", do: "provider-connection", else: "secondary-button"}
        aria-label={
          if provider.id in @linked,
            do: "#{provider.name} connected; reconnect",
            else: "#{if @intent == "link", do: "Connect", else: "Continue with"} #{provider.name}"
        }
        title={
          if provider.id in @linked,
            do: "#{provider.name} connected",
            else: "Connect #{provider.name}"
        }
      >
        <img
          src={~p"/images/auth/#{provider.id <> ".svg"}"}
          alt=""
          width="20"
          height="20"
          class="provider-logo"
        /> <span :if={@intent == "login"}>Continue with {provider.name}</span>
        <span
          :if={@intent == "link" and provider.id in @linked}
          class="provider-check"
          aria-hidden="true"
        >&#10003;</span>
        <span :if={@intent == "link"} class="provider-label">{provider.name}<span class="sr-only">: {if provider.id in @linked,
          do: "connected",
          else: "not connected"}</span></span>
      </.link>
    </div>
    """
  end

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
