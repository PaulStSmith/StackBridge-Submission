# Agent evidence

`session-redacted.jsonl` is a filtered export of the actual local Codex conversation, not a reconstructed narrative. `manifest.json` records its source digest, export time, retained event count and omission counts. This is the refreshed December 7 point-in-time snapshot of the current project conversation; later work can follow its export timestamp. The earlier snapshot and its original manifest are preserved as `session-initial-redacted.jsonl` and `initial-manifest.json`; they are not represented as a complete combined transcript.

The exporter allowlists user requests, public assistant commentary/final messages and tool invocation names. It excludes injected system/developer context, internal reasoning, session/account metadata, tool arguments and all tool outputs. Host paths, emails, account names, UUIDs and recognizable credentials in retained messages are redacted. Some messages therefore have incomplete links or shortened lines.

Agent configuration lives in the root and application `AGENTS.md` files. Real decisions and human steering are recorded in `.worklog/README.md`; git history is preserved without squashing or rebasing. No additional custom agent plugins were used for implementation.

To refresh the export, run `python scripts/export_agent_session.py <local-session.jsonl> evidence --redact <local-username> --redact <account-name>`, adding further identifiers as necessary. Then run the sanitizer tests and review the output for disclosure before committing. Redaction inputs and the source path are not stored in the manifest. Never copy the original session into either repository.
