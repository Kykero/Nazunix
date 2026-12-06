"""Install the ReUI skill and register its MCP server (see reui.nix)."""

import json
import os
import shutil
import sys
import tempfile
import tomllib
import urllib.request
from pathlib import Path, PurePosixPath

BUNDLE_URL = "https://mcp.reui.io/api/skills/download"
MCP_URL = "https://mcp.reui.io/api/mcp"
KEY = "REUI_LICENSE_KEY"


def read_json(file):
    text = file.read_text() if file.exists() else ""
    return json.loads(text) if text.strip() else {}


def write_private(file, text):
    file.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=file.parent, prefix=f".{file.name}.")
    with os.fdopen(fd, "w") as out:
        out.write(text)
    os.replace(tmp, file)


def set_server(file, entry):
    config = read_json(file)
    servers = config.setdefault("mcpServers", {})
    if servers.get("reui") != entry:
        servers["reui"] = entry
        write_private(file, json.dumps(config, indent=2, ensure_ascii=False) + "\n")


def add_codex_server(file):
    text = file.read_text() if file.exists() else ""
    if "reui" not in tomllib.loads(text).get("mcp_servers", {}):
        table = f'[mcp_servers.reui]\nurl = "{MCP_URL}"\n'
        write_private(file, f"{text.rstrip()}\n\n{table}".lstrip())


def fetch_skill():
    with urllib.request.urlopen(BUNDLE_URL, timeout=10) as response:
        bundle = json.load(response)
    files = {f["path"]: f["content"] for f in bundle["files"]}
    for name in files:
        path = PurePosixPath(name)
        if path.is_absolute() or ".." in path.parts:
            raise ValueError(f"unsafe path in the bundle: {name}")
    if "SKILL.md" not in files:
        raise ValueError("no SKILL.md in the bundle")
    return files


def install_skill(target, files):
    installed = {
        str(p.relative_to(target)): p.read_text()
        for p in target.rglob("*")
        if p.is_file()
    }
    if installed == files:
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent, prefix=".reui-") as tmp:
        new = Path(tmp) / "new"
        for name, content in files.items():
            file = new / name
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text(content)
        if target.exists():
            target.rename(Path(tmp) / "old")
        shutil.move(new, target)


def main():
    home = Path(sys.argv[1])

    claude = {"type": "http", "url": MCP_URL}
    if KEY in read_json(home / ".claude/settings.json").get("env", {}):
        claude["headers"] = {"Authorization": f"Bearer ${{{KEY}}}"}
    set_server(home / ".claude.json", claude)
    set_server(home / ".omo/agent/mcp.json", {"type": "http", "url": MCP_URL})
    add_codex_server(home / ".codex/config.toml")

    try:
        files = fetch_skill()
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f"reui: skill not refreshed, keeping the installed copy: {error}", file=sys.stderr)
        return
    for root in (".claude", ".agents"):
        install_skill(home / root / "skills/reui", files)


main()
