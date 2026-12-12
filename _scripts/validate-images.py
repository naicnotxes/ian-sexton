from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import urlsplit, unquote
import posixpath
import argparse
import sys

parser = argparse.ArgumentParser()
parser.add_argument("--baseurl", default="")
args = parser.parse_args()

root = Path("_site").resolve()
baseurl = args.baseurl.rstrip("/")
errors = set()
checked = set()

extensions = {
    ".jpg", ".jpeg", ".png", ".webp",
    ".gif", ".svg", ".avif", ".ico"
}

if not root.is_dir():
    sys.exit("ERROR: Build the Jekyll site first.")

def check_url(url, page):
    parts = urlsplit(url.strip())

    if parts.scheme or parts.netloc or not parts.path:
        return

    path = unquote(parts.path)

    if path.startswith("/"):
        if baseurl and path.startswith(baseurl + "/"):
            path = path[len(baseurl):]
        path = path.lstrip("/")
    else:
        path = posixpath.join(
            page.relative_to(root).parent.as_posix(),
            path
        )

    path = posixpath.normpath(path)
    checked.add(path)

    if path.startswith("img/"):
        errors.add((str(page.relative_to(root)), url,
                    "Original image reference"))
    elif not (root / path).is_file():
        errors.add((str(page.relative_to(root)), url,
                    "Missing image"))

class ImageParser(HTMLParser):
    def __init__(self, page):
        super().__init__()
        self.page = page

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)

        if tag == "img" and attrs.get("src"):
            check_url(attrs["src"], self.page)

        if tag in ("img", "source") and attrs.get("srcset"):
            for candidate in attrs["srcset"].split(","):
                fields = candidate.strip().split()
                if fields:
                    check_url(fields[0], self.page)

        if tag == "a" and attrs.get("href"):
            url = attrs["href"]
            if Path(urlsplit(url).path).suffix.lower() in extensions:
                check_url(url, self.page)

for page in root.rglob("*.html"):
    ImageParser(page).feed(page.read_text(encoding="utf-8"))

print(f"Checked {len(checked)} unique local image paths.")

if errors:
    for page, url, reason in sorted(errors):
        print(f"ERROR: {reason}: {url} ({page})")
    sys.exit(1)

print("PASS: All local image references are valid.")
