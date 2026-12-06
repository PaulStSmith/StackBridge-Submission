defmodule StackBridgeWeb.Router do
  use StackBridgeWeb, :router

  import StackBridgeWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {StackBridgeWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", StackBridgeWeb do
    pipe_through :browser
    get "/health", HealthController, :show
  end

  # The local mailbox is compiled only in development and is absent from releases.
  if Application.compile_env(:stack_bridge, :dev_routes, false) do
    scope "/dev" do
      pipe_through :browser
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  # Other scopes may use custom stacks.
  # scope "/api", StackBridgeWeb do
  #   pipe_through :api
  # end

  ## Authentication routes

  scope "/", StackBridgeWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{StackBridgeWeb.UserAuth, :require_authenticated}] do
      live "/", PlannerLive
      live "/onboarding", OnboardingLive
      live "/users/skills", OnboardingLive, :skills
      live "/curriculum", CurriculumLive
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/", StackBridgeWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{StackBridgeWeb.UserAuth, :mount_current_scope}] do
      live "/about", InformationLive, :about
      live "/privacy", InformationLive, :privacy
      live "/terms", InformationLive, :terms
      live "/library", LibraryLive
      live "/learn/:skill_id", StudyLive
      live "/users/register", UserLive.Registration, :new
      live "/users/log-in", UserLive.Login, :new
      live "/users/log-in/:token", UserLive.Confirmation, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
    post "/auth/:provider", OAuthController, :request
    get "/auth/:provider/callback", OAuthController, :callback
  end
end
