# Azure deployment progress

Verified December 4, 2026. Azure CLI account access works for the user-selected subscription. Commands target it explicitly; the default CLI subscription is unchanged.

Provisioned and read back:

| Resource | Name | Region / tier |
|---|---|---|
| Resource group | `rg-stackbridge-free` | Canada Central |
| Linux App Service plan | `asp-stackbridge-free` | `F1`, `Free` |

The create response used Azure's internal `U13` / `LinuxFree` names; a subsequent plan read returned `F1` / `Free`. No paid plan, registry, database or monitoring resource was created. Existing application resources were left untouched.

The subscription is pay-as-you-go, not proof of a new-account PostgreSQL free entitlement. A separate free database choice is pending. The current production release requires PostgreSQL and real SMTP configuration, so no working StackBridge web application or live URL is claimed yet.

F1 is intended for testing and has resource quotas and idle suspension. It does not offer native custom-domain binding. The intended public address is `stackbridge.byteforge.biz`; its Cloudflare routing and HTTPS approach still need configuration. Do not upgrade the hosting SKU as a workaround without the user's explicit authorization.

Next: settle free PostgreSQL and email delivery, publish the reviewed release image without a paid Azure registry, create/configure the web application, migrate and test persistence, then configure the final Google/GitHub/Microsoft callback addresses. Keep all runtime credentials out of source and logs.

Official references: [Linux custom-container quickstart](https://learn.microsoft.com/en-us/azure/app-service/quickstart-custom-container), [App Service limits](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits), and [Linux pricing](https://azure.microsoft.com/en-us/pricing/details/app-service/linux/).
