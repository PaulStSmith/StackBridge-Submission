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
          <.link navigate={~p"/about"}>About</.link> <.link navigate={~p"/privacy"}>Privacy</.link>
          <.link navigate={~p"/terms"}>Terms</.link>
        </nav>

        <section :if={@live_action == :about} class="space-y-4">
          <h1 class="text-3xl font-bold">Build on what you know with StackBridge</h1>

          <p>
            StackBridge helps developers learn a new technology through a personalized path, free external courses, practice challenges and a private notebook.
          </p>

          <p>
            Sign in by email, Google, GitHub or Microsoft to keep your path, progress and notebooks with your account. The current app runs locally; using it across devices requires a separately configured self-hosted deployment.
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
            Updated December 5, 2026. StackBridge is operated by ByteForge. Contact
            <a href="mailto:info@byteforge.biz">info@byteforge.biz</a>
            for privacy questions or account/data deletion requests.
          </p>

          <h2 class="text-xl font-bold">Accounts and social sign-in</h2>

          <p>
            We store your email, optional display name, chosen avatar settings and account/session records. If you set a password, we store a salted PBKDF2 password hash, not a readable password. Social sign-in can create an account or explicitly connect Google, GitHub and Microsoft to one account. We retain each connected provider and its stable identity identifier, and an available profile-photo URL. A provider name may initialize your display name on account creation. We do not retain provider access or refresh tokens. Matching email addresses never automatically merge accounts. We do not request access to your Google mailbox or Drive, GitHub repositories, or Microsoft mailbox or files.
          </p>

          <h2 class="text-xl font-bold">Pictures and optional external services</h2>

          <p>
            Initials are the default and make no external image request. Uploaded images are cropped in your browser; we store only the 256-pixel PNG crop in the account database, not the original file. Imported Microsoft photos are stored separately until account deletion or a later successful import. Normal browser cropping removes original image metadata. Choosing a different source deletes the saved upload. Your photo and name are used in your own account interface; we do not provide a public profile directory or use photos for facial recognition.
          </p>

          <p>
            Social photo URLs are retained when supplied during sign-in, but an image is requested only when you select that provider as your picture source. Microsoft photo import is a separate optional action requesting delegated User.Read access to your own profile. We fetch the photo through Microsoft Graph using a short-lived token, discard that token and store the bounded JPEG in your account. No mailbox, contacts or files permission is requested. Ordinary Microsoft sign-in does not request this extra permission. Some accounts have no available photo. Gravatar is optional and off by default. Selecting it sends an SHA-256 identifier derived from your normalized email to Gravatar, together with connection metadata such as your IP address and browser information. A hash is not anonymous data. External image requests use a no-referrer policy. You can return to initials at any time.
            See <a href="https://automattic.com/privacy/" target="_blank" rel="noopener noreferrer">Gravatar's provider privacy policy</a>.
          </p>

          <h2 class="text-xl font-bold">Your learning data</h2>

          <p>
            We store the experience, skills, goals, path, progress, project milestone evidence and notebook content you save, associated with your account. Other learners cannot access your private learning records through the app. Data is retained while your account remains active unless you request deletion; deletion requests are handled manually through the contact above.
          </p>

          <h2 class="text-xl font-bold">Why we process data</h2>

          <p>
            We process account and learning information to provide the service you request, authenticate you, save your work and deliver security and sign-in messages. We process limited technical information to operate and protect the service. Optional name and picture features are your choice; you can clear your name or switch to initials. Where applicable, our legal bases are performance of the requested service, legitimate interests in security and reliability, compliance with legal obligations, and consent for optional processing where required. We do not use your data for advertising, sell it, or make decisions producing legal or similarly significant effects solely through automated processing.
          </p>

          <h2 class="text-xl font-bold">Services and sharing</h2>

          <p>
            The project now runs locally with SQLite and local Ollama inference. Development account messages stay in the local mailbox preview; no external email service is required. The former Azure/Neon deployment has been retired. A self-hosting operator may separately configure hosting, SMTP or social providers; those services then process the configured requests under their own policies. Essential cookies maintain your encrypted/signed application session, optional Remember me sign-in and appearance preference; the browser also stores your appearance choice locally. We do not add advertising or behavioral-analytics trackers. Operational logs can include IP addresses, timestamps, requested routes, errors and security metadata. Application parameter filtering redacts passwords, authentication tokens and avatar payloads; do not put confidential information into URLs. We do not sell your personal data or use Google sign-in data for advertising.
          </p>

          <p>
            If you explicitly ask the coach for a proposal, your experience, up to twenty declared skills, request, goal and path details are sent to the configured model service. Proposals may personalize an unfinished exercise into smaller practice steps. When you generate a curriculum, its confirmed destination, requirements, constraints, resource labels and proposed milestones are also sent in separate stages. The optional Codex CLI backend sends this context to OpenAI using the operator's signed-in Codex account; it is not local model inference. Temporary request/output files are removed after the call and CLI sessions are ephemeral. OpenAI processing follows the operator's account terms and provider retention settings. Notebook notes and evidence, curriculum lesson notes/evidence, and project milestone evidence are excluded. If you explicitly request a program code review, the source you submit, objective, skills/experience, completion counts and current lesson checks go to Codex CLI for static analysis. It does not read other files or execute your code. Submitted source is not persisted with feedback; explicitly saved findings and a source fingerprint are retained separately from learning progress. A proposal changes your path only after you accept it. Previous curricula and their notebooks remain retained when you accept a replacement. External course links take you to providers with their own privacy policies.
          </p>

          <h2 class="text-xl font-bold">Storage, transfers and retention</h2>

          <p>
            Public information pages at byteforge.biz/stackbridge are static copies hosted on ByteForge's existing GitHub Pages site. Visiting those pages sends ordinary web request metadata to the hosting provider; they do not provide account sign-in, receive learning records or run the coach. The interactive app and its local database are separate from this public documentation site.
            See <a
              href="https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement"
              target="_blank"
              rel="noopener noreferrer"
            >GitHub's privacy statement</a>.
          </p>

          <p>
            In the default local setup, account and learning data are stored on the operator's machine, and model requests go to local Ollama. Browser requests use loopback HTTP; do not expose the development server publicly. An optional remote deployment or model endpoint changes where processing occurs and requires suitable transport security and an updated operator disclosure. External courses, optional Gravatar/social images and configured social authentication can contact their providers in other countries. During retirement, the former hosted learning records were preserved locally and in a Windows-user-encrypted backup; passwords, cloud sessions and social credentials were not imported. Providers may retain deleted-service backups or operational records under their own retention policies. No system can guarantee absolute security.
          </p>

          <p>
            Account and learning data remain until you request deletion. We handle deletion manually after verifying account ownership and remove associated profile, identity and learning records from the active database. Provider-managed backups and operational logs follow their configured retention and may outlast active-record deletion; we do not promise immediate erasure from every backup. Limited records may be retained where legally necessary. Login links expire after 15 minutes, email-change links after 7 days and application session tokens after 14 days; expiry does not itself guarantee immediate deletion of every expired token record.
          </p>

          <h2 class="text-xl font-bold">Your choices and rights</h2>

          <p>
            You can edit your display name, request a verified email change, choose or remove your picture, edit learning records and sign out. You can revoke social access in your provider's account settings; revocation does not itself delete StackBridge records. Contact info@byteforge.biz to request confirmation of processing, access, a copy or export, correction, deletion, information about sharing, or to object, restrict processing or withdraw optional consent where applicable. We verify identity before releasing or deleting account data; some requests can be limited by legal obligations. If unresolved, you may contact the relevant data-protection authority, including Brazil's ANPD where the LGPD applies.
          </p>

          <h2 class="text-xl font-bold">Sensitive content, children and changes</h2>

          <p>
            Names, emails, photos and account identifiers are personal data even when they are not classified as sensitive. Notebooks may contain anything you enter, so please avoid passwords, client data, health information or other confidential or sensitive content. StackBridge is intended for adult developers and is not directed to children. Contact us if a child has supplied personal data. We publish changes to this notice here with an updated date and communicate material changes through the service or account email as appropriate.
          </p>
        </section>

        <section :if={@live_action == :terms} class="space-y-4">
          <h1 class="text-3xl font-bold">Terms of use</h1>

          <p>
            Updated December 5, 2026. StackBridge is an experimental learning service operated by ByteForge. Contact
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
