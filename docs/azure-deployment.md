# Azure deployment progress

**Historical setup:** StackBridge cloud hosting was retired at the owner's request. See [current local operation and retirement](cloud-retirement.md). The resource/deployment descriptions below are historical evidence.

Verified December 4, 2026. Azure CLI account access works for the user-selected subscription. Commands target it explicitly; the default CLI subscription is unchanged.

Provisioned and read back:

| Resource | Name | Region / tier |
|---|---|---|
| Resource group | `rg-stackbridge-free` | Canada Central |
| Linux App Service plan | `asp-stackbridge-free` | `B1`, `Basic`, one instance |

The plan was initially created as F1 Free, then upgraded to Basic B1 after the user explicitly authorized the minimum paid tier for native custom-domain support. Its original name remains unchanged. Read-back confirms `B1`, `Basic`, capacity 1 and `Ready`. Existing application resources were left untouched; no paid registry, database or monitoring resource was created.

Microsoft's retail pricing API reported Canada Central Linux B1 at USD 0.018/hour on December 4, 2026, approximately USD 13.14 for 730 hours before taxes and other services. The plan accrues hosting charges while provisioned, including before the application is deployed. This is a retail estimate, not a subscription invoice quote. The authorization covers this hosting upgrade only.

The subscription is pay-as-you-go, not proof of a new-account PostgreSQL free entitlement. Neon PostgreSQL is configured and migrated; Zoho SMTP settings are stored securely. The application is healthy. Real email confirmation and fresh sign-in recovered saved learning data in an independent browser. A physical second-device test remains for the user.

The public address is `stackbridge.byteforge.biz`, bound to the isolated `byteforge-stackbridge` web app. Cloudflare has its CNAME and Azure ownership TXT record; unrelated DNS records were left unchanged. The Azure-managed certificate is bound with SNI and was verified through a normal TLS 1.3 connection, with the correct DNS name and expiry June 4, 2027. The installed CLI's certificate binding hit a deserialization bug; the documented ARM hostname-binding API completed the same operation successfully. Do not increase the instance count or hosting tier without authorization.

The public release image is `ghcr.io/paulstsmith/stackbridge:bc702eb8a9aa9669c29fa0651be43dee7f36b54a`, published from the matching source commit by the explicit image workflow. Azure uses that immutable tag, port 4000, HTTPS-only access, TLS 1.2 minimum and Always On within the existing B1 plan. Startup uses `/app/bin/server` directly; the application supervisor runs release migrations before serving requests. The earlier shell wrapper failed with an unterminated quoted string. WebSockets are enabled for LiveView. A generated session-encryption secret is held in Azure settings; the temporary transfer file was removed. No database or sender credentials are invented to make an incomplete deployment appear healthy.

Provider status: all three are configured and live-tested on December 4. Google and GitHub client IDs/secrets were transferred in memory into Azure settings and setting names read back without values. The temporary transfer server and authorization file were removed. Microsoft retains its existing six-month secret.

| Provider | Configuration | Verified live behavior |
|---|---|---|
| GitHub | Existing StackBridge OAuth app; exact `/auth/github/callback`; read-only profile/email; no repository scope | Consent, explicit linking, logout and fresh login recovered the existing account and saved learning |
| Google | Dedicated StackBridge project `scenic-patrol-516720-t4`; web client; exact `/auth/google/callback`; no JS origins; basic OpenID/profile/email; External/In production | Consent, explicit linking, logout and fresh login recovered the existing account and saved learning |
| Microsoft | Organizational/personal registration; `common` authority; exact `/auth/microsoft/callback`; basic OpenID/profile/email | Human completed ByteForge personal-account passkey; consent, linking, logout and fresh login recovered the existing account and saved learning |

Google audience now reads **External / In production**. Its domain-ownership branding blocker was resolved; the verified logo/branding was published and the console confirms it is being shown to users. A new school-account signup test has not yet been performed. Microsoft displays an unverified publisher notice; no organizational tenant/admin-consent flow was tested. All three identities were explicitly linked after recent email authentication; no email-based automatic merge was enabled.

Neon: dedicated project **StackBridge**, PostgreSQL 18, Free plan, US East (N. Virginia), non-expiring production branch. Scale-to-zero after five minutes idle is verified. `DATABASE_URL`, `DATABASE_SSL=true` and `POOL_SIZE=5` are stored in Azure. All six repository migrations completed successfully over certificate/hostname-verified TLS; `profiles`, `users`, `users_tokens`, `user_identities` and `schema_migrations` were verified through SQL and a separate Neon-console connection. No local development profiles were uploaded. The temporary credential-transfer service was stopped and its authorization file removed.

Zoho: dedicated app password stored only in Azure; sender and username use the existing mailbox, relay `smtppro.zoho.com`, port 587, mandatory STARTTLS. Direct SMTP authentication succeeded. The first live confirmation exposed OTP certificate chain depth limits; the release now allows five intermediates while retaining CA and hostname verification.

Verified email flow: Zoho delivered confirmation and magic-link messages to the user-approved mailbox. Confirmed the account, saved a path, notebook/evidence and a completed Elixir step, reloaded, logged out, and recovered the same work through a fresh sign-in in an independent browser. Anonymous lesson access showed no saved private notebook. No physical second device was used.

Next: verify first-time public Google signup with the approved school account and let the user check their physical second device. The hosted coach still needs an externally reachable inference provider; its local Ollama endpoint is not a cloud service. Keep all runtime credentials out of source and logs.

Official references: [Linux custom-container quickstart](https://learn.microsoft.com/en-us/azure/app-service/quickstart-custom-container), [App Service limits](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits), and [Linux pricing](https://azure.microsoft.com/en-us/pricing/details/app-service/linux/).
