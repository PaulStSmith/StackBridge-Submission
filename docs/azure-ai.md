# Azure AI setup and pricing

**Historical setup:** StackBridge cloud hosting was retired at the owner's request. See [current local operation and retirement](cloud-retirement.md). The resource/deployment descriptions below are historical evidence.

Checked December 4, 2026 using the explicitly targeted StackBridge subscription.

## Resource

- Microsoft.CognitiveServices registered successfully.
- Resource: ai-stackbridge-byteforge, existing rg-stackbridge-free.
- Kind OpenAI, S0, Canada Central; provisioning state Succeeded.
- Endpoint: https://ai-stackbridge-byteforge.openai.azure.com/ .
- Model deployment list returned empty. No dedicated inference compute or provisioned throughput was created.
- No API keys were retrieved, and no application configuration was changed.
- Resource setup is complete; hosted coaching is not yet configured or verified.

## Verified public retail rates

Source: Microsoft Azure Retail Prices API, api-version 2023-01-01-preview, productName Azure OpenAI GPT5, armRegionName canadacentral, priceType Consumption. Standard Global input/output meters, excluding priority, batch, cached input, long context and Pro.

| Model | Input USD / 1M | Output USD / 1M | Example USD / 1,000 requests |
|---|---:|---:|---:|
| GPT-5.4 nano | 0.20 | 1.25 | 1.15 |
| GPT-5.4 mini | 0.75 | 4.50 | 4.20 |
| GPT-5.4 | 2.50 | 15.00 | 14.00 |

Example assumes 2,000 input and 600 total billable output tokens per request, no cache discount, taxes or currency conversion. Reasoning tokens consume output budget. Rates are retail, not a negotiated subscription quote. The later East US 2 review below resolves the GPT-4.1 mini meters, which use abbreviated names and 1K units.

API: https://prices.azure.com/api/retail/prices
Microsoft guidance: https://learn.microsoft.com/en-us/azure/foundry-classic/openai/faq#where-do-i-access-pricing-information-for-legacy-models-which-are-no-longer-available-for-new-deployments

## Availability and next steps

- The Canada Central model catalog lists GlobalStandard for GPT-4.1 nano/mini and GPT-5.4 nano/mini/full.
- Subscription usage API reports limit 0 for OpenAI.GlobalStandard.gpt-5.4, gpt-5.4-nano, gpt-5.4-mini and gpt-5.4-pro. Catalog presence is not deployment entitlement.
- Smaller base-model quota was not conclusively reported: matching GPT-4.1 records were fine-tuning quotas and must not be interpreted as base inference capacity.
- Request suitable quota or inspect an alternative region before deploying. Do not automatically select paid reserved capacity as a fallback.
- Global Standard describes processing scope, not a guarantee of Canadian inference residency; update privacy disclosure before enabling it.
- Add durable per-user allowances and a global application budget before public inference. Azure budget notifications are not a hard cutoff.
- Confirm a deployment and actual structured-output smoke test before claiming the hosted coach works.

Paid credit packs and a free daily allowance remain proposals, not implemented billing or entitlements.

## Owner spending limit

The owner explicitly set a US$5 maximum on December 4, 2026. Interpret this conservatively as a total AI budget, with no automatic reset or top-up; it is not a monthly allowance and does not cover existing App Service hosting.

Public network access on ai-stackbridge-byteforge was changed to Disabled and read back successfully. There are no model deployments or private endpoints created by this setup. No inference requests were sent. Resource tags record ai_budget_usd=5 and ai_budget_period=total; tags are documentation, not billing enforcement.

Do not enable remote inference until an application-enforced, durable global reservation ledger is deployed and verified across concurrent requests/restarts. Reserve conservatively before every attempt, bound input and total output/reasoning tokens, disable redirects/retries and retain reservations after timeouts/unknown outcomes. Provider failures can still be billable even when learner credits are restored. Fail closed on unknown pricing, unsupported models or unavailable accounting. Leave a safety reserve below US$5 rather than consuming the full ceiling in estimates. No premium-model or payment setup overrides this owner's limit.

Azure budget alerts are not a hard financial cap, and no such cap is claimed to exist. Re-enabling the endpoint before these safeguards would violate this operational gate. Taxes, currency conversion and the owner's other Azure services are separate from model token charges.

## Implemented spending gate (D30)

StackBridge.Coach.Budget wraps the coach transport, including synthetic transports. The only exemption is explicitly configured loopback HTTP inference in dev/test; production never exempts local addresses. No new routes or authentication pipelines are added. Existing authenticated planner requests enter the same shared domain guard.

The migration seeds one global coach_budgets row exactly once. Before each remote attempt, a conditional UPDATE increments integer reserved_cents and attempts only if the total stays at or below 400 cents. The update completes before network I/O; no HTTP call runs inside the ledger transaction. All app instances must share the same production database. Missing records, failed queries or exhausted allowance prevent transport. No automatic monthly reset, startup seeding, top-up or release/refund API exists. Database restoration/rollback or another app calling Azure directly is outside this guarantee; preserve this accounting with backups and do not roll it back after paid use.

Allowed deployment names and fixed owner-budget reservations:

| Deployment | Required Azure model | Reservation / attempt |
|---|---|---:|
| stackbridge-basic | GPT-4.1 mini Global Standard | US$0.04 |
| stackbridge-nano | GPT-5.4 nano | US$0.02 |
| stackbridge-mini | GPT-5.4 mini | US$0.08 |
| stackbridge-premium | GPT-5.4 | US$0.25 |

These are conservative reservations, not learner prices or measured Azure charges. Input is limited to a 32,000-byte text/schema JSON payload, with an 8K-token framing allowance used in pricing review. At most 600 total completion tokens including reasoning are permitted, reasoning is explicitly none, and tools/images/audio/priority fields are rejected. Reservations exceed twice the reviewed Global Standard rates under these bounds. They remain consumed even when a request fails, returns invalid output, or the worker dies. There are no automatic retries or redirects. A provider can charge for failed processing; learner-credit refunds must never refund this owner ledger.

Remote access defaults off. Enabling requires STACKBRIDGE_LLM_REMOTE_ENABLED=true and STACKBRIDGE_LLM_PRICE_REVIEW=2026-12-04, the exact approved endpoint https://ai-stackbridge-byteforge-us.openai.azure.com/openai/v1/chat/completions, and an approved deployment name in STACKBRIDGE_LLM_MODEL. Rate approval expires after December 11, 2026 UTC; refresh code/rate evidence before later use. Operations must verify each actual Azure deployment model/version and pin versions before enabling; deployment aliases alone do not prove the underlying model. Do not deploy more expensive models under these names.

Azure public access remains disabled and no model is deployed. This implementation does not itself enable inference. The four-dollar reservation ceiling leaves one dollar unallocated, but is not a provider-issued hard cap on taxes, price changes, other Azure consumers or other billing accounts. No paid requests were used to test it.


## Token-based input limits

D30 also incorporates the owner's request for a tokenizer-based free allowance.
An offline pure-Elixir o200k_base tokenizer uses bundled, checksum-verified OpenAI
rank data. Reference fixtures use published English, arithmetic and Japanese
counts. Provenance and MIT licenses are under stack_bridge/priv/tokenizer/.

The basic deployment admits at most 2,000 tokens including the full JSON request
and a 512-token chat-framing margin. Mini and premium server-selected deployments
have 8,000 and 12,000 token allowances. These limits are deployment policies;
payment entitlements and a model selector have not been implemented. They do not
let a free user select an unpurchased premium model. Local Ollama is exempt from
this OpenAI-specific tokenizer, which is not Qwen's encoding.

Checks run before reserving any budget. Oversized prompts are rejected with a
specific shorten-your-input message, never silently truncated. The byte limit,
600 completion-token cap and global lifetime reservations still apply. No exact
provider billing-token claim or unlimited reasoning allowance is introduced.

Local verification: 179 ExUnit tests passed, including concurrent final-slot
reservations, retained failed-call reservations, missing accounting, expired
price approval, prompt overflow, published tokenizer reference counts and the
paused-coach LiveView flow. Explicit formatting and warnings-as-errors compilation
passed. No paid model requests were sent.

Deployment verification: public verify run 47454971390 passed SQLite/PostgreSQL,
179 tests, existing asset/exporter checks and the running-release tokenizer/ledger
RPC assertions. Image run 47454851029 succeeded for implementation bc702eb.
Azure selected ghcr.io/paulstsmith/stackbridge:bc702eb8a9aa9669c29fa0651be43dee7f36b54a; /health returned 204.
AI public access was read back as Disabled. Live planner loaded successfully,
but the existing browser account had no saved path; no account/profile changes
or paid coach requests were made to manufacture a live test. Hosted successful
inference remains unverified and blocked by quota and activation configuration.

## East US 2 deployment attempt and account review (D31)

After the owner requested a stronger coach, Codex created
ai-stackbridge-byteforge-us in East US 2 (OpenAI/S0) with public access Disabled.
The subscription reports quota 200 for GPT-4.1 mini Global Standard and GPT-5.4
mini Data Zone Standard. Quota does not establish account authorization.

The Azure Retail Prices API was checked for East US 2 Consumption meters:

| Candidate | Input USD / 1M | Output USD / 1M | Meter evidence |
|---|---:|---:|---|
| GPT-4.1 mini Global Standard | 0.40 | 1.60 | gpt 4.1 mini Inp glbl / Outp glbl, USD per 1K |
| GPT-5.4 mini US Data Zone | 0.825 | 4.95 | 5.4 mini Inp Dz / Opt Dz, USD per 1M |

The basic deployment has a 2K whole-prompt allowance and 4-cent reservation;
mini's existing 8-cent reservation covers the reviewed US Data Zone rates.
GPT-4.1 receives no reasoning-effort field because it does not support one.
No budget ceiling was increased. Conditional US inference disclosure was added
to the privacy notice; Global processing may occur internationally.

Creation of stackbridge-basic (GPT-4.1 mini 2025-04-14, GlobalStandard, capacity 1)
and stackbridge-mini (GPT-5.4 mini 2026-03-17, DataZoneStandard, capacity 1) both
failed with HTTP 400, error 715-123420: unusual account activity. Both resources
have zero deployments and disabled public access. No inference requests or keys
were used; application remote activation settings were unchanged.

The owner approved and Codex submitted a Basic/free support request for account
verification/backend restriction review. Email replies were selected and advanced
diagnostics declined. No paid support upgrade was selected. Contact information
and ticket identifiers stay outside the public repository. Microsoft must resolve
the restriction before a real Azure comparison can run. Do not retry across
regions to bypass this account security block. See [coach evaluation](coach-evaluation.md)
for the verified local baseline and acceptance flow.
