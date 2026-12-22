"""Build the manual-install ZIP from this checkout with Python 3.10+."""
from pathlib import Path
from hashlib import sha256
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ("bindings", "config", "controls", "display", "flight", "main", "runtime", "settings")


def build():
    output = ROOT / "dist" / "AbioticFactor-Freecam-v0.1.zip"
    output.parent.mkdir(exist_ok=True)
    entries = {"enabled.txt": b"", "Freecam-v0.1.txt": b"Freecam v0.1"}
    for relative in ["README.txt", *(f"Scripts/{name}.lua" for name in SCRIPTS)]:
        entries[relative] = (ROOT / relative).read_text(encoding="utf-8").encode("utf-8")
    with ZipFile(output, "w") as archive:
        for name, data in sorted(entries.items()):
            info = ZipInfo("Freecam/" + name)
            info.external_attr = 0o100644 << 16
            archive.writestr(info, data, compress_type=ZIP_DEFLATED)
    with ZipFile(output) as archive:
        if archive.testzip() or any(archive.read("Freecam/" + k) != v for k, v in entries.items()):
            raise ValueError("ZIP verification failed")
    print(sha256(output.read_bytes()).hexdigest(), output.name)


if __name__ == "__main__":
    build()
