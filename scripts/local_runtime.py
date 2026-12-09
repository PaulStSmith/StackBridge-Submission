"""Shared, process-local runtime discovery for setup and foreground startup."""

import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent.parent
WINDOWS = os.name == "nt"
PYTHON_BIN = ROOT / ".tools" / "python" / ("Scripts" if WINDOWS else "bin")
CODEX = ROOT / ".tools" / "codex" / ("codex.exe" if WINDOWS else "codex")


def environment():
    """Prefer project dependencies without modifying the user's permanent PATH."""
    env = os.environ.copy()
    paths = [str(PYTHON_BIN), str(CODEX.parent)]
    if WINDOWS:
        paths += [r"C:\Program Files\Elixir\bin", r"C:\Program Files\Erlang OTP\bin"]
        paths += [str(Path(env.get("LOCALAPPDATA", "")) / "Programs/OpenAI/Codex/bin")]
    env["PATH"] = os.pathsep.join(paths + [env.get("PATH", "")])
    env["MIX_HOME"] = str(ROOT / ".mix")
    env["HEX_HOME"] = str(ROOT / ".hex")
    env["MIX_ENV"] = "dev"
    return env


def command(name, env):
    """Resolve executables using exactly the PATH inherited by the app."""
    return shutil.which(name, path=env["PATH"])


def run(arguments, env, **options):
    """Run an argument list from the application directory and propagate errors."""
    return subprocess.run(
        [str(value) for value in arguments], cwd=ROOT / "stack_bridge",
        env=env, check=True, **options
    )
