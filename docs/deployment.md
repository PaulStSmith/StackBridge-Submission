# Deployment and account setup

**Current delivery:** local SQLite, development mailbox and Ollama. The former cloud deployment is retired; see [cloud retirement](cloud-retirement.md). Production instructions below describe an optional future self-hosted installation.

StackBridge runs SQLite in development and PostgreSQL in production. Paths, completion and notebooks belong to authenticated accounts on the server, so another device recovers the same work after sign-in. Library and lesson previews remain public. The private planner and account settings require authentication in both the router and LiveView mount hooks; every learning context operation also checks its owner.

## Local verification

Run `scripts/mix.ps1 ecto.migrate` before restarting an existing checkout. Register at `/users/register`, then open `/dev/mailbox` to follow the local confirmation link. Development mail stays on this machine. The mailbox route is absent in production. Existing shared profiles remain unowned and are never automatically assigned to a new account. Keep a backup before migration; any legacy import needs an explicit ownership decision.

## Production service

Use a Docker-capable host with a TLS-terminating reverse proxy, WebSocket support and durable PostgreSQL. Build from the repository root:

```sh
docker build -t stackbridge .
docker run --rm --env-file /secure/stackbridge.env stackbridge /app/bin/migrate
docker run -d --name stackbridge --env-file /secure/stackbridge.env -p 127.0.0.1:4000:4000 stackbridge
```

The example assumes a reverse proxy on the same host. Forward HTTPS traffic and WebSockets to port 4000, preserve the host, and set `X-Forwarded-Proto: https` yourself rather than trusting a client-supplied value. Use one migration job before starting the new release. The image runs as a non-root user and includes its own release scripts and assets. `/health` returns 204 only when a database query succeeds; it exposes no configuration.

Supply secrets through the host's secret manager or a restricted environment file outside this repository:

| Variable | Purpose |
|---|---|
| `DATABASE_URL` | PostgreSQL connection URL for the application database |
| `DATABASE_SSL` | Defaults to `true`, verifying the server certificate and hostname; use `false` only on a trusted private database connection |
| `POOL_SIZE` | Database pool size, default 10; size total connections for all replicas |
| `PHX_HOST` | Public hostname only, such as `learn.example.com` |
| `SECRET_KEY_BASE` | Stable high-entropy secret, generated with `mix phx.gen.secret` |
| `SMTP_HOST`, `SMTP_PORT` | SMTP submission host and STARTTLS port, default 587 |
| `SMTP_USERNAME`, `SMTP_PASSWORD` | SMTP authentication credentials |
| `MAIL_FROM` | Sender address verified with the mail provider |
| `PORT` | Internal listening port, default 4000 |

Production requires SMTP settings at boot and verifies STARTTLS certificates. Configure the sender domain's SPF/DKIM/DMARC with its provider and test actual delivery before opening registration. Keep `SECRET_KEY_BASE` identical across replicas; changing it invalidates encrypted browser sessions and outstanding OAuth attempts. Production cookies are Secure; test through HTTPS. Configure request and email rate limits at the ingress before unrestricted public registration.

Back up PostgreSQL, test restoration, and retain the previous image for rollback. Migrations are additive, but application rollback and database rollback are separate decisions. Do not put the development SQLite file in the container. Scale only after configuring the host's routing and LiveView connectivity; this setup does not provision hosting, backups or a cluster automatically.

## Google, GitHub and Microsoft

Each provider appears only when both credentials exist:

| Provider | Environment variables | Exact callback |
|---|---|---|
| Google | `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | `https://YOUR_HOST/auth/google/callback` |
| GitHub | `GITHUB_CLIENT_ID`, `GITHUB_CLIENT_SECRET` | `https://YOUR_HOST/auth/github/callback` |
| Microsoft | `MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET`, optional `MICROSOFT_TENANT_ID` | `https://YOUR_HOST/auth/microsoft/callback` |

Register web applications with the final hostname. Google uses OpenID Connect (`openid email profile`); GitHub requests `read:user user:email`. Microsoft uses a Web redirect URI and the same OIDC scopes. Its default tenant is `common`; select organizational and personal account support in the app registration if both are intended, or set a specific tenant ID and matching supported account type. Development registrations use `http://localhost:4000/auth/PROVIDER/callback` (4001 for the isolated demo). Use separate development and production credentials.

Start with the provider's official instructions: [Google web OIDC](https://developers.google.com/identity/openid-connect/openid-connect), [GitHub OAuth app registration](https://docs.github.com/en/apps/oauth-apps/building-oauth-apps/creating-an-oauth-app), and [Microsoft application registration](https://learn.microsoft.com/en-us/entra/identity-platform/quickstart-register-app).

State, PKCE and OIDC nonce protect the authorization attempt; callbacks expire after ten minutes and are consumed once. Matching email addresses never merge accounts. Sign in with email first, then connect a provider from Account settings after recent authentication. Unverified provider email requires StackBridge email confirmation. Provider access and refresh tokens are discarded. Microsoft identities include the validated tenant as well as the subject.

Before release, test success, cancellation and repeat callbacks with real accounts for all configured providers; verify explicit linking never opens another learner's workspace. Offline protocol and controller tests cover these boundaries but do not replace provider-console and live callback verification.

## Coach access

The deployed server needs a reachable inference endpoint. Container-local `localhost:11434` refers to that container, not the developer's Ollama installation. Set `STACKBRIDGE_LLM_URL`, `STACKBRIDGE_LLM_MODEL` and, if needed, `STACKBRIDGE_LLM_API_KEY` on the host. Use TLS for remote inference. The coach sends experience, the request and path details to that endpoint; notebooks stay out of prompts. Provider failure leaves planning and progress usable.

## Verification limits

CI tests SQLite and PostgreSQL separately, builds the production image, runs release migrations, checks database readiness and verifies public/private route behavior. No hosting account, domain, real SMTP delivery or live social-provider credentials have been configured by this change. A final hosted browser walkthrough from two devices remains required before claiming public cross-device availability. The demo script must be revised for accounts before recording.
