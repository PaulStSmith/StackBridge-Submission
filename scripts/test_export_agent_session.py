"""Regression checks for the evidence export's exclusion and redaction boundaries."""

import json
import unittest
from export_agent_session import public_events, sanitize_text


class ExportSessionTest(unittest.TestCase):
    """Ensure sensitive channels and local identity cannot leak into public evidence."""

    def test_only_public_messages_and_invocation_names_survive(self):
        """Reject internal reasoning and payloads even when they resemble normal messages."""
        items = [
            {"type": "message", "role": "developer", "content": [{"type": "input_text", "text": "INTERNAL_SECRET"}]},
            {"type": "message", "role": "assistant", "channel": "analysis", "content": [{"type": "output_text", "text": "PRIVATE_REASONING"}]},
            {"type": "function_call", "name": "tools.example", "arguments": "PRIVATE_ARGUMENTS"},
            {"type": "function_call_output", "output": "PRIVATE_OUTPUT"},
            {"type": "message", "role": "user", "content": [{"type": "input_text", "text": "Build StackBridge"}]},
            {"type": "message", "role": "assistant", "channel": "final", "content": [{"type": "output_text", "text": "Done"}]},
            {"type": "message", "role": "assistant", "phase": "commentary", "content": [{"type": "output_text", "text": "Public progress"}]},
            {"type": "message", "role": "assistant", "phase": "analysis", "content": [{"type": "output_text", "text": "PRIVATE_PHASE"}]},
        ]
        raw = "\n".join(json.dumps({"type": "response_item", "payload": item}) for item in items)
        events, omitted = public_events(raw)
        serialized = json.dumps(events)
        self.assertEqual(len(events), 4)
        self.assertNotIn("PRIVATE_", serialized)
        self.assertNotIn("INTERNAL_SECRET", serialized)
        self.assertTrue(omitted)

    def test_identifiers_and_credentials_are_redacted(self):
        """Remove representative paths, email, account names, UUIDs and API token shapes."""
        text = 'User ExampleAccount test@example.com id 12345678-abcd-abcd-abcd-123456789abc\nC:\\Users\\example\\secret folder\\file.txt\nsk-' + 'a' * 24
        cleaned = sanitize_text(text, ["ExampleAccount"])
        for fragment in ("ExampleAccount", "test@example.com", "12345678-abcd", "C:\\Users", "sk-" + "a" * 24):
            self.assertNotIn(fragment, cleaned)


if __name__ == "__main__":
    unittest.main()
