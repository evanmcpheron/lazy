"""Build the self-contained .code-profile from the readable settings, bindings and Lua."""
import json
from pathlib import Path

folder = Path(__file__).resolve().parent
profile_file = folder.parent / "LazyVim.code-profile"


def encode(obj):
    return json.dumps(obj, indent=2, ensure_ascii=False) + "\n"


def build():
    settings = json.loads((folder / "settings.json").read_text(encoding="utf-8"))
    script = "\n".join((folder / name).read_text(encoding="utf-8") for name in ("navigation.lua", "editing.lua"))
    settings["vscode-neovim.afterInitConfig"] = ["lua << EOF", *script.splitlines(), "EOF"]
    keys = json.loads((folder / "keybindings.json").read_text(encoding="utf-8"))
    extensions = [{"identifier":{"id":"asvetliakov.vscode-neovim"}, "displayName":"VSCode Neovim"}]
    return {
        "name": "LazyVim",
        "settings": json.dumps({"settings": encode(settings)}, ensure_ascii=False),
        "keybindings": json.dumps({"keybindings": encode(keys), "platform": 3}),
        "extensions": json.dumps(extensions),
    }


if __name__ == "__main__":
    profile_file.write_text(encode(build()), encoding="utf-8")
