# Codex CLI backend and curriculum comparison

Verified December 5, 2026. This is an optional backend for both coach proposals
and staged curricula. Ollama remains the default. No hosting was recreated.

## Run under the signed-in user

Use an ordinary PowerShell terminal, not Run as administrator. Install/sign in
to Codex separately if necessary; this project does not provision an account.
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
