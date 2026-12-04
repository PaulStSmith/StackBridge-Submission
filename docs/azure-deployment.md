# Azure deployment progress

Verified December 4, 2026. Azure CLI account access works for the user-selected subscription. Commands target it explicitly; the default CLI subscription is unchanged.

Provisioned and read back:

| Resource | Name | Region / tier |
|---|---|---|
| Resource group | `rg-stackbridge-free` | Canada Central |
| Linux App Service plan | `asp-stackbridge-free` | `B1`, `Basic`, one instance |

The plan was initially created as F1 Free, then upgraded to Basic B1 after the user explicitly authorized the minimum paid tier for native custom-domain support. Its original name remains unchanged. Read-back confirms `B1`, `Basic`, capacity 1 and `Ready`. Existing application resources were left untouched; no paid registry, database or monitoring resource was created.

Microsoft's retail pricing API reported Canada Central Linux B1 at USD 0.018/hour on December 4, 2026, approximately USD 13.14 for 730 hours before taxes and other services. The plan accrues hosting charges while provisioned, including before the application is deployed. This is a retail estimate, not a subscription invoice quote. The authorization covers this hosting upgrade only.

The subscription is pay-as-you-go, not proof of a new-account PostgreSQL free entitlement. A separate free database choice is pending. The current production release requires PostgreSQL and real SMTP configuration, so no working StackBridge web application or live URL is claimed yet.

The intended public address is `stackbridge.byteforge.biz`. Basic B1 supports native custom-domain binding and an Azure-managed TLS certificate; the application, DNS ownership verification, hostname binding and certificate still need configuration. Do not increase the instance count or hosting tier without authorization.

Next: settle free PostgreSQL and email delivery, publish the reviewed release image without a paid Azure registry, create/configure the web application, migrate and test persistence, then configure the final Google/GitHub/Microsoft callback addresses. Keep all runtime credentials out of source and logs.

Official references: [Linux custom-container quickstart](https://learn.microsoft.com/en-us/azure/app-service/quickstart-custom-container), [App Service limits](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits), and [Linux pricing](https://azure.microsoft.com/en-us/pricing/details/app-service/linux/).
