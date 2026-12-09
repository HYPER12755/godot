#!/usr/bin/env python3
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "studio" / "docs" / "addon-manifest.json"
PROJECT = ROOT / "project.godot"
ENV = {k: v for k, v in os.environ.items() if k.lower() not in {"http_proxy", "https_proxy", "all_proxy"}}
ENV["GIT_TERMINAL_PROMPT"] = "0"


def curl(url, out=None):
    cmd = ["curl", "-sL", "--max-time", "300", url]
    if out:
        cmd += ["-o", str(out)]
    result = subprocess.run(cmd, env=ENV, capture_output=True, text=out is None)
    if result.returncode != 0:
        raise RuntimeError("download failed: " + url)
    return result.stdout if out is None else ""


def clone_github(entry, tmp):
    repo = Path(tmp) / "repo"
    cmd = ["git", "-c", "http.proxy=", "-c", "https.proxy=", "clone", "--depth", "1", "--recurse-submodules"]
    if entry.get("ref"):
        cmd += ["--branch", entry["ref"]]
    cmd += [entry["url"], str(repo)]
    result = subprocess.run(cmd, env=ENV, capture_output=True, text=True)
    if result.returncode != 0:
        raise RuntimeError("clone failed: " + result.stderr[-400:])
    source = repo / entry["addon_subdir"]
    if not source.is_dir():
        raise RuntimeError("addon_subdir missing: " + entry["addon_subdir"])
    return source


def fetch_zip(entry, tmp):
    archive = Path(tmp) / "addon.zip"
    if entry["source"] == "registry":
        data = json.loads(curl("https://godotengine.org/asset-library/api/asset/" + entry["asset_id"]))
        url = data.get("download_url")
    elif entry["source"] == "release":
        data = json.loads(curl("https://api.github.com/repos/" + entry["repo"] + "/releases/latest"))
        assets = data.get("assets", [])
        match = next((a for a in assets if entry["asset_pattern"] in a["name"]), None)
        if not match:
            raise RuntimeError("release asset not found: " + entry["asset_pattern"])
        url = match["browser_download_url"]
    else:
        raise RuntimeError("unsupported source: " + entry["source"])
    if not url:
        raise RuntimeError("no download url")
    curl(url, archive)
    with zipfile.ZipFile(archive) as zf:
        zf.extractall(Path(tmp) / "unpacked")
    return Path(tmp) / "unpacked"


def find_addon_dir(root, target):
    matches = [p for p in root.rglob(target) if p.is_dir() and "addons" in p.parts]
    if not matches:
        raise RuntimeError("addon folder not found in archive: " + target)
    return matches[0]


def enable_plugin(path):
    text = PROJECT.read_text()
    match = re.search(r"enabled=PackedStringArray\((.*?)\)", text)
    if not match:
        return
    values = re.findall(r'"([^"]+)"', match.group(1))
    if path not in values:
        values.append(path)
    replacement = "enabled=PackedStringArray(" + ", ".join('"' + v + '"' for v in values) + ")"
    PROJECT.write_text(text[:match.start()] + replacement + text[match.end():])


def enable_extension(key, path):
    text = PROJECT.read_text()
    if path in text:
        return
    marker = "[gdextension]\n"
    if marker not in text:
        text += "\n" + marker
    text = text.replace(marker, marker + key + '="' + path + '"\n', 1)
    PROJECT.write_text(text)


def use_project_skills(installed):
    source = installed / "skills"
    if not source.is_dir():
        return
    destination = ROOT / ".opencode" / "skills"
    destination.mkdir(parents=True, exist_ok=True)
    for skill in source.iterdir():
        if skill.is_dir():
            shutil.copytree(skill, destination / skill.name, dirs_exist_ok=True)
    shutil.rmtree(source)


def install(entry, force=False, dry_run=False):
    target = ROOT / "addons" / entry["target"]
    if target.exists() and any(target.iterdir()) and not force:
        return "skip"
    if dry_run:
        return "would-install"
    with tempfile.TemporaryDirectory() as tmp:
        if entry["source"] == "github":
            source = clone_github(entry, tmp)
        elif entry["source"] in {"registry", "release"}:
            source = find_addon_dir(fetch_zip(entry, tmp), entry["target"])
        else:
            return "skip-local"
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.exists():
            shutil.rmtree(target)
        shutil.copytree(source, target)
    if entry.get("plugin_cfg"):
        enable_plugin(entry["plugin_cfg"])
    if entry.get("gdextension"):
        enable_extension(entry["name"].replace("-", "_"), entry["gdextension"])
    if entry.get("use_project_skills"):
        use_project_skills(target)
    return "installed"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--only", action="append", default=[])
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    manifest = json.loads(MANIFEST.read_text())
    entries = manifest["addons"]
    if args.only:
        entries = [e for e in entries if e["name"] in args.only]
    if args.list:
        for e in entries:
            print(e["name"], e["category"], e["source"], "big" if e.get("big") else "small")
        return
    for entry in entries:
        try:
            status = install(entry, args.force, args.dry_run)
            print(entry["name"], status)
        except Exception as exc:
            print(entry["name"], "FAILED", str(exc)[:200])
            sys.exit(1)


if __name__ == "__main__":
    main()
