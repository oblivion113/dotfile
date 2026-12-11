#!/usr/bin/env python3
"""Sync this dotfiles repository with the device it runs on.

Each platform owns its own directory and manifest (<platform>/manifest.toml),
with two sections:

  [link]  device target(s) are symlinks into <platform>/ (live, no copying)
  [copy]  independent files synced explicitly via push / pull

Commands:
  status [name...]  show sync state (and newer side when copy entries drift)
  diff   [name...]  unified diff of copy entries (device vs repo)
  push   [name...]  device -> repo  (copy entries; link entries are verified)
  pull   [name...]  repo -> device  (copy entries; link entries are re-linked)
  relink [name...]  (re)create symlinks for link entries
  refresh           repair stale `source` paths after moving files in <platform>/
"""

from __future__ import annotations

import argparse
import difflib
import os
import platform
import re
import shutil
import sys
import tomllib
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
from typing import Literal

REPO_ROOT = Path(__file__).resolve().parent
PLATFORMS = ("macos", "wsl")
SEARCH_SKIP = {".git", "__pycache__"}


@dataclass(frozen=True)
class Entry:
    name: str
    mode: Literal["link", "copy"]
    rel_source: str
    source: Path
    targets: tuple[Path, ...]


def detect_platform() -> str:
    if sys.platform == "darwin":
        return "macos"
    # WSL sets WSL_DISTRO_NAME and puts "microsoft" in the kernel release.
    if os.environ.get("WSL_DISTRO_NAME") or "microsoft" in platform.release().lower():
        return "wsl"
    return sys.platform


def manifest_path(plat: str) -> Path:
    return REPO_ROOT / plat / "manifest.toml"


def load_manifest(plat: str) -> list[Entry]:
    """Load <plat>/manifest.toml into typed Entry objects."""
    path = manifest_path(plat)
    if not path.is_file():
        sys.exit(f"manifest not found: {path}")

    with path.open("rb") as f:
        data = tomllib.load(f)

    plat_root = REPO_ROOT / plat
    entries: list[Entry] = []
    for mode in ("link", "copy"):
        section = data.get(mode, {})
        for name, spec in section.items():
            raw_target = spec["target"]
            if mode == "copy":
                if not isinstance(raw_target, str):
                    sys.exit(f"{path}: copy entry '{name}' must have a single target")
                targets = (Path(raw_target).expanduser(),)
            else:
                items = [raw_target] if isinstance(raw_target, str) else list(raw_target)
                targets = tuple(Path(t).expanduser() for t in items)
            rel_source = spec["source"]
            entries.append(
                Entry(
                    name=name,
                    mode=mode,
                    rel_source=rel_source,
                    source=plat_root / rel_source,
                    targets=targets,
                )
            )
    return entries


def select(entries: list[Entry], names: list[str], plat: str) -> list[Entry]:
    if not names:
        return entries
    by_name = {e.name: e for e in entries}
    unknown = sorted(set(names) - by_name.keys())
    if unknown:
        sys.exit(f"unknown entry for {plat}: {', '.join(unknown)}")
    return [e for e in entries if e.name in set(names)]


def short_path(path: Path) -> str:
    home = Path.home()
    try:
        return "~/" + str(path.relative_to(home))
    except ValueError:
        return str(path)


def format_mtime(path: Path) -> str:
    return datetime.fromtimestamp(path.stat().st_mtime).strftime("%Y-%m-%d %H:%M")


def link_target_state(source: Path, target: Path) -> str:
    if not source.exists():
        return "missing-source"
    if target.is_symlink():
        actual = Path(os.readlink(target))
        return "ok" if actual == source else f"wrong-link -> {actual}"
    if target.exists():
        return "conflict: real file in the way"
    return "no-link"


def copy_status(source: Path, target: Path) -> tuple[str, str]:
    """Return (code, detail) for a copy entry."""
    if not source.exists():
        if target.exists():
            return "missing-source", "missing-source (device file exists)"
        return "missing-source", "missing-source"
    if not target.exists():
        return "missing-target", "missing-target"
    if source.is_dir() or target.is_dir():
        return "unsupported", "unsupported: copy mode handles files only"
    if source.read_bytes() == target.read_bytes():
        return "ok", "ok"

    dev_t = target.stat().st_mtime
    repo_t = source.stat().st_mtime
    if dev_t > repo_t:
        newer = "device newer"
    elif repo_t > dev_t:
        newer = "repo newer"
    else:
        newer = "same mtime"
    detail = f"drifted ({newer}: device {format_mtime(target)} vs repo {format_mtime(source)})"
    return "drifted", detail


def confirm(question: str, assume_yes: bool) -> bool:
    if assume_yes:
        return True
    try:
        return input(f"{question} [y/N] ").strip().lower() in ("y", "yes")
    except EOFError:
        print(f"{question} [y/N] no (non-interactive; pass -y to confirm)")
        return False


def ensure_link(source: Path, target: Path) -> str:
    """Make target a symlink to source and return a short result message."""
    if not source.exists():
        return "skipped: source missing in repo"
    if target.is_symlink():
        if Path(os.readlink(target)) == source:
            return "already linked"
        target.unlink()
    elif target.exists():
        return "skipped: real file/dir occupies target — move it away first"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.symlink_to(source)
    return "linked"


def require_host_platform(plat: str) -> None:
    host = detect_platform()
    if plat != host:
        sys.exit(f"refusing to touch device files: --platform {plat} does not match host ({host})")


def cmd_status(entries: list[Entry], args: argparse.Namespace) -> None:
    if not entries:
        return
    width = max(len(e.name) for e in entries)
    cross_platform = args.platform != detect_platform()

    for e in entries:
        if cross_platform:
            msg = "source ok" if e.source.exists() else "missing-source"
            print(f"{e.name:<{width}}  {e.mode:<4}  {msg}")
            continue

        if e.mode == "copy":
            _, detail = copy_status(e.source, e.targets[0])
            print(f"{e.name:<{width}}  {e.mode:<4}  {detail}")
            continue

        states = [(t, link_target_state(e.source, t)) for t in e.targets]
        if all(st == "ok" for _, st in states):
            suffix = f" ({len(states)} links)" if len(states) > 1 else ""
            print(f"{e.name:<{width}}  {e.mode:<4}  ok{suffix}")
        elif len(states) == 1:
            print(f"{e.name:<{width}}  {e.mode:<4}  {states[0][1]}")
        else:
            issues = ", ".join(f"{short_path(t)}: {st}" for t, st in states if st != "ok")
            print(f"{e.name:<{width}}  {e.mode:<4}  {issues}")


def cmd_diff(entries: list[Entry], args: argparse.Namespace) -> None:
    require_host_platform(args.platform)
    shown = 0
    for e in entries:
        if e.mode != "copy":
            continue
        target = e.targets[0]
        code, detail = copy_status(e.source, target)
        if code == "ok":
            if args.names:
                print(f"== {e.name}: identical")
                shown += 1
            continue
        if code != "drifted":
            print(f"== {e.name}: {detail}")
            shown += 1
            continue
        try:
            dev_lines = target.read_text().splitlines(keepends=True)
            repo_lines = e.source.read_text().splitlines(keepends=True)
        except UnicodeDecodeError:
            print(f"== {e.name}: binary files differ ({detail})")
            shown += 1
            continue
        diff = "".join(
            difflib.unified_diff(
                dev_lines,
                repo_lines,
                fromfile=f"device:{short_path(target)}",
                tofile=f"repo:{args.platform}/{e.rel_source}",
            )
        )
        print(f"== {e.name} ({detail})\n{diff}", end="")
        shown += 1
    if not shown:
        print("all copy entries in sync")


def cmd_push(entries: list[Entry], args: argparse.Namespace) -> None:
    require_host_platform(args.platform)
    for e in entries:
        if e.mode == "link":
            states = [link_target_state(e.source, t) for t in e.targets]
            summary = "ok" if all(s == "ok" for s in states) else "; ".join(states)
            print(f"{e.name}: link entry, nothing to push ({summary})")
            continue
        target = e.targets[0]
        code, detail = copy_status(e.source, target)
        if code == "ok":
            print(f"{e.name}: already in sync")
            continue
        if code not in ("drifted", "missing-source") or not target.exists():
            print(f"{e.name}: {detail}")
            continue
        if code == "drifted" and e.source.stat().st_mtime > target.stat().st_mtime:
            print(f"WARNING: {e.name}: repo file is newer than device ({detail})")
        if confirm(f"{e.name}: overwrite repo file with {short_path(target)}?", args.yes):
            e.source.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(target, e.source)
            print(f"{e.name}: pushed")


def cmd_pull(entries: list[Entry], args: argparse.Namespace) -> None:
    require_host_platform(args.platform)
    for e in entries:
        if e.mode == "link":
            results = [f"{short_path(t)}: {ensure_link(e.source, t)}" for t in e.targets]
            if len(results) == 1:
                print(f"{e.name}: {results[0].split(': ', 1)[1]}")
            else:
                print(f"{e.name}: {', '.join(results)}")
            continue
        target = e.targets[0]
        code, detail = copy_status(e.source, target)
        if code == "ok":
            print(f"{e.name}: already in sync")
            continue
        if code == "missing-source" or code == "unsupported":
            print(f"{e.name}: {detail}")
            continue
        if code == "drifted" and target.stat().st_mtime > e.source.stat().st_mtime:
            print(f"WARNING: {e.name}: device file is newer than repo ({detail})")
        if confirm(f"{e.name}: overwrite {short_path(target)} with repo file?", args.yes):
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(e.source, target)
            print(f"{e.name}: pulled")


def cmd_relink(entries: list[Entry], args: argparse.Namespace) -> None:
    require_host_platform(args.platform)
    for e in entries:
        if e.mode != "link":
            continue
        if len(e.targets) == 1:
            print(f"{e.name}: {ensure_link(e.source, e.targets[0])}")
        else:
            parts = [f"{short_path(t)}: {ensure_link(e.source, t)}" for t in e.targets]
            print(f"{e.name}: {', '.join(parts)}")


def cmd_refresh(entries: list[Entry], args: argparse.Namespace) -> None:
    """Repair stale `source` paths by searching inside <platform>/, preserving
    manifest comments and formatting."""
    plat_root = REPO_ROOT / args.platform
    index: dict[str, list[Path]] = {}
    for root, dirs, files in os.walk(plat_root):
        dirs[:] = [
            d for d in dirs
            if d not in SEARCH_SKIP and not (Path(root) / d).is_symlink()
        ]
        for name in dirs + [f for f in files if not (Path(root) / f).is_symlink()]:
            index.setdefault(name, []).append(Path(root) / name)

    mpath = manifest_path(args.platform)
    text = mpath.read_text()
    changed = False

    for e in entries:
        if e.source.exists():
            continue
        candidates = index.get(e.source.name, [])
        if len(candidates) == 1:
            new_rel = candidates[0].relative_to(plat_root).as_posix()
            pattern = re.compile(
                rf'^({re.escape(e.name)}\s*=\s*\{{[^}}]*source\s*=\s*")'
                rf'{re.escape(e.rel_source)}(")',
                re.MULTILINE,
            )
            updated, count = pattern.subn(rf"\g<1>{new_rel}\g<2>", text, count=1)
            if count == 1:
                text = updated
                changed = True
                print(f"{e.name}: {e.rel_source} -> {new_rel}")
            else:
                print(f"{e.name}: found {new_rel}, update {mpath.name} by hand")
        elif candidates:
            print(f"{e.name}: ambiguous, update {mpath.name} by hand:")
            for c in candidates:
                print(f"    {c.relative_to(plat_root).as_posix()}")
        else:
            print(f"{e.name}: no file named {e.source.name} found under {args.platform}/")

    if changed:
        mpath.write_text(text)
        print(f"{args.platform}/manifest.toml updated")
    else:
        print(f"{args.platform}/manifest.toml unchanged")


COMMANDS = {
    "status": cmd_status,
    "diff": cmd_diff,
    "push": cmd_push,
    "pull": cmd_pull,
    "relink": cmd_relink,
    "refresh": cmd_refresh,
}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("command", choices=COMMANDS)
    parser.add_argument("names", nargs="*", help="limit to these entries")
    parser.add_argument("-y", "--yes", action="store_true", help="skip confirmations")
    parser.add_argument(
        "-p",
        "--platform",
        choices=PLATFORMS,
        default=None,
        help="override detected platform (read-only/refresh when different from host)",
    )
    args = parser.parse_args()

    plat = args.platform or detect_platform()
    if plat not in PLATFORMS:
        sys.exit(f"unsupported platform '{plat}' (use --platform macos|wsl)")
    args.platform = plat

    entries = select(load_manifest(plat), args.names, plat)
    COMMANDS[args.command](entries, args)


if __name__ == "__main__":
    main()
