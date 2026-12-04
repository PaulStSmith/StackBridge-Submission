defmodule StackBridgeWeb.InformationLive do
  @moduledoc "Public product and data-handling information, available before sign-in."
  use StackBridgeWeb, :live_view

  @impl true
  @doc "Initialize public information without loading any learner's private profile."
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :page_title, "About StackBridge")}
  end

  @impl true
  @doc "Render factual product, privacy and service information for the selected public route."
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <article class="max-w-3xl mx-auto space-y-6 py-8" id="public-information">
        <nav aria-label="Information pages" class="flex flex-wrap gap-4">
          <.link navigate={~p"/about"}>About</.link>
          <.link navigate={~p"/privacy"}>Privacy</.link>
          <.link navigate={~p"/terms"}>Terms</.link>
        </nav>
        <section :if={@live_action == :about} class="space-y-4">
          <h1 class="text-3xl font-bold">Build on what you know with StackBridge</h1>
          <p>
            StackBridge helps developers learn a new technology through a personalized path, free external courses, practice challenges and a private notebook.
          </p>
          <p>
            Sign in by email, Google, GitHub or Microsoft to keep your path, progress and notebooks with your account across devices.
          </p>
          <p>
            A new social identity can create an account. If you already have an account with that email, sign in first and use Account settings to connect the provider. Matching emails never merge accounts automatically.
          </p>
          <p>
            Browse the <.link navigate={~p"/library"}>resource library</.link>
            or <.link navigate={~p"/users/log-in"}>sign in</.link>
            to start your path.
          </p>
        </section>
        <section :if={@live_action == :privacy} class="space-y-4">
          <h1 class="text-3xl font-bold">Privacy notice</h1>
          <p>
            Updated December 4, 2026. StackBridge is operated by ByteForge. Contact
            <a href="mailto:info@byteforge.biz">info@byteforge.biz</a>
            for privacy questions or account/data deletion requests.
          </p>
          <h2 class="text-xl font-bold">Accounts and social sign-in</h2>
          <p>
            We store your email, account/session records and, when you connect a social provider, its name and stable identity identifier. Providers may supply basic profile information during authentication. We use it to establish your identity; we do not retain provider access or refresh tokens. We do not request access to your Google mailbox or Drive, GitHub repositories, or Microsoft mailbox or files.
          </p>
          <h2 class="text-xl font-bold">Your learning data</h2>
          <p>
            We store the experience, skills, goals, path, progress and notebook content you save, associated with your account. Other learners cannot access your private learning records through the app. Data is retained while your account remains active unless you request deletion; deletion requests are handled manually through the contact above.
          </p>
          <h2 class="text-xl font-bold">Services and sharing</h2>
          <p>
            Azure hosts the application, Neon stores its database, Zoho delivers account emails, and Cloudflare provides domain services. Social providers process sign-in under their own policies. Essential cookies maintain your session and appearance preference. Operational logs can include request and security metadata. We do not sell your personal data or use Google sign-in data for advertising.
          </p>
          <p>
            If you explicitly ask the coach for a proposal, your experience, request and path details are sent to the configured model service. Notebook notes and evidence are excluded. A proposal changes your path only after you accept it. External course links take you to providers with their own privacy policies.
          </p>
          <h2 class="text-xl font-bold">Your choices</h2>
          <p>
            You can edit your learning records and sign out. You can revoke social access in your provider's account settings; revocation does not itself delete StackBridge records. Contact us to request deletion. Please avoid saving sensitive personal information in exercises or notebooks.
          </p>
        </section>
        <section :if={@live_action == :terms} class="space-y-4">
          <h1 class="text-3xl font-bold">Terms of use</h1>
          <p>
            Updated December 4, 2026. StackBridge is an experimental learning service operated by ByteForge. Contact
            <a href="mailto:info@byteforge.biz">info@byteforge.biz</a>
            with service questions.
          </p>
          <p>
            Use the service lawfully and only with accounts you are authorized to use. Do not attempt to access another learner's data, disrupt the service or upload content you do not have permission to use.
          </p>
          <p>
            You retain ownership of your notebook content. We process the information you provide to operate your account and learning workspace as described in our <.link navigate={
              ~p"/privacy"
            }>privacy notice</.link>.
          </p>
          <p>
            Paths, time estimates and coach suggestions are learning aids. Progress is self-assessed; StackBridge does not certify external course completion or grade your code. Review model proposals before accepting them.
          </p>
          <p>
            External courses are provided by independent services under their own terms. Their availability and pricing can change. StackBridge may change or become unavailable; keep your own copies of important work. No uninterrupted availability or learning outcome is promised.
          </p>
        </section>
      </article>
    </Layouts.app>
    """
  end
end
