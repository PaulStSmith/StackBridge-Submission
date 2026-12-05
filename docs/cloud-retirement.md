# Cloud retirement and local operation

On December 4, 2026, the owner requested deletion of StackBridge cloud hosting
after confirming the hackathon does not require a hosted service. This retires
only StackBridge infrastructure, not other ByteForge apps or the domain itself.

Before removal, the app was stopped to freeze learning writes. A read-only,
TLS-verified export preserved account labels, owned learning profiles and the
non-renewing AI spend ledger. A Windows DPAPI-encrypted local backup passed a
decrypt/compare round trip. The two account labels and one demo learning profile
were imported into the existing local SQLite database without overwriting local
workspaces; every imported learning field was compared against the export. The
larger local/cloud budget reservation is retained, never reset. Password hashes,
cloud sessions, OAuth identities and runtime credentials were deliberately not
imported. Backup/import tooling and private data stay ignored outside git.

The dedicated Neon StackBridge project was deleted through its console; the
console confirmed success and no active projects. Neon displays a recovery period
before permanent removal, so this is not a claim of immediate backup erasure.
After specific final confirmation, the StackBridge CNAME and Azure ownership TXT
records were removed from Cloudflare. No mailbox/domain-wide DNS records changed.
The connector repeatedly requested reauthorization after accepting authentication;
the Cloudflare dashboard was used to finish the approved DNS removal.

Azure's StackBridge-only group contained the web app, isolated B1 App Service
plan, custom-domain certificate and two disabled, undeployed AI accounts. All
other apps were checked to use different plans before group deletion. The group
deletion was requested after data preservation and DNS removal. Final Azure
read-back is recorded below when deletion completes. No paid model inference
was used. Existing accrued hosting charges are not reversed by deleting resources.

Repositories, source history, CI and container build artifacts are retained.
Provider registrations and the existing mailbox are not hosting resources and
were not deleted; their former public callbacks no longer reach StackBridge.
Cloud-specific setup/evaluation documents remain historical records, not claims
of an active deployment.

## Run locally

```powershell
.\scripts\mix.ps1 ecto.migrate
.\scripts\mix.ps1 phx.server
```

Open `http://localhost:4000`. For either imported account, request an email login
link and open `http://localhost:4000/dev/mailbox` to follow it. Cloud sessions and
confirmation links do not become local credentials. Local account isolation still
applies. Keep Ollama running with `qwen2.5:7b-instruct` for real coaching. External
courses and explicitly selected external images still require Internet access.

The encrypted private backup is under the ignored `.tools` directory and is bound
to the current Windows user/machine. Do not treat it as a portable recovery copy
or commit it to either repository. Protect the local SQLite database as personal
data; its account/profile rows are not part of the public submission.

## Final verification

Azure's resource list returned no StackBridge resources, the group lookup returned
ResourceGroupNotFound, and `group exists` returned false. The five unrelated web
apps remained listed. Cloudflare showed Records successfully deleted for the two
approved records. Neon showed no active projects and its successful-deletion
message, with provider recovery retention still pending. These checks establish
service removal, not an invoice credit or erasure from every provider backup.

The local server started on loopback port 4000 and its database-backed health
endpoint returned 204. The learning import verified two account labels and one
profile without copying authentication secrets. 189 tests, formatting and
warnings-as-errors compilation passed after updating the privacy text. No new
cloud replacement was provisioned; local Ollama remains the model provider.
