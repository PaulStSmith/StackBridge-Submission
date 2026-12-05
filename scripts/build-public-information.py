"""Export static policy pages from the app's information view without running Phoenix.

The deliberately narrow conversion fails on new HEEx expressions rather than
publishing broken or accidentally dynamic account content. Only the three public
sections are exported; account data and runtime settings never enter the build.
"""

import argparse
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PUBLIC_PATHS = {"about": "/stackbridge/", "privacy": "/stackbridge/privacy/", "terms": "/stackbridge/terms/"}


def build(output):
    """Render the three known public sections and copy only reviewed brand assets."""
    source = (ROOT / "stack_bridge/lib/stack_bridge_web/live/information_live.ex").read_text(encoding="utf-8")
    for action, title in [("about", "About"), ("privacy", "Privacy notice"), ("terms", "Terms of use")]:
        match = re.search(r'<section :if=\{@live_action == :' + action + r'\}[^>]*>(.*?)</section>', source, re.S)
        if not match:
            raise ValueError("Missing public section: " + action)
        content = re.sub(r'<\.link navigate=\{\s*~p"([^"]+)"\s*\}>', replace_link, match.group(1)).replace('</.link>', '</a>')
        if '{' in content or '<.' in content:
            raise ValueError("Unsupported dynamic expression in " + action)
        destination = output / ("index.html" if action == "about" else action + "/index.html")
        destination.parent.mkdir(parents=True, exist_ok=True)
        navigation = ' · '.join(f'<a href="{path}">{name.title()}</a>' for name, path in PUBLIC_PATHS.items())
        destination.write_text(f'''<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark"><title>{title} · StackBridge</title>
<link rel="canonical" href="https://byteforge.biz{PUBLIC_PATHS[action]}">
<link rel="icon" href="/stackbridge/favicon.ico"><link rel="stylesheet" href="/stackbridge/style.css"></head>
<body><header><a class="brand" href="/stackbridge/"><img src="/stackbridge/logo.png" alt="" width="52" height="52">StackBridge.</a><p>A little further, every day.</p></header>
<nav aria-label="Information pages">{navigation}</nav><main>{content}</main>
<footer>Public product information · The learning app runs locally. <a href="https://github.com/PaulStSmith/StackBridge-Submission">Source and local setup</a></footer></body></html>
''', encoding="utf-8")
    shutil.copyfile(ROOT / "scripts/public-information.css", output / "style.css")
    shutil.copyfile(ROOT / "stack_bridge/priv/static/images/stackbridge-logo.png", output / "logo.png")
    shutil.copyfile(ROOT / "stack_bridge/priv/static/favicon.ico", output / "favicon.ico")


def replace_link(match):
    """Keep policy navigation public and replace interactive routes with local setup instructions."""
    target = PUBLIC_PATHS.get(match.group(1), "https://github.com/PaulStSmith/StackBridge-Submission#development")
    return f'<a href="{target}">'


def main():
    """Accept an explicit output directory so the public site can be updated without other files."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / ".tools/public-information/stackbridge")
    args = parser.parse_args()
    build(args.output.resolve())
    print("Built three static public information pages.")


if __name__ == "__main__":
    main()
