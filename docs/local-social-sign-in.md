# Local social sign-in

StackBridge retains email links, optional passwords, explicit social linking, profiles and onboarding after cloud retirement. No hosting was recreated. Start from the repository root with `./scripts/mix.ps1 phx.server` and use **http://localhost:4000** consistently. Development email is available at `/dev/mailbox`; it is not sent to external inboxes.

## Provider configuration

The retained registrations now use these exact web callbacks:

| Provider | Callback |
| --- | --- |
| Google | `http://localhost:4000/auth/google/callback` |
| GitHub | `http://localhost:4000/auth/github/callback` |
| Microsoft | `http://localhost:4000/auth/microsoft/callback` |

GitHub's homepage is also `http://localhost:4000`; wildcard matching and device flow remain disabled. Google retains its existing published basic sign-in configuration. Microsoft uses the `common` tenant for personal and organizational accounts. The replacement Microsoft credential expires June 3, 2027. Existing older credentials were not deleted.

The former app domain is offline. Google's verified, published branding now links to the [public StackBridge information pages](https://byteforge.biz/stackbridge/) on ByteForge's existing website, including its [privacy notice](https://byteforge.biz/stackbridge/privacy/) and [terms](https://byteforge.biz/stackbridge/terms/). These are static documents, separate from the local app. Local callbacks do not restore public app availability or cross-device access. See [public information publishing](public-information.md).

## Credential handling

The owner approved replacement credentials and storage only in `.tools/local-oauth.dpapi`, excluded from git. Windows DPAPI binds the encrypted settings to the current Windows user/machine. This is not a portable backup and does not protect against another process already running as that user. Do not copy the vault into a submission or publish its decrypted contents.

`scripts/local-auth.ps1` provides documented helpers to read, merge/save and import the allowlisted provider variables. Only the Windows `phx.server` helper loads this optional file, and explicit process variables take precedence. Tests/build commands do not load it. A corrupt vault fails startup instead of silently disabling authentication. Other platforms can set `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, the equivalent `GITHUB_*`/`MICROSOFT_*` settings, and optional `MICROSOFT_TENANT_ID` directly in the server environment.

For credential maintenance, use the provider's official console, then the helper from a secure local workflow. Never pass secrets in command arguments, commit them, or display them in logs. The temporary loopback credential-entry form used during setup was stopped after saving. No credential-entry server is part of the app.

## Verified flow

- All three real providers returned successfully through localhost callbacks.
- Confirmed the preserved personal account using the development email link, leaving its skill onboarding unsubmitted.
- Linked Google, GitHub and Microsoft explicitly to that one account; all three showed connected status. Different provider email addresses did not create or merge another account.
- Logged out and signed in separately with each provider. Every flow returned to the same account's onboarding screen.
- The demo account's learning path was not edited by these checks.

`scripts/test-local-auth.ps1` uses disposable synthetic credentials to verify DPAPI round-trip, absence of plaintext, environment precedence, allowlist rejection and corrupt-file failure. Normal ExUnit coverage continues to exercise account ownership, linking, persistence and provider failures without live credentials.

Verification passed: the synthetic PowerShell checks, `mix format --check-formatted`, `mix compile --warnings-as-errors` and all 189 ExUnit tests.
