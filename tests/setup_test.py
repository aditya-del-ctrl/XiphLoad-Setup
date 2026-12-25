"""Smoke test for a fresh, disposable Windows GitHub-hosted runner."""
import hashlib
import os
import subprocess
import tempfile
from pathlib import Path

if os.environ.get("GITHUB_ACTIONS") != "true" or os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
    raise SystemExit("This test requires a disposable GitHub-hosted runner.")


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


[setup] = Path("output").resolve().glob("XiphLoad-Setup-*-x64.exe")
flags = ["/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART"]
files = [Path(f) for f in ("connect.html", "PRIVACY.md", "LICENSE", "LICENSES.html")]
files.extend(Path("browser_extension").glob("*"))
with tempfile.TemporaryDirectory() as work:
    dest = Path(work) / "XiphLoad test"
    for stage in ("install", "upgrade"):
        print(stage, flush=True)
        subprocess.run([str(setup), *flags, f"/DIR={dest}", "/TASKS=!desktopicon,!autostart"],
                       check=True, timeout=120)
        assert digest(dest/"XiphLoad.exe") == digest(Path("input/XiphLoad.exe"))
        helper = Path("helper/XiphLoad-Uninstall.exe")
        if helper.exists():
            assert digest(dest/"unins000.exe") == digest(helper)
        for source in files:
            assert digest(source) == digest(dest/source), source
    print("uninstall", flush=True)
    subprocess.run([str(dest/"unins000.exe"), *flags], check=True, timeout=120)
    assert not (dest/"XiphLoad.exe").exists()
    assert all(not (dest/file).exists() for file in files)
setup.with_name("SHA256SUMS.txt").write_text(f"{digest(setup)}  {setup.name}\n", encoding="ascii")
