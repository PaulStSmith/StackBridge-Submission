# Local Phoenix server

StackBridge serves http://localhost:4000 directly through Phoenix, bound to loopback. It uses the existing local SQLite database, user-encrypted OAuth vault and signed-in Codex CLI account. Google continues to return to `http://localhost:4000/auth/google/callback`; provider registrations and credentials do not need changing.

Run `scripts/setup-local-server.ps1` to configure the `StackBridgeLocalBackend` limited-user logon task. If replacing an administrator-created task, Windows may require administrator approval for the task update; the application itself still runs with its existing limited interactive identity. For a foreground session, run `scripts/start-local-server.ps1` instead, after stopping that task to avoid a port conflict.

The launcher selects port 4000, the local-server endpoint configuration and Codex CLI. The Mix helper loads the existing ignored Windows-user-encrypted OAuth settings. Logs stay in `.tools/local-server.log`. No IIS proxy, additional web server, changed callback, new credential or database migration is required for this switch. Availability depends on the Windows user remaining signed in.

PDF extraction uses Python with `pypdf`. The local launcher prepends the installed user Python 3.14 directory when present, because a logon task can inherit a different PATH from an interactive terminal. After restarting, confirm the old Phoenix listener has exited: stopping the task alone can leave its child process holding port 4000. December 6 verification confirmed real PDF suggestions in onboarding after replacing that stale process; raw résumé text remains outside repository artifacts.

Before updating, stop `StackBridgeLocalBackend`, run the required checks and `scripts/mix.ps1 assets.build`; run `scripts/mix.ps1 ecto.migrate` when the schema changes, then start the task. Verify `/health`, the LiveView WebSocket connection and an OAuth authorization redirect. Runtime data and raw logs remain ignored.

The previous dedicated StackBridge IIS site, unused pool and farm are removed. Other IIS sites and server-wide proxy defaults stay unchanged. Existing IIS/configuration and encrypted learning-data backups remain under their recorded private locations. The old IIS installer entry point is retired; its old startup filename only forwards to the direct launcher for compatibility.

Verified December 6, 2026: the dedicated IIS site/pool/farm were removed with an IIS configuration backup; other site states and global proxy defaults matched their prior values. Direct Phoenix health returned 204, only 127.0.0.1:4000 remained listening, and Google/GitHub authorization redirects retained their HTTPS provider hosts and unchanged localhost callbacks. The startup task retains Limited run level; setup waits for asynchronous stop completion before restarting. Browser account consent and callback completion are separate from these redirect-header checks. All 224 application tests and the asset build passed.
