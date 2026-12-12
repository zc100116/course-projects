#!/usr/bin/env python3
"""Convert the course report (Markdown) into ONE self-contained HTML file.

    md2html.py REPORT.md OUT.html

- covers the Markdown used in the report: headings, paragraphs, blockquotes, pipe tables,
  fenced code, (nested) lists, images, **bold**, `code`, horizontal rules
- every image is embedded as base64; if evidence/09_报告用压缩图片/<name> exists (a reduced copy
  made for the report) it is used instead of the full-size file
- no external URL of any kind (scripts, styles, fonts, images all inline)
- table of contents from the ## / ### headings, figures numbered automatically
"""
from __future__ import annotations

import base64
import html
import pathlib
import re
import sys

MIME = {".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".svg": "image/svg+xml"}

CSS = """
:root { --fg:#1d2330; --muted:#5b6475; --bg:#ffffff; --panel:#f5f7fa; --line:#d9dee7; --accent:#1f5fae;
        --code:#eef1f6; }
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) {
        --fg:#e3e7ee; --muted:#9aa4b5; --bg:#14171c; --panel:#1c2027; --line:#323844; --accent:#7fb0ff;
        --code:#232833; } }
:root[data-theme="dark"] { --fg:#e3e7ee; --muted:#9aa4b5; --bg:#14171c; --panel:#1c2027; --line:#323844;
        --accent:#7fb0ff; --code:#232833; }
* { box-sizing: border-box; }
body { margin:0; background:var(--bg); color:var(--fg);
       font-family:"Noto Sans CJK SC","PingFang SC","Microsoft YaHei","Source Han Sans SC",sans-serif;
       font-size:16px; line-height:1.75; }
.wrap { display:flex; max-width:1280px; margin:0 auto; }
nav.toc { position:sticky; top:0; align-self:flex-start; width:270px; max-height:100vh; overflow:auto;
          padding:24px 12px 24px 20px; border-right:1px solid var(--line); font-size:14px; }
nav.toc a { color:var(--muted); text-decoration:none; display:block; padding:2px 0; }
nav.toc a:hover { color:var(--accent); }
nav.toc .l3 { padding-left:14px; font-size:13px; }
main { flex:1; min-width:0; padding:24px 40px 80px; }
h1 { font-size:28px; margin:8px 0 16px; }
h2 { font-size:22px; margin:40px 0 12px; padding-bottom:6px; border-bottom:2px solid var(--line); }
h3 { font-size:18px; margin:28px 0 8px; }
h4 { font-size:16px; margin:20px 0 6px; }
p, li { margin:6px 0; }
a { color:var(--accent); }
blockquote { margin:12px 0; padding:8px 16px; background:var(--panel); border-left:4px solid var(--accent);
             color:var(--muted); }
blockquote p { margin:2px 0; }
code { background:var(--code); padding:1px 5px; border-radius:4px; font-size:0.9em;
       font-family:"JetBrains Mono","Cascadia Mono",Consolas,monospace; overflow-wrap:anywhere; }
pre { background:var(--code); padding:12px 16px; border-radius:6px; overflow:auto; line-height:1.4; }
pre code { background:none; padding:0; }
.tbl { overflow-x:auto; margin:12px 0; }
table { border-collapse:collapse; font-size:14px; }
th, td { border:1px solid var(--line); padding:6px 10px; vertical-align:top; }
th { background:var(--panel); text-align:left; }
figure { margin:16px 0; text-align:center; }
figure img { max-width:100%; height:auto; border:1px solid var(--line); border-radius:4px; }
figcaption { color:var(--muted); font-size:14px; margin-top:4px; }
hr { border:none; border-top:1px solid var(--line); margin:28px 0; }
@media (max-width: 900px) { nav.toc { display:none; } main { padding:16px; } }
@media print { nav.toc { display:none; } main { padding:0; } h2 { break-before:page; } figure { break-inside:avoid; } }
"""


def inline(s: str) -> str:
    # code spans become placeholders first, so **bold** may contain `code`
    codes: list[str] = []

    def keep(m: re.Match) -> str:
        codes.append(f"<code>{html.escape(m.group(1))}</code>")
        return f"\x00{len(codes) - 1}\x00"
    t = html.escape(re.sub(r"`([^`]+)`", keep, s))
    t = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", t)
    return re.sub(r"\x00(\d+)\x00", lambda m: codes[int(m.group(1))], t)


class Conv:
    def __init__(self, root: pathlib.Path):
        self.root = root
        self.fig = 0
        self.toc: list[tuple[int, str, str]] = []
        self.ids = 0

    def image(self, alt: str, src: str) -> str:
        p = self.root / src
        small = self.root / "evidence" / "09_报告用压缩图片" / p.name
        f = small if small.exists() else p
        if not f.exists():
            raise SystemExit(f"image not found: {src}")
        mime = MIME[f.suffix.lower()]
        data = base64.b64encode(f.read_bytes()).decode()
        self.fig += 1
        return (f'<figure><img alt="{html.escape(alt)}" src="data:{mime};base64,{data}">'
                f"<figcaption>图 {self.fig}　{inline(alt)}</figcaption></figure>")

    def table(self, rows: list[str]) -> str:
        cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
        head, body = cells[0], cells[2:]
        h = "".join(f"<th>{inline(c)}</th>" for c in head)
        b = "".join("<tr>" + "".join(f"<td>{inline(c)}</td>" for c in r) + "</tr>" for r in body)
        return f'<div class="tbl"><table><thead><tr>{h}</tr></thead><tbody>{b}</tbody></table></div>'

    def lists(self, lines: list[str]) -> str:
        # items: (indent, ordered, text); continuation lines are appended to the item
        items: list[list] = []
        for l in lines:
            m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", l)
            if m:
                items.append([len(m.group(1)), m.group(2)[0].isdigit(), m.group(3)])
            elif items:
                items[-1][2] += " " + l.strip()
        out, stack = [], []
        for ind, ordered, text in items:
            while stack and ind < stack[-1][0]:
                out.append("</li></ol>" if stack.pop()[1] else "</li></ul>")
            if not stack or ind > stack[-1][0]:
                stack.append((ind, ordered))
                out.append("<ol><li>" if ordered else "<ul><li>")
            else:
                out.append("</li><li>")
            out.append(inline(text))
        while stack:
            out.append("</li></ol>" if stack.pop()[1] else "</li></ul>")
        return "".join(out)

    def convert(self, md: str) -> tuple[str, str]:
        lines = md.splitlines()
        out, i, title = [], 0, ""
        while i < len(lines):
            l = lines[i]
            if not l.strip():
                i += 1
                continue
            if l.startswith("```"):
                j = i + 1
                while j < len(lines) and not lines[j].startswith("```"):
                    j += 1
                out.append("<pre><code>" + html.escape("\n".join(lines[i + 1:j])) + "</code></pre>")
                i = j + 1
                continue
            m = re.match(r"^(#{1,4})\s+(.*)$", l)
            if m:
                lvl, text = len(m.group(1)), m.group(2)
                if lvl == 1 and not title:
                    title = text
                self.ids += 1
                hid = f"s{self.ids}"
                if lvl in (2, 3):
                    self.toc.append((lvl, hid, text))
                out.append(f'<h{lvl} id="{hid}">{inline(text)}</h{lvl}>')
                i += 1
                continue
            if re.match(r"^-{3,}\s*$", l):
                out.append("<hr>")
                i += 1
                continue
            m = re.match(r"^!\[(.*)\]\((.*)\)\s*$", l)
            if m:
                out.append(self.image(m.group(1), m.group(2)))
                i += 1
                continue
            if l.startswith(">"):
                block = []
                while i < len(lines) and lines[i].startswith(">"):
                    block.append(lines[i].lstrip(">").strip())
                    i += 1
                out.append("<blockquote>" + "".join(f"<p>{inline(b)}</p>" for b in block if b) + "</blockquote>")
                continue
            if l.lstrip().startswith("|"):
                block = []
                while i < len(lines) and lines[i].lstrip().startswith("|"):
                    block.append(lines[i])
                    i += 1
                out.append(self.table(block))
                continue
            if re.match(r"^\s*([-*]|\d+\.)\s+", l):
                block = []
                while i < len(lines) and lines[i].strip() and (
                        re.match(r"^\s*([-*]|\d+\.)\s+", lines[i]) or lines[i].startswith("  ")):
                    block.append(lines[i])
                    i += 1
                out.append(self.lists(block))
                continue
            para = []
            while i < len(lines) and lines[i].strip() and not re.match(
                    r"^(#{1,4}\s|```|>|\||!\[|\s*([-*]|\d+\.)\s+|-{3,}\s*$)", lines[i]):
                para.append(lines[i].strip())
                i += 1
            out.append(f"<p>{inline(' '.join(para))}</p>")
        return title, "\n".join(out)


def main() -> None:
    src, dst = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    c = Conv(src.parent)
    title, body = c.convert(src.read_text(encoding="utf-8"))
    toc = "".join(f'<a class="l{l}" href="#{i}">{inline(t)}</a>' for l, i, t in c.toc)
    page = (f'<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">'
            f'<meta name="viewport" content="width=device-width, initial-scale=1">'
            f"<title>INT8 脉动阵列课程设计报告</title><style>{CSS}</style></head><body>"
            f'<div class="wrap"><nav class="toc"><strong>目录</strong>{toc}</nav><main>{body}</main></div>'
            f"</body></html>")
    dst.write_text(page, encoding="utf-8")
    print(f"[md2html] {dst} ({dst.stat().st_size / 1e6:.1f} MB, {c.fig} figures)")


if __name__ == "__main__":
    main()
