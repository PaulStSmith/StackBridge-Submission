defmodule StackBridgeWeb.UserLive.Login do
  @moduledoc "Email-first authentication with password and single-use-link alternatives."
  use StackBridgeWeb, :live_view
  alias StackBridge.Accounts

  @impl true
  @doc "Render one email/password step at a time, with provider sign-in below the email step."
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="auth-card panel" id="login-card">
        <.header>
          Log in
          <:subtitle>
            <%= if @current_scope do %>
              You need to reauthenticate to perform sensitive actions on your account.
            <% else %>
              Don't have an account? <.link navigate={~p"/users/register"}>Sign up</.link>.
            <% end %>
          </:subtitle>
        </.header>
        
        <p :if={local_mail_adapter?()} class="helper">
          Local email delivery: view messages in <.link href="/dev/mailbox">the mailbox page</.link>.
        </p>
        
        <%= if @step == :email do %>
          <.form for={@form} id="login_form_email" phx-submit="continue">
            <.input
              field={@form[:email]}
              id="login-email"
              type="email"
              label="Email"
              class="sb-input"
              autocomplete="username"
              required
              readonly={!!@current_scope}
              phx-mounted={JS.focus()}
            /> <.button class="primary-button w-full">Log in</.button>
          </.form>
          
          <div class="auth-divider">or continue with</div>
           <Layouts.social_sign_in />
        <% else %>
          <div class="login-email-summary">
            <span id="selected-email">{@email}</span>
            <button :if={!@current_scope} type="button" phx-click="change_email" class="change-email">Change email</button>
          </div>
          
          <.form
            for={@form}
            id="login_form_password"
            action={~p"/users/log-in"}
            phx-submit="submit_password"
            phx-trigger-action={@trigger_submit}
          >
            <input type="hidden" name="user[email]" value={@email} />
            <.input
              field={@form[:password]}
              id="login-password"
              type="password"
              label="Password"
              class="sb-input"
              autocomplete="current-password"
              required
              phx-mounted={JS.focus()}
            /> <.input field={@form[:remember_me]} type="checkbox" label="Remember me" />
            <.button class="primary-button w-full">Verify password</.button>
          </.form>
          
          <.form for={@form} id="login_form_magic" phx-submit="submit_magic">
            <input type="hidden" name="user[email]" value={@email} />
            <.button class="secondary-button w-full">Send login link</.button>
          </.form>
          
          <p class="helper">No password? Send a single-use login link to your email instead.</p>
        <% end %>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  @doc "Restore the email after an unsuccessful login; authenticated users stay pinned to their account."
  def mount(_params, _session, socket) do
    email =
      Phoenix.Flash.get(socket.assigns.flash, :email) ||
        get_in(socket.assigns, [:current_scope, Access.key(:user), Access.key(:email)])

    {:ok,
     assign(socket,
       email: email,
       step: if(email, do: :password, else: :email),
       form: to_form(%{"email" => email}, as: "user"),
       trigger_submit: false
     )}
  end

  @impl true
  @doc "Advance for any well-formed email without looking up accounts or disclosing registration status."
  def handle_event("continue", %{"user" => %{"email" => email}}, socket) do
    # The server repeats basic browser validation, bounds input, and pins sudo-mode identity.
    email = pinned_email(socket, email) |> String.trim()

    if byte_size(email) <= 160 and Regex.match?(~r/^[^\s@]+@[^\s@]+$/, email) do
      {:noreply,
       assign(socket,
         email: email,
         step: :password,
         form: to_form(%{"email" => email}, as: "user")
       )}
    else
      {:noreply, put_flash(socket, :error, "Enter a valid email address.")}
    end
  end

  # Clear password/remember-me state when returning; reauthentication cannot switch identities.
  def handle_event("change_email", _params, socket) do
    if socket.assigns.current_scope do
      {:noreply, socket}
    else
      {:noreply,
       assign(socket,
         step: :email,
         trigger_submit: false,
         form: to_form(%{"email" => socket.assigns.email}, as: "user")
       )}
    end
  end

  # The controller owns password verification and cookie issuance; never retain the password in assigns.
  def handle_event("submit_password", _params, socket) do
    {:noreply, assign(socket, :trigger_submit, socket.assigns.step == :password)}
  end

  # Use the server-selected email, not a tampered hidden field, for single-use link delivery.
  def handle_event("submit_magic", _params, %{assigns: %{step: :password, email: email}} = socket) do
    if user = Accounts.get_user_by_email(email) do
      Accounts.deliver_login_instructions(user, &url(~p"/users/log-in/#{&1}"))
    end

    {:noreply,
     socket
     |> put_flash(
       :info,
       "If your email is in our system, you will receive instructions for logging in shortly."
     )
     |> push_navigate(to: ~p"/users/log-in")}
  end

  # Out-of-sequence events cannot issue email or move an unselected account into a session.
  def handle_event("submit_magic", _params, socket), do: {:noreply, socket}

  # Reauthentication is restricted to the current account, even if a client forges an email.
  defp pinned_email(%{assigns: %{current_scope: %{user: user}}}, _email), do: user.email
  # Anonymous visitors choose an email without an account existence check.
  defp pinned_email(_socket, email), do: email

  # Expose the development mailbox only when local delivery is actually configured.
  defp local_mail_adapter? do
    Application.get_env(:stack_bridge, StackBridge.Mailer)[:adapter] == Swoosh.Adapters.Local
  end
end
