"""Export a privacy-filtered Codex JSONL session without copying the raw log.

Only user requests, public assistant messages and tool invocation names survive.
Developer/system context, model reasoning, tool arguments and tool outputs are
excluded rather than relying on regexes to discover every possible secret.
"""

import argparse
import hashlib
import json
import re
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path


def sanitize_text(text, identifiers=()):
    """Remove host paths, emails, account identifiers, UUIDs and credential patterns."""
    text = re.sub(r"<oai-mem-citation>.*?</oai-mem-citation>", "", text, flags=re.DOTALL)
    text = re.sub(r"(?i)\b[A-Z]:[\\/][^\r\n<>\"]+", "[LOCAL_PATH]", text)
    text = re.sub(r"(?<![:/\w])/(?:Users|home|mnt|tmp|workspace)/[^\s<>\"]+", "[LOCAL_PATH]", text)
    text = re.sub(r"[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}", "[EMAIL]", text)
    text = re.sub(r"(?i)\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b", "[ID]", text)
    for identifier in identifiers:
        if identifier:
            text = re.sub(re.escape(identifier), "[ACCOUNT]", text, flags=re.IGNORECASE)
    text = re.sub(r"\b(?:gh[pousr]_[A-Za-z0-9_]+|github_pat_[A-Za-z0-9_]+|sk-[A-Za-z0-9_-]{16,}|AIza[A-Za-z0-9_-]{20,})\b", "[CREDENTIAL]", text)
    return re.sub(r"(?i)(token|api[_-]?key|password|secret)=([^\s&]+)", r"\1=[CREDENTIAL]", text)


def public_events(raw, identifiers=()):
    """Allowlist public session events and report exclusions without retaining their contents."""
    events = []
    omitted = Counter()
    for line in raw.splitlines():
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            omitted["incomplete_or_invalid_record"] += 1
            continue
        payload = event.get("payload", {})
        if event.get("type") != "response_item":
            omitted["internal_metadata"] += 1
            continue
        kind = payload.get("type")
        if kind in ("function_call", "custom_tool_call"):
            events.append({"timestamp": event.get("timestamp"), "type": "tool_call", "name": payload.get("name", "unknown")})
            continue
        if kind != "message" or payload.get("role") not in ("user", "assistant"):
            omitted["nonpublic_or_tool_output"] += 1
            continue
        channel = payload.get("channel") or payload.get("phase")
        if payload.get("role") == "assistant" and channel not in ("commentary", "final", "final_answer"):
            omitted["nonpublic_assistant_channel"] += 1
            continue
        text = "\n".join(part.get("text", "") for part in payload.get("content", []) if part.get("type") in ("input_text", "output_text", "text"))
        if text.startswith("<send_user_message_question_reply>"):
            # Retain the actual clarification, not opaque client-side item identifiers.
            answers = json.loads(text.split(">", 1)[1].rsplit("<", 1)[0].strip())
            text = "\n".join(f"Question: {item['question']}\nAnswer: {item['answer']}" for item in answers)
        if not text.strip() or len(text) > 10000 or text.lstrip().startswith(("# AGENTS.md", "<environment_context>", "<permissions instructions>")):
            omitted["injected_context_or_empty_message"] += 1
            continue
        events.append({"timestamp": event.get("timestamp"), "type": "message", "role": payload["role"], "channel": channel, "text": sanitize_text(text, identifiers)})
    return events, dict(omitted)


def export_session(source, destination, identifiers=()):
    """Write only the filtered snapshot and a non-identifying audit manifest."""
    raw_bytes = source.read_bytes()
    events, omitted = public_events(raw_bytes.decode("utf-8"), identifiers)
    destination.mkdir(parents=True, exist_ok=True)
    target = destination / "session-redacted.jsonl"
    target.write_text("".join(json.dumps(event, ensure_ascii=False) + "\n" for event in events), encoding="utf-8")
    manifest = {"format": "filtered-codex-session-v1", "exported_at": datetime.now(timezone.utc).isoformat(), "source_sha256": hashlib.sha256(raw_bytes).hexdigest(), "event_count": len(events), "omitted_record_counts": omitted, "policy": "Allowlisted public messages and invocation names only; no raw source, arguments, outputs, account metadata or reasoning."}
    (destination / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return manifest


def main():
    """Parse explicit local paths; no account discovery, network calls or raw copies occur."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--redact", action="append", default=[], help="Additional local/account identifiers to redact; repeat as needed")
    args = parser.parse_args()
    manifest = export_session(args.source, args.destination, args.redact)
    print(f"Exported {manifest['event_count']} public events; raw session remains outside the repository.")


if __name__ == "__main__":
    main()
