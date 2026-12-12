#!/usr/bin/env python3
"""Generate a linked inventory of archived evidence by experiment."""
from pathlib import Path

root = Path(__file__).resolve().parents[1] / "outputs" / "evidence"
lines = ["# 实验文件索引", "", "[按实验内容查找](README.md) · [下载 V2 版图与寄生参数](https://github.com/zc100116/course-projects/releases/tag/advanced-digital-ic-v2.0)", "",
         "本页由 `scripts/evidence_index.py` 生成。点击目录名可查看该目录下的原始文件。", ""]
for d in sorted(p for p in root.rglob("*") if p.is_dir()):
    files = sorted(f for f in d.iterdir() if f.is_file())
    if not files:
        continue
    rel = d.relative_to(root)
    lines.append(f"## [{rel}]({rel}/)")
    for f in files:
        lines.append(f"- `{f.name}` ({f.stat().st_size // 1024} KiB)")
    lines.append("")
(root / "INDEX.md").write_text("\n".join(lines), encoding="utf-8")
print(f"[evidence_index] {root / 'INDEX.md'}")
