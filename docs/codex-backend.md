# Codex CLI backend and curriculum comparison

Installation instructions updated December 8, 2026; the curriculum comparison below was recorded December 5. The recommended Python launcher defaults the coach to Codex CLI, preserving an explicit backend setting. Direct Mix startup defaults the coach to HTTP/Ollama. Resume-assisted onboarding, project curricula and code reviews use Codex CLI regardless of the separate coach setting.

## Installation and sign-in

Run these steps from the repository root under the **same operating-system user who will start StackBridge**. Use an ordinary terminal; administrator elevation is unnecessary. StackBridge's own email/social login is separate from Codex authentication.

1. Install the system prerequisites in the root README, then run `python scripts/setup.py` (`python3` on macOS/Linux). Setup reuses `STACKBRIDGE_CODEX_EXECUTABLE` if set, otherwise discovers an existing CLI, or installs the verified native **0.147.0** into ignored `.tools/codex`. An existing CLI is not automatically upgraded or downgraded. No Node/npm installation is needed for the downloaded native binary.
2. If setup reports missing sign-in (exit status **2**), run the login command for the executable it selected. Finish the browser flow using your own account with Codex access. Login is an account step that installation cannot complete for you.
3. Check `login status` with that same executable. Then rerun setup: it should report sign-in detected. This verifies credentials are present, not model availability or remaining allowance.
4. Start `python scripts/run.py` (`python3` on macOS/Linux). Keep this terminal open while using the app.

**Windows: when setup downloaded the project-local CLI**

```powershell
& ./.tools/codex/codex.exe --version
& ./.tools/codex/codex.exe login
& ./.tools/codex/codex.exe login status
python scripts/setup.py
python scripts/run.py
```

**macOS/Linux: when setup downloaded the project-local CLI**

```bash
./.tools/codex/codex --version
./.tools/codex/codex login
./.tools/codex/codex login status
python3 scripts/setup.py
python3 scripts/run.py
```

If setup reused an existing installation on PATH, replace the executable in those commands with `codex`. If you supplied `STACKBRIDGE_CODEX_EXECUTABLE`, use that exact executable instead. The project-local directory is added only to the app's child-process PATH; setup does not add a global `codex` command to your terminal.

If browser login cannot return to the CLI, the same executable supports `login --device-auth`. Follow the printed link/code; your account or workspace may need device-code login enabled. The regular browser login remains the first option. See [OpenAI's authentication guide](https://developers.openai.com/codex/auth) and [CLI login reference](https://developers.openai.com/codex/cli/reference/#codex-login).

This workflow uses your own ChatGPT/Codex access, subject to account limits. StackBridge does not create an account, provide a subscription or configure API-key billing. Do not copy another user's auth cache into the checkout. Credentials stay in the CLI's own user storage, outside the repository; no credential or API key belongs in submission files.

## Configure the app

Set variables in the terminal **before** starting the server. Restart it after changes; `.env` files are not automatically loaded.

| Setting | Default / purpose |
| --- | --- |
| `STACKBRIDGE_LLM_BACKEND` | `codex` through `scripts/run.py`; `http` with direct Mix startup. Controls the separate coach, not CLI-only resume/curriculum/review features. |
| `STACKBRIDGE_CODEX_EXECUTABLE` | Optional absolute native executable path. Otherwise resolved from the launcher's PATH, including the project-local installation. |
| `STACKBRIDGE_CODEX_MODEL` | `gpt-5.6-sol`, the model verified for this project. Set another model only if your CLI account supports it. |
| `STACKBRIDGE_CODEX_TIMEOUT_MS` | `120000` milliseconds per CLI request. Use a positive integer; a longer timeout does not fix account/model errors. |
| `CODEX_HOME` | Optional CLI user-state location. If you use it, set the same value during login and app startup so they see the same credentials. |

Example overrides, with no secret values:

```powershell
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
$env:STACKBRIDGE_CODEX_MODEL = 'gpt-5.6-sol'
$env:STACKBRIDGE_CODEX_TIMEOUT_MS = '120000'
# Only if choosing an explicit existing native executable:
# $env:STACKBRIDGE_CODEX_EXECUTABLE = (Resolve-Path './.tools/codex/codex.exe').Path
python scripts/run.py
```

```bash
export STACKBRIDGE_LLM_BACKEND=codex
export STACKBRIDGE_CODEX_MODEL=gpt-5.6-sol
export STACKBRIDGE_CODEX_TIMEOUT_MS=120000
# Only if choosing an explicit existing native executable:
# export STACKBRIDGE_CODEX_EXECUTABLE="$PWD/.tools/codex/codex"
python3 scripts/run.py
```

StackBridge explicitly passes its model and execution settings and ignores user CLI configuration/rules and inherited AGENTS.md content for these requests. Changing the interactive CLI's default model in `config.toml` does not override `STACKBRIDGE_CODEX_MODEL` in this app. This integration is enabled only in development/test.

## Verify generation and troubleshoot

Setup and `login status` do **not** make a model request. To verify actual access, start the app, sign in to StackBridge, enter synthetic skills/experience and a project goal, then request a curriculum. This sends that context to OpenAI and uses your account allowance. Review the proposal before accepting; generating it is not evidence that its teaching is correct. Resume import additionally needs the installed PDF environment; the Python launcher selects it automatically.

| Symptom | Check |
| --- | --- |
| `codex` not found in your terminal | Use the project-local executable shown above; setup does not change permanent PATH. |
| Login succeeds but the app says unavailable | Start both as the same OS user; use the same executable and `CODEX_HOME`. Restart the server after environment changes. |
| Signed in to desktop/browser, CLI not signed in | Run `login` and `login status` with the exact CLI selected for StackBridge. |
| Unsupported model or exhausted allowance | Choose a model available to your CLI account with `STACKBRIDGE_CODEX_MODEL`, or resolve the account limit. Desktop model availability can differ. |
| Unknown CLI flag / malformed response | Check `--version`; the adapter was verified with 0.147.0. Setup reuses existing versions rather than silently replacing them. |
| Request times out | Check account/network/model access first. For slow but working requests, increase `STACKBRIDGE_CODEX_TIMEOUT_MS` and restart. Retry explicitly; saved plans/progress remain available. |
| Ollama coach works but curriculum/review fails | Those features require signed-in Codex CLI even when the coach backend is `http`. |

## Run under the signed-in user

The following is the lower-level Windows Mix startup equivalent. Use an ordinary PowerShell terminal, not Run as administrator. Complete CLI installation/sign-in above first; this project does not provision an account.
The verified native Windows CLI is **0.147.0**, authenticated using ChatGPT.

```powershell
codex --version
codex login status
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
$env:STACKBRIDGE_CODEX_MODEL = 'gpt-5.6-sol'
.\scripts\mix.ps1 phx.server
```

`STACKBRIDGE_CODEX_EXECUTABLE` optionally specifies a native executable path.
Otherwise it is found on PATH. `STACKBRIDGE_CODEX_TIMEOUT_MS` defaults to 120000.
This backend is enabled only in development/test, not production. Restart the
server after changing environment variables. Switching to `http` restores the
existing configured Ollama/OpenAI-compatible transport.

The adapter starts `codex exec` directly with separate arguments, **without
administrator elevation or a sandbox account**. `--sandbox danger-full-access`
implements the owner's explicit unsandboxed requirement; it is not an isolation
boundary. Shell, browser, plugins/apps, hooks, memories and other integrations
are disabled for text-only generation. User configuration and exec rules are
ignored, and inherited AGENTS.md context is disabled, while the normal user's existing authentication remains available.
Each call has a temporary working directory outside the checkout and an
ephemeral session. The input pipe is closed so the CLI cannot wait for more text.
No model-generated commands are requested. The child inherits an allowlist of
OS/user-profile/network environment variables, not application/OAuth/API secrets.

This **sends context to OpenAI** and uses the signed-in account's allowance and
provider retention settings. It is not self-hosted inference and its allowance
is separate from the HTTP spending ledger. No API key, paid API usage or new
subscription was configured. Model names/access can differ from the desktop:
`gpt-6.1-sol` was rejected by the standalone CLI; the account's CLI catalog listed
`gpt-5.6-sol`, which completed the checks.

## Bounds, failures and existing work

Calls retain the exact existing prompts and JSON schemas. CLI input is limited
to 32000 serialized bytes, final JSON to 64000 bytes and diagnostic output to
128000 bytes. The CLI has no verified equivalent of the HTTP 600-token cap;
that cap remains enforced on HTTP only. CLI stages are bounded by schema,
bytes and elapsed time, not an asserted token/spending ceiling. Calls do not
automatically retry. Native diagnostics are drained without being shown/logged
by the adapter. Missing installation, nonzero exits (including login/allowance
failures), timeout and malformed output yield recoverable messages.

A monitored native-process owner stops the specific child on timeout, excessive
output or caller cancellation. Windows uses taskkill on the port's own PID under
the current user token; Unix uses TERM. Termination gets its own two-second bound.
The port-close race after a fast exit is harmless. Normal returned calls remove
their temporary directory in an after block; abrupt application/OS termination
can leave temporary files, so ephemeral mode is not a provider-retention promise.
Erlang's [port lifecycle documentation](https://www.erlang.org/doc/system/ports.html)
explains why closing a port alone requires cooperation from the external program.

No database schema or saved-plan format changes. The generator still proposes,
domain validation still rejects invalid content, and acceptance is explicit and
revision-locked. Replacing a curriculum retains its archived text and notebooks.
Backend switching never rewrites progress. Existing notebook/evidence text and
account identity are excluded from model input. The in-app privacy disclosure
now explicitly describes OpenAI processing; the separate public static policy
copy was not redeployed in this change.

## Repeat the comparison

Run each command in a separate terminal invocation: the Windows helper exits
its shell. Both use the same synthetic experienced C# / xUnit / EF Core profile,
completed functional skill, ticket-tracker destination and three behavior groups.
No real learner is read. Each generates every stage before a short SQL
transaction verifies acceptance, a new lesson notebook and completion, and the
original skill completion/notebook; the transaction then rolls everything back.

```powershell
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
$env:STACKBRIDGE_CODEX_MODEL = 'gpt-5.6-sol'
.\scripts\mix.ps1 stackbridge.curriculum.check
```

```powershell
$env:STACKBRIDGE_LLM_BACKEND = 'http'
$env:STACKBRIDGE_LLM_MODEL = 'qwen3:8b'
.\scripts\mix.ps1 stackbridge.curriculum.check
```

## Observed curricula, not reordering scores

One run per backend, identical application prompt/schema/reference notes.
These are end-to-end times including generation, local process/provider startup
and the rolled-back persistence check. Different milestone counts mean different
numbers of calls; no latency distribution or consistent model ranking is claimed.

| | Codex CLI / GPT-5.6 Sol | Ollama / Qwen3 8B |
|---|---|---|
| Total time | 46115 ms | 39842 ms |
| Milestones / lessons | 4 / 4 | 5 / 5 |
| Actual sequence | Domain rules → ExUnit → trusted persistence → LiveView | Title validation → close → open query → persistence → LiveView |
| Title teaching | Explicit trimming, blank/1/120/121 boundaries, open default | Suggests slicing to fit, which conflicts with rejecting overlong titles |
| Status protection | Persistence/UI checks reject externally supplied valid status values | Suggests casting status input; checks often confuse forgery with invalid enum values |
| Persistence | Explicit Repo persistence, restart check, rejection of supplied status | Mentions Repo, but query stage assumes persistence before its dedicated lesson |
| C# bridge | Connects tracked mutation/SaveChanges to returned values and explicit Repo operations | Mostly repeats a generic mutation/immutability phrase |
| Acceptance/notebook check | Passed and rolled back | Passed and rolled back |

Full synthetic outputs: [Codex](curriculum-codex-example.json) and
[Ollama](curriculum-ollama-example.json). Only final validated proposal data is
included; raw CLI/server logs, reasoning, identities and credentials are excluded.

**Assessment:** Codex is the more useful proposal in this sample, especially on
observable checks and mass-assignment protection. It is not an expert-approved
curriculum: domain rules/tests are repeated across stages, and four 30-minute lessons
look optimistic for a beginner. One compact lesson cannot explain all Ecto or
LiveView setup. Neither output proves that a learner can implement the app.
Explicit human review and the original behavior contract remain authoritative.

The actual launch reported **Administrator token: False**. A separate real Codex
practice call also passed the existing no-reorder/unfinished-exercise contract.
Deterministic tests cover argument boundaries, environment filtering, native exit,
timeout/output limits, missing executable, invalid JSON, disabled CLI, provider
failure and LiveView preservation of accepted curricula, both notebook types,
completion and previously reviewed draft stages. No personal/demo account was
reset or used for inference.
