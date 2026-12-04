defmodule StackBridgeWeb.UserLive.Settings do
  use StackBridgeWeb, :live_view

  on_mount {StackBridgeWeb.UserAuth, :require_sudo_mode}

  alias StackBridge.Accounts
  alias StackBridge.Accounts.Profile

  @impl true
  @doc "Render the account form inside the shared, scope-aware application layout."
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <section class="auth-card panel">
        <div class="text-center">
          <.header>
            Your profile
            <:subtitle>Your name, photo and ways to sign in</:subtitle>
          </.header>
        </div>

        <div class="profile-preview"><Layouts.avatar user={@current_scope.user} /></div>

        <.form
          for={@profile_form}
          id="profile-form"
          phx-change="validate_profile"
          phx-submit="save_profile"
        >
          <.input
            class="sb-input"
            field={@profile_form[:name]}
            label="Name"
            autocomplete="name"
            maxlength="100"
          />
          <.input
            class="sb-input"
            field={@profile_form[:email]}
            type="email"
            label="Email"
            autocomplete="email"
            required
          />
          <p class="helper">
            If you change your email, we send a confirmation link to the new address. Keep using your current email until you confirm it.
          </p>
          <.button class="primary-button" phx-disable-with="Saving...">Save profile</.button>
        </.form>

        <p :if={@pending_email} id="pending-email" role="status" class="helper">
          Awaiting confirmation at {@pending_email}. Your current sign-in email is {@current_email}.
        </p>

        <h2>Profile picture</h2>

        <.form
          for={@avatar_form}
          id="avatar-source-form"
          phx-change="select_avatar"
          phx-submit="select_avatar"
        >
          <.input
            class="sb-input"
            field={@avatar_form[:source]}
            type="select"
            label="Picture source"
            options={@avatar_options}
          />
          <p class="helper">
            Gravatar is optional. Selecting it shares an email-derived hash and your connection information with Gravatar. Social photos load from the selected provider. Initials stay local.
          </p>
        </.form>

        <div id="avatar-cropper" phx-hook="AvatarCropper" phx-update="ignore" class="avatar-cropper">
          <label for="avatar-file" class="avatar-drop-zone" data-drop-zone>
            <.icon name="hero-arrow-up-tray" class="size-7" /> <strong>Drop an image here</strong>
            <span>or choose a file</span>
            <input id="avatar-file" type="file" accept="image/png,image/jpeg,image/webp" />
          </label>

          <p class="helper">
            PNG, JPEG or WebP, up to 5 MB. Your original stays on this device; only the square crop is saved and displayed as a circle.
          </p>

          <div data-crop-controls hidden>
            <canvas width="256" height="256" class="crop-preview" aria-label="Circular crop preview" />
            <label>Zoom<input data-zoom type="range" min="1" max="3" step="0.01" value="1" /></label>
            <label>Horizontal position<input
              data-x
              type="range"
              min="0"
              max="1"
              step="0.01"
              value="0.5"
            /></label>
            <label>Vertical position<input
              data-y
              type="range"
              min="0"
              max="1"
              step="0.01"
              value="0.5"
            /></label>
            <button type="button" class="primary-button" data-save>Save cropped picture</button>
            <button type="button" class="secondary-button" data-cancel>Cancel</button>
          </div>
          <p data-crop-status role="status" class="helper" />
        </div>
        <div class="auth-divider" />
        <h2>Connected sign-in providers</h2>

        <p class="helper">
          Connect a provider to use it with this account. Matching email addresses never merge accounts automatically.
        </p>
        <Layouts.social_sign_in intent="link" linked={@linked_providers} />
        <p class="helper">
          A green check means connected. You can connect Google, GitHub and Microsoft to this same account. Select an unchecked logo to connect it.
        </p>

        <.link
          :if={"microsoft" in @linked_providers}
          href={~p"/auth/microsoft?intent=photo"}
          method="post"
          class="secondary-button"
        >Import Microsoft photo</.link>
        <p :if={"microsoft" in @linked_providers} class="helper">
          Optional: Microsoft will ask for permission to read your profile. We fetch your photo once and discard the access token. Sign-in still works if no photo is available.
        </p>
        <div class="auth-divider" />
        <p class="helper">
          A password is optional. You can keep signing in with a linked provider or an email login link.
        </p>

        <button
          id="password-toggle"
          type="button"
          class="secondary-button"
          phx-click="toggle_password"
          aria-expanded={to_string(@password_open)}
          aria-controls="password_form"
        >{if @has_password, do: "Change Password", else: "Set Password"}</button>
        <.form
          :if={@password_open}
          for={@password_form}
          id="password_form"
          action={~p"/users/update-password"}
          method="post"
          phx-change="validate_password"
          phx-submit="update_password"
          phx-trigger-action={@trigger_submit}
        >
          <.input
            :if={@has_password}
            class="sb-input"
            field={@password_form[:current_password]}
            type="password"
            label="Current password"
            autocomplete="current-password"
            required
          />
          <.input
            class="sb-input"
            field={@password_form[:password]}
            type="password"
            label="New password"
            autocomplete="new-password"
            spellcheck="false"
            required
          />
          <.input
            class="sb-input"
            field={@password_form[:password_confirmation]}
            type="password"
            label="Confirm new password"
            autocomplete="new-password"
            spellcheck="false"
          />
          <.button class="primary-button" phx-disable-with="Saving...">
            Save Password
          </.button>
        </.form>
      </section>
    </Layouts.app>
    """
  end

  @impl true
  @doc "Initialize account form state from the authenticated session or one-time login token."
  def mount(%{"token" => token}, _session, socket) do
    socket =
      case Accounts.update_user_email(socket.assigns.current_scope.user, token) do
        {:ok, _user} ->
          put_flash(socket, :info, "Email changed successfully.")

        {:error, _} ->
          put_flash(socket, :error, "Email change link is invalid or it has expired.")
      end

    {:ok, push_navigate(socket, to: ~p"/users/settings")}
  end

  # Initialize account form state from the authenticated session or one-time login token.
  def mount(_params, _session, socket) do
    user = socket.assigns.current_scope.user
    password_changeset = Accounts.change_user_password(user, %{}, hash_password: false)

    socket =
      socket
      |> assign(:current_email, user.email)
      |> assign(:password_form, to_form(password_changeset))
      |> assign(:trigger_submit, false)
      |> assign(:password_open, false)
      |> profile_assigns(user)

    {:ok, socket}
  end

  @impl true
  @doc "Validate combined profile edits without committing an unconfirmed email address."
  def handle_event("validate_profile", %{"user" => attrs}, socket) do
    form =
      socket.assigns.current_scope.user
      |> Profile.details_changeset(attrs)
      |> to_form(action: :validate)

    {:noreply, assign(socket, :profile_form, form)}
  end

  # Opening and closing the password editor clears sensitive form values each time.
  def handle_event("toggle_password", _, socket) do
    form =
      socket.assigns.current_scope.user
      |> Accounts.change_user_password(%{}, hash_password: false)
      |> to_form()

    {:noreply,
     assign(socket,
       password_open: not socket.assigns.password_open,
       password_form: form,
       trigger_submit: false
     )}
  end

  # Handle an explicit account form action while preserving validation and session boundaries.
  def handle_event("validate_password", params, socket) do
    %{"user" => user_params} = params

    password_form =
      socket.assigns.current_scope.user
      |> Accounts.change_settings_password(user_params, hash_password: false)
      |> Map.put(:action, :validate)
      |> to_form()

    {:noreply, assign(socket, password_form: password_form)}
  end

  # Handle an explicit account form action while preserving validation and session boundaries.
  def handle_event("update_password", params, socket) do
    %{"user" => user_params} = params
    user = socket.assigns.current_scope.user
    true = Accounts.sudo_mode?(user)

    case Accounts.change_settings_password(user, user_params, hash_password: false) do
      %{valid?: true} = changeset ->
        {:noreply, assign(socket, trigger_submit: true, password_form: to_form(changeset))}

      changeset ->
        {:noreply, assign(socket, password_form: to_form(changeset, action: :insert))}
    end
  end

  # A single validated save updates the name and requests email confirmation as needed.
  def handle_event("save_profile", %{"user" => attrs}, socket) do
    user = socket.assigns.current_scope.user

    if Accounts.sudo_mode?(user) do
      case Profile.save_details(
             socket.assigns.current_scope,
             attrs,
             &url(~p"/users/settings/confirm-email/#{&1}")
           ) do
        {:ok, %{user: updated, pending_email: pending}} ->
          message =
            if pending,
              do:
                "Profile saved. A link to confirm your email change has been sent to #{pending}. Keep using #{updated.email} until you confirm it.",
              else: "Profile saved."

          {:noreply,
           socket
           |> profile_assigns(updated)
           |> put_flash(:info, message)}

        {:error, %Ecto.Changeset{} = changeset} ->
          {:noreply, assign(socket, :profile_form, to_form(changeset, action: :update))}

        {:error, _} ->
          {:noreply,
           put_flash(
             socket,
             :error,
             "Profile was not saved because the confirmation email could not be sent. Please try again."
           )}
      end
    else
      {:noreply,
       socket
       |> put_flash(:error, "Please sign in again before saving account details.")
       |> push_navigate(to: ~p"/users/log-in")}
    end
  end

  # Avatar source values are checked against identities owned by the authenticated scope.
  def handle_event("select_avatar", %{"avatar" => %{"source" => source}}, socket) do
    avatar_result(socket, Profile.select_avatar(socket.assigns.current_scope, source))
  end

  # Cropping is client-side; the domain validates the bounded image before persistence.
  def handle_event("save_crop", %{"avatar_data" => data}, socket) do
    avatar_result(socket, Profile.save_crop(socket.assigns.current_scope, data))
  end

  # Refresh the header and profile from the persisted user, retaining recent authentication.
  defp profile_assigns(socket, user, reset_form? \\ true) do
    scope = %{socket.assigns.current_scope | user: user}
    identities = Profile.identities(scope)

    providers =
      for i <- identities,
          i.avatar_url != nil or i.avatar_photo != nil,
          do: {String.capitalize(i.provider) <> " photo", i.provider}

    upload = if user.avatar_png, do: [{"Uploaded crop", "upload"}], else: []

    form =
      if reset_form?,
        do: to_form(Profile.details_changeset(user)),
        else: socket.assigns.profile_form

    socket
    |> assign(:current_scope, scope)
    |> assign(:has_password, is_binary(user.hashed_password))
    |> assign(:pending_email, Profile.pending_email(scope))
    |> assign(:profile_form, form)
    |> assign(:avatar_form, to_form(%{"source" => user.avatar_source}, as: :avatar))
    |> assign(
      :avatar_options,
      [{"Initials", "initials"}, {"Use Gravatar", "gravatar"}] ++ providers ++ upload
    )
    |> assign(:linked_providers, Enum.map(identities, & &1.provider))
  end

  # Report persistence success without navigating away or discarding a useful crop editor.
  defp avatar_result(socket, {:ok, user}),
    do:
      {:noreply,
       socket |> profile_assigns(user, false) |> put_flash(:info, "Profile picture saved.")}

  # Invalid source or image data produces a generic recoverable error, never a crash.
  defp avatar_result(socket, {:error, _}),
    do:
      {:noreply,
       put_flash(
         socket,
         :error,
         "Could not save that picture. Choose a valid image and try again."
       )}
end
