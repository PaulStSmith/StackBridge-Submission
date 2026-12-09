"""Start the foreground development app with setup's isolated dependencies."""

import sys
from local_runtime import PYTHON_BIN, ROOT, WINDOWS, command, environment, run


def main():
    """Use local PDF/CLI dependencies and preserve explicit provider settings."""
    env = environment()
    python = PYTHON_BIN / ("python.exe" if WINDOWS else "python")
    if not python.is_file():
        sys.exit("Run python scripts/setup.py first (python3 on macOS/Linux).")
    env.setdefault("STACKBRIDGE_LLM_BACKEND", "codex")
    mix = command("mix", env)
    if not mix:
        sys.exit("Elixir/Mix is missing. Install the system prerequisites and rerun setup.")
    if WINDOWS:
        # Reuse the existing Windows vault loader rather than duplicating decryption.
        powershell = command("pwsh", env) or command("powershell", env)
        run([powershell, "-NoProfile", "-File", ROOT / "scripts/mix.ps1", "phx.server"], env)
    else:
        run([mix, "phx.server"], env)


if __name__ == "__main__":
    main()
