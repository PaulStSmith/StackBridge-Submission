"""Check installer failure boundaries without downloading packages or reading secrets."""

import contextlib
import hashlib
import io
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
import zipfile

import setup
import local_runtime


class LocalSetupTest(unittest.TestCase):
    """Verify isolated runtime selection and honest setup readiness reporting."""

    def test_runtime_environment_is_process_local(self):
        """Prefer the virtualenv and preserve caller settings without mutating them."""
        with patch.dict(local_runtime.os.environ, {"PATH": "original", "STACKBRIDGE_LLM_BACKEND": "http"}, clear=True):
            env = local_runtime.environment()
            self.assertTrue(env["PATH"].startswith(str(local_runtime.PYTHON_BIN)))
            self.assertEqual(env["STACKBRIDGE_LLM_BACKEND"], "http")
            self.assertEqual(local_runtime.os.environ["PATH"], "original")

    def test_missing_runtime_fails_before_installation(self):
        """A missing system prerequisite must stop before any package command runs."""
        with patch.object(setup, "command", return_value=None), patch.object(setup, "run") as run:
            with self.assertRaisesRegex(RuntimeError, "Missing system prerequisites"):
                setup.preflight({"PATH": ""})
            run.assert_not_called()

    def test_bad_download_never_replaces_existing_binary(self):
        """Checksum failure must preserve an earlier CLI and avoid archive extraction."""
        with tempfile.TemporaryDirectory() as directory:
            binary = Path(directory) / "codex.exe"
            binary.write_bytes(b"existing")
            with patch.object(setup, "CODEX", binary), patch.object(setup.platform, "system", return_value="Windows"), patch.object(setup.platform, "machine", return_value="AMD64"), patch.object(setup.urllib.request, "urlopen", return_value=io.BytesIO(b"bad")):
                with self.assertRaisesRegex(RuntimeError, "checksum mismatch"):
                    setup.install_codex()
            self.assertEqual(binary.read_bytes(), b"existing")

    def test_verified_zip_installs_only_expected_binary(self):
        """Ignore unrelated archive paths instead of unpacking them into the checkout."""
        data = io.BytesIO()
        with zipfile.ZipFile(data, "w") as archive:
            archive.writestr("codex-test.exe", b"native-cli")
            archive.writestr("../unexpected", b"do not extract")
        contents = data.getvalue()
        with tempfile.TemporaryDirectory() as directory:
            binary = Path(directory) / "codex.exe"
            with patch.object(setup, "CODEX", binary), patch.object(setup, "ASSETS", {("Windows", "x86_64"): ("test.exe.zip", hashlib.sha256(contents).hexdigest())}), patch.object(setup.platform, "system", return_value="Windows"), patch.object(setup.platform, "machine", return_value="AMD64"), patch.object(setup.urllib.request, "urlopen", return_value=io.BytesIO(contents)):
                setup.install_codex()
            self.assertEqual(binary.read_bytes(), b"native-cli")
            self.assertEqual([p.name for p in Path(directory).iterdir()], ["codex.exe"])

    def test_missing_signin_reports_partial_readiness(self):
        """Installed app dependencies must not be reported as signed-in AI readiness."""
        output = io.StringIO()
        with patch.object(setup.sys, "argv", ["setup.py"]), patch.object(setup, "preflight"), patch.object(setup.venv.EnvBuilder, "create"), patch.object(setup, "run"), patch.object(setup, "command", return_value="existing-tool"), patch.object(setup.subprocess, "run", return_value=subprocess.CompletedProcess([], 1)), contextlib.redirect_stderr(output):
            self.assertEqual(setup.main(), 2)
        self.assertIn("sign-in is still required", output.getvalue())

    def test_core_only_skips_cli_and_signin(self):
        """Explicitly opting out of AI must avoid both CLI downloads and auth checks."""
        with patch.object(setup.sys, "argv", ["setup.py", "--core-only"]), patch.object(setup, "preflight"), patch.object(setup.venv.EnvBuilder, "create"), patch.object(setup, "run"), patch.object(setup, "command", return_value="existing-tool"), patch.object(setup, "install_codex") as install, patch.object(setup.subprocess, "run") as status:
            self.assertEqual(setup.main(), 0)
            install.assert_not_called()
            status.assert_not_called()


if __name__ == "__main__":
    unittest.main()
