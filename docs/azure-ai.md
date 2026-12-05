# Azure AI setup and pricing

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

Example assumes 2,000 input and 600 total billable output tokens per request, no cache discount, taxes or currency conversion. Reasoning tokens consume output budget. Rates are retail, not a negotiated subscription quote. GPT-4.1 nano/mini price queries did not return matching meters; their earlier estimates are not verified here.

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
