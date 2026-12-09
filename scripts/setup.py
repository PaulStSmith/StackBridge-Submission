"""Install local application dependencies; never copy credentials or run inference."""

import argparse
import hashlib
import io
import platform
import re
import shlex
import subprocess
import sys
import tarfile
import urllib.request
import venv
import zipfile

from local_runtime import CODEX, PYTHON_BIN, ROOT, WINDOWS, command, environment, run

# Official rust-v0.147.0 release assets and GitHub-published SHA-256 digests.
# Pin the CLI used by the adapter; a future CLI upgrade needs compatibility checks.
CODEX_VERSION = "0.147.0"
ASSETS = {
    ("Windows", "x86_64"): ("x86_64-pc-windows-msvc.exe.zip", "a1c073ede409178502b1ff11bed635d2b644424352f9d4f3999de8272c6aebbd"),
    ("Windows", "aarch64"): ("aarch64-pc-windows-msvc.exe.zip", "ce2023794553e051b9345fa5391dc56364f6eacb4389456f9402446d78c4362d"),
    ("Darwin", "x86_64"): ("x86_64-apple-darwin.tar.gz", "36e782f71d8164cc37c2b89c64948f2180e9a2f8456b27e660da75bc6b5574e2"),
    ("Darwin", "aarch64"): ("aarch64-apple-darwin.tar.gz", "75984b81f92a71b0c0f4b3b5cad80e5c57177e4d8c8b4b1e13db703b20dc4358"),
    ("Linux", "x86_64"): ("x86_64-unknown-linux-musl.tar.gz", "0246e2e773834e07f0fb5249ed6ebad12e4591e608f8c7bb97dd6a9690544c36"),
    ("Linux", "aarch64"): ("aarch64-unknown-linux-musl.tar.gz", "eb677c80f666b1ab8b4b1d083b66e8d614b1281d960bb6f9fd8ca98f58b38b90"),
}


def install_codex():
    """Download a pinned native CLI, verify its digest and extract only its binary."""
    machine = platform.machine().lower()
    machine = {"amd64": "x86_64", "arm64": "aarch64"}.get(machine, machine)
    asset = ASSETS.get((platform.system(), machine))
    if asset is None:
        raise RuntimeError("Unsupported CPU/OS: install Codex CLI yourself and rerun setup.")
    suffix, digest = asset
    url = f"https://github.com/openai/codex/releases/download/rust-v{CODEX_VERSION}/codex-{suffix}"
    print(f"Installing Codex CLI {CODEX_VERSION} locally...", flush=True)
    with urllib.request.urlopen(url, timeout=120) as response:
        data = response.read()
    if hashlib.sha256(data).hexdigest() != digest:
        raise RuntimeError("Codex download checksum mismatch; nothing installed.")
    expected = "codex-" + suffix.removesuffix(".zip").removesuffix(".tar.gz")
    # Never unpack archive paths: copy one expected regular file to our fixed path.
    if suffix.endswith(".zip"):
        with zipfile.ZipFile(io.BytesIO(data)) as archive:
            binary = archive.read(expected)
    else:
        with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
            member = archive.getmember(expected)
            if not member.isfile():
                raise RuntimeError("Codex archive does not contain a regular binary.")
            binary = archive.extractfile(member).read()
    CODEX.parent.mkdir(parents=True, exist_ok=True)
    temporary = CODEX.with_suffix(".download")
    temporary.write_bytes(binary)
    temporary.chmod(0o755)
    temporary.replace(CODEX)


def preflight(env):
    """Fail before installing packages if required system runtimes are unavailable."""
    if sys.version_info < (3, 10):
        raise RuntimeError("Python 3.10+ is required.")
    missing = [name for name in ("git", "erl", "elixir", "mix") if not command(name, env)]
    if missing:
        raise RuntimeError(
            "Missing system prerequisites: " + ", ".join(missing)
            + ". Install Git and compatible Elixir/Erlang from https://elixir-lang.org/install/; "
            "open a new terminal and rerun. Linux may also need python3-venv and build tools."
        )
    version = run([command("elixir", env), "--version"], env, capture_output=True, text=True).stdout
    match = re.search(r"Elixir (\d+)\.(\d+)", version)
    if not match or tuple(map(int, match.groups())) < (1, 17):
        raise RuntimeError("Elixir 1.17+ with compatible Erlang/OTP is required.")


def main():
    """Install app dependencies, then distinguish core readiness from signed-in AI."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--core-only", action="store_true", help="Skip CLI installation and sign-in checks; AI features stay unavailable unless already configured.")
    args = parser.parse_args()
    env = environment()
    preflight(env)
    python = PYTHON_BIN / ("python.exe" if WINDOWS else "python")
    venv.EnvBuilder(with_pip=True).create(PYTHON_BIN.parent)
    run([python, "-m", "pip", "install", "-r", ROOT / "scripts/requirements-local.txt"], env)
    run([python, "-c", "from pypdf import PdfReader; print('PDF dependency ready')"], env)
    codex = env.get("STACKBRIDGE_CODEX_EXECUTABLE") or command("codex", env)
    if not args.core_only and not codex:
        install_codex()
        codex = str(CODEX)
    mix = command("mix", env)
    for arguments in (["local.hex", "--force"], ["local.rebar", "--force"], ["setup"]):
        run([mix, *arguments], env)
    print("Core app, PDF dependency, SQLite migrations and assets are ready.", flush=True)
    print("Social login is optional: configure your own provider credentials; see docs/local-social-sign-in.md.")
    if not args.core_only:
        run([codex, "--version"], env)
        # Do not echo account identity, read auth files, or make a billable model call.
        status = subprocess.run([codex, "login", "status"], env=env, capture_output=True, timeout=30)
        if status.returncode:
            # PowerShell requires the call operator for quoted executable paths.
            login_command = f'& "{codex}" login' if WINDOWS else f'{shlex.quote(codex)} login'
            print(f'AI sign-in is still required. Run {login_command}, then rerun setup.', file=sys.stderr)
            return 2
        print("Codex sign-in detected. Model access and account allowance are checked when you request generation.")
    else:
        print("Core-only install: resume AI extraction, curricula and code reviews need signed-in Codex CLI.")
    print("Start: python scripts/run.py (or python3 scripts/run.py)")
    print("Sign up locally; open http://localhost:4000/dev/mailbox for your email link.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, RuntimeError, ValueError, subprocess.SubprocessError) as error:
        sys.exit(f"Setup failed: {error}")
