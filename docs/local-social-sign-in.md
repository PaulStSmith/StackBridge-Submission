# Local social sign-in

StackBridge supports email links, optional passwords and explicitly linked social accounts. Complete `python scripts/setup.py` first, then start from the repository root with `python scripts/run.py` (`python3` on macOS/Linux). Use **http://localhost:4000** consistently. Development email is available at `/dev/mailbox`; it is not sent to external inboxes.

## Fresh install

Social sign-in is optional. `python scripts/setup.py` installs application dependencies but cannot create provider app registrations or generate their credentials. A fresh clone has no OAuth credentials or portable credential vault. Email-link registration works without OAuth; retrieve local messages at http://localhost:4000/dev/mailbox.

To enable a provider, create your own OAuth application in its official developer console, register the exact callback below and configure its client ID/secret in the **server process environment**. Configure only the providers you want. Do not use the project's original registrations or expect the owner's Windows-encrypted file to work on another machine.

| Provider | Required environment variables | Console |
| --- | --- | --- |
| Google | `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | [Google Auth Platform](https://console.cloud.google.com/auth/clients) |
| GitHub | `GITHUB_CLIENT_ID`, `GITHUB_CLIENT_SECRET` | [GitHub OAuth apps](https://github.com/settings/developers) |
| Microsoft | `MICROSOFT_CLIENT_ID`, `MICROSOFT_CLIENT_SECRET`; optional `MICROSOFT_TENANT_ID` (default `common`) | [Microsoft Entra app registrations](https://entra.microsoft.com/) |

Use a web application registration and the account types/consent settings appropriate to your users. GitHub's homepage can be `http://localhost:4000`. Restart `python scripts/run.py` from the environment containing the credentials; configured providers then appear on the sign-in screen. Setting only the ID or only the secret does not enable a provider. `.env` files are not automatically loaded. Keep secret values out of command history, screenshots and source control; use your terminal's secure entry or a secret manager. On Windows the optional DPAPI helper described below can persist settings privately, but no vault is created during install.

### 1. Register the providers you want

Use these exact callback addresses for the default local installation:

| Provider | Web callback / redirect URI |
| --- | --- |
| Google | `http://localhost:4000/auth/google/callback` |
| GitHub | `http://localhost:4000/auth/github/callback` |
| Microsoft | `http://localhost:4000/auth/microsoft/callback` |

Keep the default port and `localhost` hostname for this guide. Do not substitute `127.0.0.1`, a wildcard, HTTPS or the GitHub repository URL. The application derives callbacks from its endpoint configuration; changing a provider registration alone does not change the application's callback address.

**Google**

1. Open [Google Auth Platform](https://console.cloud.google.com/auth/clients) in your own Cloud project. Configure the application's branding, support contact and sign-in audience. For an external app in testing, add the intended test accounts where required by your consent configuration.
2. Create an OAuth client of type **Web application**. Add the Google callback from the table under **Authorized redirect URIs**. This server-side flow does not require a JavaScript origin entry.
3. Keep the client ID and client secret for the terminal prompts below. StackBridge requests `openid email profile`; no Drive or Gmail access is needed.

See [Google's web-server OAuth setup and redirect rules](https://developers.google.com/identity/protocols/oauth2/web-server). Public distribution can require additional branding/consent review; your local test registration does not inherit the owner's published configuration.

**GitHub**

1. Open **Settings → Developer settings → OAuth Apps → New OAuth App** in your own account or organization.
2. Use a name such as `StackBridge local`, homepage **`http://localhost:4000`**, and the exact GitHub **Authorization callback URL** from the table. Device flow is unnecessary; leave it disabled.
3. Register the application and generate a client secret. Keep the client ID and secret for the prompts below. StackBridge requests `read:user user:email`; it does not need repository access.

See [GitHub's OAuth app registration instructions](https://docs.github.com/en/apps/oauth-apps/building-oauth-apps/creating-an-oauth-app). Create an **OAuth App** for this integration; the existing adapter does not implement GitHub App installation authentication.

**Microsoft**

1. Open **Microsoft Entra ID → App registrations → New registration** in a tenant where you can register applications.
2. To match StackBridge's default `common` authority, choose **Accounts in any organizational directory and personal Microsoft accounts**. If you deliberately choose a single-tenant application, set `MICROSOFT_TENANT_ID` to that tenant's directory ID instead.
3. Select platform **Web** and add the Microsoft redirect URI from the table. Keep **Application (client) ID**, not Object ID, for `MICROSOFT_CLIENT_ID`.
4. Open **Certificates & secrets → Client secrets → New client secret**. Save the secret **Value**, not its Secret ID, for `MICROSOFT_CLIENT_SECRET`; record its expiry privately so you can replace it before sign-in stops working.
5. Ordinary sign-in requests `openid email profile`. The separate, explicit Microsoft photo-import action requests delegated Graph `User.Read`; it is optional and can be subject to organizational consent policy.

See [Microsoft's application registration instructions](https://learn.microsoft.com/en-us/graph/auth-register-app-v2) and [authority/account-type configuration](https://learn.microsoft.com/en-us/entra/identity-platform/msal-client-application-configuration). Organization policies may require an administrator to register the app or allow consent.

### 2. Supply credentials and start the app

Stop any running StackBridge server first. Run the commands below from the repository root in your own terminal; enter real values **at the prompts**, not inside the command text. Repeat credential entry for each provider you configured before starting the server. A provider appears only when both its ID and secret are present at startup.

**Windows PowerShell**

```powershell
$oauthPrefix = (Read-Host 'Provider: GOOGLE, GITHUB or MICROSOFT').Trim().ToUpperInvariant()
if ($oauthPrefix -notin @('GOOGLE', 'GITHUB', 'MICROSOFT')) { throw 'Unknown provider' }
$oauthClientId = Read-Host 'Client ID'
$oauthSecret = Read-Host 'Client secret' -AsSecureString
[Environment]::SetEnvironmentVariable("${oauthPrefix}_CLIENT_ID", $oauthClientId, 'Process')
[Environment]::SetEnvironmentVariable("${oauthPrefix}_CLIENT_SECRET", [Net.NetworkCredential]::new('', $oauthSecret).Password, 'Process')
# Optional, for a single-tenant Microsoft registration only:
# $env:MICROSOFT_TENANT_ID = Read-Host 'Directory (tenant) ID'

# After entering all desired providers in this same terminal:
python scripts/run.py
```

These values last for the current terminal and its child processes. For optional persistent **Windows-only** storage, use **PowerShell 7** and run this after entering the credentials, before launching the app:

```powershell
. ./scripts/local-auth.ps1
New-Item -ItemType Directory -Force .tools | Out-Null
$oauthValues = @{}
foreach ($oauthName in @('GOOGLE_CLIENT_ID', 'GOOGLE_CLIENT_SECRET', 'GITHUB_CLIENT_ID', 'GITHUB_CLIENT_SECRET', 'MICROSOFT_CLIENT_ID', 'MICROSOFT_CLIENT_SECRET', 'MICROSOFT_TENANT_ID')) {
    $oauthValue = [Environment]::GetEnvironmentVariable($oauthName, 'Process')
    if (-not [string]::IsNullOrWhiteSpace($oauthValue)) { $oauthValues[$oauthName] = $oauthValue }
}
Save-StackBridgeLocalAuth -Path (Join-Path $PWD '.tools/local-oauth.dpapi') -Values $oauthValues
Remove-Variable oauthValues, oauthValue
```

The launcher automatically loads this ignored encrypted file through `scripts/mix.ps1`. Explicit process settings take precedence. The vault is tied to this Windows user/machine and is not a portable installation file. Do not print the settings map or copy the vault into the repository/submission.

**macOS/Linux (Bash)**

```bash
read -r -p 'Provider: GOOGLE, GITHUB or MICROSOFT: ' oauth_prefix
if [[ "$oauth_prefix" =~ ^(GOOGLE|GITHUB|MICROSOFT)$ ]]; then
    read -r -p 'Client ID: ' oauth_client_id
    read -r -s -p 'Client secret: ' oauth_client_secret
    printf '\n'
    export "${oauth_prefix}_CLIENT_ID=$oauth_client_id"
    export "${oauth_prefix}_CLIENT_SECRET=$oauth_client_secret"
    unset oauth_client_id oauth_client_secret
else
    echo 'Unknown provider; repeat the entry block with a name from the prompt.'
fi
# Optional, for a single-tenant Microsoft registration only:
# read -r -p 'Directory (tenant) ID: ' MICROSOFT_TENANT_ID
# export MICROSOFT_TENANT_ID

# After entering all desired providers in this same terminal:
python3 scripts/run.py
```

Repeat the entry block for additional providers. Environment values last for this shell and its children. To retain them across terminal sessions, use your own secret manager to inject the named variables before launching. The Windows DPAPI vault is not supported on macOS/Linux.

### 3. Verify login and link existing accounts

1. Open **http://localhost:4000/users/log-in**. Only configured providers should have sign-in buttons.
2. Choose a provider and complete its ordinary browser sign-in/consent flow. You should return to StackBridge. If email confirmation is requested, open **http://localhost:4000/dev/mailbox** and follow the local confirmation link.
3. If you already have a StackBridge email account, sign in to that account first and connect the provider in **Account settings**. Reauthenticate when prompted. StackBridge does not silently merge accounts merely because provider email addresses match.
4. Log out, then sign in using the connected provider. Confirm you return to the same profile and saved progress.

### Troubleshooting

| Symptom | Check |
| --- | --- |
| Provider button missing | Both nonempty variables must be in the server's environment; restart it. A `.env` file alone is not loaded. On Windows, confirm you are launching with the documented helper if using the vault. |
| Redirect mismatch / `AADSTS50011` | Match scheme, `localhost`, port and complete callback path exactly. Microsoft registration must use platform **Web**. |
| Invalid client / secret | Use the client ID and current secret value from the same registration. For Microsoft, use secret **Value**, not Secret ID; check expiry. |
| Google access blocked | Check audience, consent configuration and whether the account must be listed as a test user. |
| Microsoft account type / tenant error | Match supported account types to `common` or the configured tenant ID; check organization consent policy. |
| Asked to sign in by email first | Use `/dev/mailbox` for the local email link, then explicitly connect the provider in Account settings. |
| State/session error after returning | Retry from the sign-in page in the same browser using `http://localhost:4000`; do not reuse an old callback URL. |
| Corrupt Windows vault | Startup fails rather than silently ignoring it. Restore your own valid vault or re-enter credentials using the helper; do not display its contents. |

## Provider configuration on the owner's workstation

The retained registrations now use these exact web callbacks:

| Provider | Callback |
| --- | --- |
| Google | `http://localhost:4000/auth/google/callback` |
| GitHub | `http://localhost:4000/auth/github/callback` |
| Microsoft | `http://localhost:4000/auth/microsoft/callback` |

GitHub's homepage is also `http://localhost:4000`; wildcard matching and device flow remain disabled. Google retains its existing published basic sign-in configuration. Microsoft uses the `common` tenant for personal and organizational accounts. The replacement Microsoft credential expires June 3, 2027. Existing older credentials were not deleted.

The former app domain is offline. Google's verified, published branding now links to the [public StackBridge information pages](https://byteforge.biz/stackbridge/) on ByteForge's existing website, including its [privacy notice](https://byteforge.biz/stackbridge/privacy/) and [terms](https://byteforge.biz/stackbridge/terms/). These are static documents, separate from the local app. Local callbacks do not restore public app availability or cross-device access.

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
