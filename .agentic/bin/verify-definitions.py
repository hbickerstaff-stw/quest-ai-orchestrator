"""Deterministic integrity check for installed agentic definitions.

Installed into target repositories as `.agentic/bin/verify-definitions.py` and run by workflows before every
stage. Standard library only, so it runs wherever Python does, without the toolkit or its virtual environment.

Exit codes: 0 all protected definitions match their recorded hashes, 1 a definition is modified or missing,
2 the manifest or requested workflow is unusable.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

MANIFEST = ".agentic/integrity-manifest.json"
SHARED_PREFIXES = (".agentic/docs/", ".agentic/bin/")


def file_sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def load_manifest(target: Path) -> dict:
    path = target / MANIFEST
    if not path.is_file():
        raise ValueError(f"missing manifest: {MANIFEST} (re-run agentic-init to create it)")
    try:
        manifest = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        raise ValueError(f"unreadable manifest: {MANIFEST} ({exc})") from exc
    if not isinstance(manifest.get("files"), dict):
        raise ValueError(f"invalid manifest: {MANIFEST} has no files map")
    return manifest


def workflow_files(manifest: dict, workflow: str) -> list[str]:
    """Protected files a workflow depends on: its definition, its declared skills, shared docs and this checker."""
    entry = manifest.get("workflows", {}).get(workflow)
    if entry is None:
        raise ValueError(f"unknown workflow: {workflow} (not in {MANIFEST})")
    skill_prefixes = tuple(
        f"{root}/{skill}/" for skill in entry["skills"] for root in (".agentic/skills", ".github/skills")
    )
    agent_files = {
        path
        for agent in entry.get("agents", [])
        for path in (f".agentic/agents/{agent}.md", f".github/agents/{agent}.agent.md")
    }
    parent = entry.get("parent")
    parent_definition = manifest["workflows"].get(parent, {}).get("definition") if parent else None
    if parent and parent_definition is None:
        raise ValueError(f"workflow {workflow} declares parent {parent}, which is not in {MANIFEST}")
    return [
        rel
        for rel in manifest["files"]
        if rel == entry["definition"]
        or rel == parent_definition
        or rel in agent_files
        or rel.startswith(skill_prefixes)
        or rel.startswith(SHARED_PREFIXES)
    ]


def manifest_matches_git_head(target: Path) -> str | None:
    """Return a problem if the manifest differs from the committed copy; None when equal or git is unavailable."""
    try:
        completed = subprocess.run(
            ["git", "show", f"HEAD:{MANIFEST}"],
            cwd=str(target),
            capture_output=True,
            timeout=30,
        )
    except (OSError, subprocess.TimeoutExpired):
        return None
    if completed.returncode != 0:
        return None
    committed = completed.stdout.replace(b"\r\n", b"\n")
    current = (target / MANIFEST).read_bytes().replace(b"\r\n", b"\n")
    return None if committed == current else f"modified: {MANIFEST} (differs from the committed copy)"


def verify(target: Path, workflow: str | None = None) -> list[str]:
    manifest = load_manifest(target)
    files: dict[str, str] = manifest["files"]
    selected = workflow_files(manifest, workflow) if workflow else list(files)
    problems: list[str] = []
    manifest_problem = manifest_matches_git_head(target)
    if manifest_problem:
        problems.append(manifest_problem)
    for rel in sorted(selected):
        path = target / rel
        if not path.is_file():
            problems.append(f"missing: {rel}")
        elif file_sha256(path) != files[rel]:
            problems.append(f"modified: {rel}")
    return problems


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="verify-definitions",
        description="Check installed agent, skill, workflow and shared doc definitions against their install hashes.",
    )
    parser.add_argument("--target", default=".", help="Repository root. Defaults to the current directory.")
    parser.add_argument("--workflow", help="Check only the definitions this workflow uses.")
    parser.add_argument("--stage", help="Stage label to include in the output, for the run log.")
    args = parser.parse_args(argv)

    target = Path(args.target).expanduser().resolve()
    label = f" [{args.workflow or 'all'}{': ' + args.stage if args.stage else ''}]"
    try:
        problems = verify(target, args.workflow)
    except ValueError as exc:
        print(f"INTEGRITY ERROR{label}: {exc}")
        return 2
    if not problems:
        print(f"INTEGRITY OK{label}: protected definitions match their recorded hashes")
        return 0
    print(f"INTEGRITY FAILED{label}: protected definitions changed outside agentic-init")
    for problem in problems:
        print(f"  - {problem}")
    print("STOP the workflow. Do not repair in place: revert with `git checkout -- <path>`, or fix the source")
    print("toolkit repository and re-run agentic-init.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
