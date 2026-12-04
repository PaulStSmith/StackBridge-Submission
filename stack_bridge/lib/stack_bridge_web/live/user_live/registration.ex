defmodule StackBridgeWeb.UserLive.Registration do
  use StackBridgeWeb, :live_view

  alias StackBridge.Accounts
  alias StackBridge.Accounts.User

  @impl true
  @doc "Render the account form inside the shared, scope-aware application layout."
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="auth-card panel">
        <div class="text-center">
          <.header>
            Register for an account
            <:subtitle>
              Already registered?
              <.link navigate={~p"/users/log-in"} class="font-semibold text-brand hover:underline">
                Log in
              </.link>
              to your account now.
            </:subtitle>
          </.header>
        </div>

        <.form for={@form} id="registration_form" phx-submit="save" phx-change="validate">
          <.input
            class="sb-input"
            field={@form[:email]}
            type="email"
            label="Email"
            autocomplete="username"
            spellcheck="false"
            required
            phx-mounted={JS.focus()}
          />
          <.button phx-disable-with="Creating account..." class="primary-button w-full">
            Create an account
          </.button>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  @doc "Initialize account form state from the authenticated session or one-time login token."
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket)
      when not is_nil(user) do
    {:ok, redirect(socket, to: StackBridgeWeb.UserAuth.signed_in_path(socket))}
  end

  # Initialize account form state from the authenticated session or one-time login token.
  def mount(_params, _session, socket) do
    changeset = Accounts.change_user_email(%User{}, %{}, validate_unique: false)

    {:ok, assign_form(socket, changeset), temporary_assigns: [form: nil]}
  end

  @impl true
  @doc "Handle an explicit account form action while preserving validation and session boundaries."
  def handle_event("save", %{"user" => user_params}, socket) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        delivery =
          Accounts.deliver_login_instructions(
            user,
            &url(~p"/users/log-in/#{&1}")
          )

        # Persistence precedes delivery; a mail outage must not crash registration
        # or falsely report that the confirmation was sent.
        {kind, message} =
          case delivery do
            {:ok, _} ->
              {:info,
               "An email was sent to #{user.email}, please access it to confirm your account."}

            _ ->
              {:error,
               "Your account was created, but we couldn't send its confirmation email. Please try email sign-in again shortly."}
          end

        {:noreply,
         socket
         |> put_flash(
           kind,
           message
         )
         |> push_navigate(to: ~p"/users/log-in")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  # Handle an explicit account form action while preserving validation and session boundaries.
  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user_email(%User{}, user_params, validate_unique: false)
    {:noreply, assign_form(socket, Map.put(changeset, :action, :validate))}
  end

  # Expose a validated changeset as a form without assigning sensitive account fields.
  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")
    assign(socket, form: form)
  end
end
