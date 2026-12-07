"""Produce the text deployment inventory. Only run when preparing a release."""
import hashlib
import json
from pathlib import Path
from urllib.parse import quote

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = "MANIFEST.tsv"
DIGEST = "MANIFEST.sha256"


def canonical_hash(path):
    data = path.read_bytes().replace(b"\r\n", b"\n")
    data.decode("utf-8")
    if b"\0" in data:
        raise ValueError(f"Non-text payload: {path}")
    return hashlib.sha256(data).hexdigest()


def main():
    packages = json.loads((ROOT / "tools/plugins.json").read_text())
    sources = {}
    for filename in ("language-sources.json", "localtools-sources.json"):
        sources.update(json.loads((ROOT / "tools" / filename).read_text()))
    rows = ["destination\tsha256_lf\tsource"]
    seen = set()
    for path in sorted(ROOT.rglob("*")):
        rel = path.relative_to(ROOT)
        if ".git" in rel.parts or rel.as_posix() in (MANIFEST, DIGEST) or not path.is_file():
            continue
        dest = rel.as_posix()
        if path.is_symlink() or dest.casefold() in seen:
            raise ValueError(f"Nonportable destination: {dest}")
        seen.add(dest.casefold())
        if rel.parts[0] == "pack":
            pin = packages[rel.parts[3]]
            inside = rel.relative_to(pin["directory"]).as_posix()
            source = f'{pin["repository"]}/blob/{pin["revision"]}/{quote(inside)}'
            if inside == "doc/tags":
                source = "generated: Neovim 0.11.6 :helptags on sibling help files"
        elif rel.parts[0] == "vendor":
            source = sources[dest]
        else:
            source = "local: " + dest
        rows.append("\t".join((dest, canonical_hash(path), source)))
    missing = set(sources) - {line.split("\t", 1)[0] for line in rows}
    if missing:
        raise ValueError(f"Missing upstream payload: {sorted(missing)}")
    (ROOT / MANIFEST).write_bytes(("\n".join(rows) + "\n").encode())
    (ROOT / DIGEST).write_bytes(f"{canonical_hash(ROOT / MANIFEST)}  {MANIFEST}\n".encode())
    print(f"{len(rows)-1} files, {MANIFEST} SHA-256 {canonical_hash(ROOT / MANIFEST)}")


if __name__ == "__main__":
    main()
