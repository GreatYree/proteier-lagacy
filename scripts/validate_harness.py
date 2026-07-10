#!/usr/bin/env python3
"""
Harness validator — Karpathy-style structural checks for PROTEIER.

1. MD ontology (vault/, backend/apps/*/_docs/): frontmatter type/spoke_id, WikiLinks
2. Star topology: Spoke→Spoke Python import violations under backend/apps/
3. API layout: spokes that require `adapter/inbound/api/routers/` must not use `v1/`

Exit 0 = pass, 1 = violations found.
Usage: python scripts/validate_harness.py [--md-only] [--imports-only]
"""

from __future__ import annotations

import argparse
import ast
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
BACKEND_APPS = REPO_ROOT / "backend" / "apps"
VAULT_ROOT = REPO_ROOT / "vault"

HUB_PACKAGE = "star_topology"

# Spokes that must place FastAPI routers under adapter/inbound/api/routers/ (not v1/)
ROUTERS_LAYOUT_SPOKES: frozenset[str] = frozenset({"star_topology", "unified_comms"})

# backend/apps/* directories treated as Spokes (hub excluded)
SPOKE_IDS: frozenset[str] = frozenset(
    p.name
    for p in BACKEND_APPS.iterdir()
    if p.is_dir() and p.name != HUB_PACKAGE and not p.name.startswith("_")
)

MD_SCAN_DIRS = [
    VAULT_ROOT,
    REPO_ROOT / "backend" / "apps",
    REPO_ROOT / "docs",
]

FRONTMATTER_RE = re.compile(r"\A---\s*\n(.*?)\n---\s*\n", re.DOTALL)
WIKILINK_RE = re.compile(r"\[\[([^\]|#]+)(?:[|#][^\]]*)?\]\]")
SIMPLE_YAML_KV_RE = re.compile(r"^([a-zA-Z_][\w-]*)\s*:\s*(.+?)\s*$", re.MULTILINE)

IMPORT_FROM_RE = re.compile(
    r"^\s*(?:from|import)\s+([\w.]+)",
    re.MULTILINE,
)


@dataclass
class Violation:
    kind: str
    path: str
    message: str


@dataclass
class HarnessReport:
    violations: list[Violation] = field(default_factory=list)

    def add(self, kind: str, path: Path | str, message: str) -> None:
        self.violations.append(Violation(kind, str(path), message))

    @property
    def ok(self) -> bool:
        return not self.violations


def _parse_frontmatter(text: str) -> dict[str, str]:
    match = FRONTMATTER_RE.match(text)
    if not match:
        return {}
    block = match.group(1)
    result: dict[str, str] = {}
    for key, raw in SIMPLE_YAML_KV_RE.findall(block):
        value = raw.strip().strip("'\"")
        if value.startswith("[") and value.endswith("]"):
            value = value[1:-1].strip()
        result[key] = value
    return result


def _iter_markdown_files() -> list[Path]:
    files: list[Path] = []
    for root in MD_SCAN_DIRS:
        if not root.exists():
            continue
        for path in root.rglob("*.md"):
            if any(part.startswith(".") for part in path.parts):
                continue
            if "node_modules" in path.parts or "__pycache__" in path.parts:
                continue
            files.append(path)
    return sorted(files)


def validate_markdown(report: HarnessReport) -> None:
    """MD nodes: topology-tagged docs need type; spokes need spoke_id."""
    graph: dict[str, set[str]] = {}
    typed_nodes: dict[str, dict[str, str]] = {}

    for path in _iter_markdown_files():
        rel = path.relative_to(REPO_ROOT)
        text = path.read_text(encoding="utf-8", errors="replace")
        meta = _parse_frontmatter(text)
        node_type = meta.get("type", "").lower()
        topology = meta.get("topology", "").lower()
        spoke_id = meta.get("spoke_id", "")

        if topology == "star" or node_type in {"hub", "spoke"}:
            if not node_type:
                report.add("md-frontmatter", rel, "topology/type 문서에 frontmatter `type` 필수")
            if node_type == "spoke" and not spoke_id:
                report.add("md-frontmatter", rel, "type: spoke 문서에 `spoke_id` 필수")
            if node_type == "spoke" and spoke_id and spoke_id not in SPOKE_IDS:
                report.add(
                    "md-frontmatter",
                    rel,
                    f"spoke_id={spoke_id!r} 가 backend/apps/ 스포크와 불일치",
                )
            if node_type == "hub" and spoke_id:
                report.add("md-frontmatter", rel, "type: hub 문서에 spoke_id 를 두지 않음")

        links = {m.strip() for m in WIKILINK_RE.findall(text)}
        graph[str(rel)] = links
        if node_type:
            typed_nodes[str(rel)] = meta

    _check_md_spoke_links(report, typed_nodes, graph)
    _check_md_hub_spoke_links(report, typed_nodes, graph)
    _check_orphan_topology_nodes(report, typed_nodes, graph)


def _check_md_spoke_links(
    report: HarnessReport,
    typed_nodes: dict[str, dict[str, str]],
    graph: dict[str, set[str]],
) -> None:
    """Discourage Spoke MD → Spoke MD without hub context (heuristic)."""
    spoke_docs = {
        p: m for p, m in typed_nodes.items() if m.get("type", "").lower() == "spoke"
    }
    for path, meta in spoke_docs.items():
        spoke_id = meta.get("spoke_id", "")
        for link in graph.get(path, set()):
            for other_path, other_meta in spoke_docs.items():
                if other_path == path:
                    continue
                other_id = other_meta.get("spoke_id", "")
                if other_id and spoke_id and other_id != spoke_id:
                    if link in other_path or link.replace("-", "_") == other_id:
                        report.add(
                            "md-topology",
                            path,
                            f"Spoke→Spoke WikiLink 의심: [[{link}]] → {other_path} (허브 경유 권장)",
                        )


def _spoke_cursorrules_link_tokens() -> frozenset[str]:
    """WikiLink targets that identify a Spoke *-cursorrules node."""
    tokens: set[str] = set()
    for spoke_id in SPOKE_IDS:
        dashed = spoke_id.replace("_", "-")
        tokens.add(f"{dashed}-cursorrules")
    return frozenset(tokens)


def _check_md_hub_spoke_links(
    report: HarnessReport,
    typed_nodes: dict[str, dict[str, str]],
    graph: dict[str, set[str]],
) -> None:
    """Hub MD must not WikiLink Spoke cursorrules — breaks Obsidian star graph."""
    spoke_rule_links = _spoke_cursorrules_link_tokens()
    hub_docs = {
        p: m for p, m in typed_nodes.items() if m.get("type", "").lower() == "hub"
    }
    for path in hub_docs:
        for link in graph.get(path, set()):
            if link in spoke_rule_links:
                report.add(
                    "md-topology",
                    path,
                    f"Hub→Spoke WikiLink 금지: [[{link}]] (경로·파일명만, backend-cursorrules가 레지스트리)",
                )


def _check_orphan_topology_nodes(
    report: HarnessReport,
    typed_nodes: dict[str, dict[str, str]],
    graph: dict[str, set[str]],
) -> None:
    """Hub/spoke typed nodes should link to at least one other typed node."""
    if len(typed_nodes) < 2:
        return
    all_link_tokens = set().union(*graph.values()) if graph else set()
    for path, meta in typed_nodes.items():
        has_out = bool(graph.get(path))
        has_in = any(
            path.endswith(tok.replace("-", " "))
            or tok in path
            or path.split("/")[-1].replace(".md", "") == tok
            for tok in all_link_tokens
        )
        if not has_out and not has_in:
            report.add("md-orphan", path, "온톨로지 노드가 고립됨 — WikiLink 추가 권장")


def _module_to_spoke(module: str) -> str | None:
    """Map import root to spoke id."""
    root = module.split(".")[0]
    if root in SPOKE_IDS:
        return root
    if module.startswith("apps."):
        parts = module.split(".")
        if len(parts) >= 2 and parts[1] in SPOKE_IDS:
            return parts[1]
    return None


def _imports_in_file(path: Path) -> list[tuple[int, str]]:
    try:
        tree = ast.parse(path.read_text(encoding="utf-8"), filename=str(path))
    except SyntaxError:
        return []
    found: list[tuple[int, str]] = []
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                found.append((node.lineno, alias.name))
        elif isinstance(node, ast.ImportFrom) and node.module:
            found.append((node.lineno, node.module))
    return found


def validate_api_router_layout(report: HarnessReport) -> None:
    """Spokes in ROUTERS_LAYOUT_SPOKES must not use adapter/inbound/api/v1/."""
    for spoke_id in sorted(ROUTERS_LAYOUT_SPOKES):
        api_root = BACKEND_APPS / spoke_id / "adapter" / "inbound" / "api"
        if not api_root.is_dir():
            continue

        v1_dir = api_root / "v1"
        if v1_dir.is_dir():
            router_files = [
                path
                for path in v1_dir.glob("*.py")
                if path.name != "__init__.py"
            ]
            if router_files:
                report.add(
                    "api-layout",
                    v1_dir.relative_to(REPO_ROOT),
                    (
                        f"{spoke_id}: use adapter/inbound/api/routers/ "
                        f"(found v1 routers: {', '.join(p.name for p in router_files)})"
                    ),
                )

        registry = api_root / "router_registry.py"
        if registry.is_file():
            text = registry.read_text(encoding="utf-8", errors="replace")
            if ".v1." in text or "api.v1" in text:
                report.add(
                    "api-layout",
                    registry.relative_to(REPO_ROOT),
                    f"{spoke_id}: router_registry must import from adapter.inbound.api.routers",
                )


def validate_spoke_imports(report: HarnessReport) -> None:
    """AST scan: forbid Spoke package importing another Spoke package."""
    if not BACKEND_APPS.exists():
        report.add("imports", BACKEND_APPS, "backend/apps 없음")
        return

    for py_file in BACKEND_APPS.rglob("*.py"):
        if "__pycache__" in py_file.parts:
            continue
        rel = py_file.relative_to(REPO_ROOT)
        try:
            spoke = py_file.relative_to(BACKEND_APPS).parts[0]
        except ValueError:
            continue
        if spoke not in SPOKE_IDS:
            continue

        for lineno, module in _imports_in_file(py_file):
            target = _module_to_spoke(module)
            if target and target != spoke:
                report.add(
                    "spoke-import",
                    rel,
                    f"L{lineno}: Spoke→Spoke import 금지 — {module!r} ({spoke} → {target})",
                )


def print_report(report: HarnessReport) -> None:
    if report.ok:
        print("harness-validator: OK")
        return
    print(f"harness-validator: {len(report.violations)} violation(s)", file=sys.stderr)
    for v in report.violations:
        print(f"  [{v.kind}] {v.path}: {v.message}", file=sys.stderr)


def main() -> int:
    parser = argparse.ArgumentParser(description="PROTEIER harness structural validator")
    parser.add_argument("--md-only", action="store_true")
    parser.add_argument("--imports-only", action="store_true")
    args = parser.parse_args()

    report = HarnessReport()
    run_md = not args.imports_only
    run_imports = not args.md_only
    run_layout = not args.md_only and not args.imports_only

    if run_md:
        validate_markdown(report)
    if run_imports:
        validate_spoke_imports(report)
    if run_layout:
        validate_api_router_layout(report)

    print_report(report)
    return 0 if report.ok else 1


if __name__ == "__main__":
    sys.exit(main())
