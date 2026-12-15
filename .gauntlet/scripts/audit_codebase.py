#!/usr/bin/env python3
"""
PolyBox Flagship Cleanroom & Gauntlet Codebase Auditor (v2.0)
Enforces all AGENTS.md v2.0 hard gates across PolyKinematicsCore/, Sources/, PolyBoxAUv3/, and WidgetExtension/:
1. Production LOC tracking (--release-gate enforces 100,000 .. 125,000 production lines)
2. 8-line normalized sliding-window duplicate block ratio (< 2.0%)
3. Zero stub files (< 25 code lines, excluding bridging headers)
4. 100.0% Simplified Chinese /// documentation coverage (including 3-tag type headers)
5. Zero CJK characters inside user-visible string literals ("...")
6. Zero @unchecked Sendable and zero silent try? in production code
7. Zero sibling-project (aether/afpatch) or generic template blacklist identifiers, zero network/WebView APIs
"""
import argparse
import hashlib
import json
import os
import re
import sys
from collections import defaultdict

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PRODUCTION_DIRS = ["PolyKinematicsCore", "Sources", "PolyBoxAUv3", "WidgetExtension"]
TEST_DIRS = ["Tests"]
CODE_EXTS = (".swift", ".hpp", ".h", ".cpp", ".mm", ".metal")

SWIFT_TYPE_RE = re.compile(
    r"^\s*(?:@[A-Za-z0-9_()]+\s+)*(?:(?:public|internal|private|fileprivate|open|final|indirect)\s+)*\b(class|struct|enum|protocol|actor)\s+([A-Za-z_][A-Za-z0-9_]*)"
)
SWIFT_PUB_MEMBER_RE = re.compile(
    r"^\s*(?:@(?:MainActor|discardableResult|inlinable|Sendable|ViewBuilder)\s+)*(?:final\s+|override\s+|static\s+|class\s+)*public\s+(?:init\b|func\b|let\b|var\b|subscript\b)"
)
CJK_RE = re.compile(r"[\u4e00-\u9fff]")
STRING_LITERAL_RE = re.compile(r'"([^"\\]*(?:\\.[^"\\]*)*)"')
FORBIDDEN_TOKENS_RE = re.compile(
    r"\b(aether|Aether|afpatch|AetherStudioViewport|RigidBodyModalExciter|AcousticSignalChainEngine|"
    r"ContentView|HomeView|MainView|AppManager|AppState|BaseViewModel|SettingView|CommonUtils|MathHelper|AudioHelper|"
    r"URLSession|NWConnection|WKWebView|SFSafariViewController)\b"
)


def has_cn_doc_above(lines, idx: int, require_three_tags: bool = False) -> bool:
    j = idx - 1
    collected = []
    while j >= 0 and idx - j <= 20:
        prev = lines[j].strip()
        if prev.startswith("///"):
            collected.append(prev)
            j -= 1
            continue
        if prev.startswith("@") or prev == "":
            j -= 1
            continue
        break
    if not collected:
        return False
    blob = "\n".join(collected)
    if not CJK_RE.search(blob):
        return False
    if require_three_tags:
        return ("【职责说明】" in blob) and ("【设计模式】" in blob) and ("【设计原则】" in blob)
    return True


def analyze_file(path: str, rel: str, is_prod: bool):
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        lines = f.read().splitlines()

    is_swift = path.endswith(".swift")
    total = len(lines)
    blank = 0
    doc_comments = 0
    reg_comments = 0
    code = 0
    in_block = False

    norm_lines = []
    ui_cjk_leaks = []
    unchecked_sendables = []
    silent_try_optionals = []
    forbidden_hits = []

    for idx, raw in enumerate(lines):
        s = raw.strip()
        if not s:
            blank += 1
            continue
        if in_block:
            reg_comments += 1
            if "*/" in s:
                in_block = False
            continue
        if s.startswith("/*"):
            reg_comments += 1
            if "*/" not in s:
                in_block = True
            continue
        if s.startswith("///"):
            doc_comments += 1
            continue
        if s.startswith("//"):
            reg_comments += 1
            continue

        code += 1
        code_part = re.sub(r"\s+//.*$", "", s)

        if is_prod:
            if is_swift and "@unchecked Sendable" in code_part:
                unchecked_sendables.append(idx + 1)
            if is_swift and re.search(r"\btry\?", code_part):
                silent_try_optionals.append(idx + 1)
            for m in FORBIDDEN_TOKENS_RE.finditer(code_part):
                forbidden_hits.append((idx + 1, m.group(1)))
            for m in STRING_LITERAL_RE.finditer(code_part):
                if CJK_RE.search(m.group(1)):
                    ui_cjk_leaks.append((idx + 1, m.group(0)[:60]))

        if s not in {"{", "}", "})", "])", "else {", "default:", "break"} and not s.startswith(("import ", "#include ", "#import ")):
            norm_lines.append((idx + 1, re.sub(r"\s+", " ", s)))

    types_total = 0
    types_documented = 0
    missing_types = []
    pub_total = 0
    pub_documented = 0
    missing_pubs = []

    if is_prod and is_swift:
        for idx, raw in enumerate(lines):
            stripped = raw.strip()
            if stripped.startswith(("//", "/*")):
                continue
            tm = SWIFT_TYPE_RE.search(raw)
            if tm:
                is_private = bool(re.search(r"\b(private|fileprivate)\b", raw.split(tm.group(1))[0]))
                types_total += 1
                if has_cn_doc_above(lines, idx, require_three_tags=not is_private):
                    types_documented += 1
                else:
                    missing_types.append((idx + 1, stripped[:80]))
            elif SWIFT_PUB_MEMBER_RE.search(raw):
                pub_total += 1
                if has_cn_doc_above(lines, idx, require_three_tags=False):
                    pub_documented += 1
                else:
                    missing_pubs.append((idx + 1, stripped[:80]))

    return {
        "total": total,
        "code": code,
        "doc_comments": doc_comments,
        "reg_comments": reg_comments,
        "blank": blank,
        "types_total": types_total,
        "types_documented": types_documented,
        "missing_types": missing_types,
        "pub_total": pub_total,
        "pub_documented": pub_documented,
        "missing_pubs": missing_pubs,
        "norm_lines": norm_lines,
        "ui_cjk_leaks": ui_cjk_leaks,
        "unchecked_sendables": unchecked_sendables,
        "silent_try_optionals": silent_try_optionals,
        "forbidden_hits": forbidden_hits,
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--release-gate", action="store_true", help="Enforce >= 100,000 production LOC release gate")
    parser.add_argument("--json-out", default=os.path.join(ROOT, ".gauntlet", "audit_report.json"))
    args = parser.parse_args()

    prod_files = 0
    prod_total = 0
    prod_code = 0
    test_files = 0
    test_total = 0
    types_total = 0
    types_doc = 0
    pub_total = 0
    pub_doc = 0
    total_norm = 0

    stubs = []
    block_hashes = defaultdict(list)
    missing_types = []
    missing_pubs = []
    ui_leaks = []
    unchecked = []
    try_opts = []
    forbidden = []

    for top in PRODUCTION_DIRS + TEST_DIRS:
        base = os.path.join(ROOT, top)
        if not os.path.isdir(base):
            continue
        is_prod = top in PRODUCTION_DIRS
        for dirpath, _, filenames in os.walk(base):
            for fn in sorted(filenames):
                if not fn.endswith(CODE_EXTS):
                    continue
                full = os.path.join(dirpath, fn)
                rel = os.path.relpath(full, ROOT)
                res = analyze_file(full, rel, is_prod)

                if is_prod:
                    prod_files += 1
                    prod_total += res["total"]
                    prod_code += res["code"]
                    types_total += res["types_total"]
                    types_doc += res["types_documented"]
                    pub_total += res["pub_total"]
                    pub_doc += res["pub_documented"]

                    if not fn.endswith("Bridging-Header.h") and res["code"] < 25:
                        stubs.append((rel, res["code"]))

                    for ln, txt in res["missing_types"]:
                        missing_types.append(f"{rel}:{ln} {txt}")
                    for ln, txt in res["missing_pubs"]:
                        missing_pubs.append(f"{rel}:{ln} {txt}")
                    for ln, txt in res["ui_cjk_leaks"]:
                        ui_leaks.append(f"{rel}:{ln} {txt}")
                    for ln in res["unchecked_sendables"]:
                        unchecked.append(f"{rel}:{ln}")
                    for ln in res["silent_try_optionals"]:
                        try_opts.append(f"{rel}:{ln}")
                    for ln, tok in res["forbidden_hits"]:
                        forbidden.append(f"{rel}:{ln} [{tok}]")

                    norm = res["norm_lines"]
                    total_norm += len(norm)
                    if len(norm) >= 8:
                        for i in range(0, len(norm) - 7):
                            chunk = "\n".join(x[1] for x in norm[i:i + 8])
                            if len(chunk) < 220:
                                continue
                            h = hashlib.sha1(chunk.encode("utf-8")).hexdigest()[:12]
                            block_hashes[h].append((rel, norm[i][0]))
                else:
                    test_files += 1
                    test_total += res["total"]

    dup_blocks = {h: locs for h, locs in block_hashes.items() if len(locs) > 1}
    dup_lines = sum((len(locs) - 1) * 8 for locs in dup_blocks.values())
    dup_ratio = (dup_lines / max(1, total_norm)) * 100.0
    type_cov = (types_doc / max(1, types_total)) * 100.0
    pub_cov = (pub_doc / max(1, pub_total)) * 100.0

    report = {
        "production_files": prod_files,
        "production_total_lines": prod_total,
        "production_code_lines": prod_code,
        "test_files": test_files,
        "test_total_lines": test_total,
        "combined_lines": prod_total + test_total,
        "type_cn_doc_pct": round(type_cov, 2),
        "pub_member_cn_doc_pct": round(pub_cov, 2),
        "duplicate_ratio_pct": round(dup_ratio, 2),
        "stub_files": stubs,
        "ui_cjk_leaks": ui_leaks,
        "unchecked_sendables": unchecked,
        "silent_try_optionals": try_opts,
        "forbidden_identifiers": forbidden,
        "missing_type_docs": missing_types,
        "missing_pub_docs": missing_pubs,
    }

    os.makedirs(os.path.dirname(args.json_out), exist_ok=True)
    with open(args.json_out, "w", encoding="utf-8") as f:
        json.dump(report, f, indent=2, ensure_ascii=False)

    print(f"Production Source:   {prod_files} files | {prod_total:,} lines ({prod_code:,} code lines)")
    print(f"Test Source:         {test_files} files | {test_total:,} lines")
    print(f"Combined Total:      {prod_files + test_files} files | {prod_total + test_total:,} lines")
    print(f"CN 3-Tag Type Cov:   {types_doc}/{types_total} ({type_cov:.1f}%)")
    print(f"CN PubMember Cov:    {pub_doc}/{pub_total} ({pub_cov:.1f}%)")
    print(f"8-Line Dup Ratio:    {dup_ratio:.2f}% (< 2.0% gate)")
    print(f"Stub Files (<25):    {len(stubs)}")
    print(f"UI CJK Leaks:        {len(ui_leaks)}")
    print(f"@unchecked Sendable: {len(unchecked)}")
    print(f"Silent try? Count:   {len(try_opts)}")
    print(f"Forbidden Tokens:    {len(forbidden)}")

    failures = []
    if dup_ratio >= 2.0:
        failures.append(f"Duplicate block ratio {dup_ratio:.2f}% >= 2.0%")
    if stubs:
        failures.append(f"Stub files detected: {stubs}")
    if ui_leaks:
        failures.append(f"UI CJK leaks detected: {ui_leaks[:5]}")
    if unchecked:
        failures.append(f"@unchecked Sendable detected: {unchecked[:5]}")
    if try_opts:
        failures.append(f"Silent try? detected: {try_opts[:5]}")
    if forbidden:
        failures.append(f"Forbidden cleanroom tokens detected: {forbidden[:5]}")
    if missing_types:
        failures.append(f"Missing CN 3-tag type docs: {missing_types[:5]}")
    if missing_pubs:
        failures.append(f"Missing CN public member docs: {missing_pubs[:5]}")
    if args.release_gate and (prod_total < 100_000 or prod_total > 120_000):
        failures.append(f"Release gate requires 100,000..120,000 production lines (current: {prod_total:,})")

    if failures:
        print("\nAUDIT VERDICT: FAIL")
        for item in failures:
            print(f"  [X] {item}")
        sys.exit(1)

    print("\nAUDIT VERDICT: PASS")


if __name__ == "__main__":
    main()
