#!/usr/bin/env python3
"""Find the Chrome profile for a task site.

usage: profiles.py <site> <list_pages.txt>
  site: host or host+path prefix, e.g. "admin.shopify.com/store/my-store"
  list_pages.txt: output of `cdt list_pages`

Prints one JSON object:
  {"mode": "profile"|"recent"|"ask", "reason": str,
   "profile": {...} | null, "candidates": [{dir,name,email,opener,tabs,visits}]}
"""
import glob, json, os, re, shutil, sqlite3, sys, tempfile, time
from urllib.parse import urlsplit

ROOT = os.path.expanduser("~/Library/Application Support/Google/Chrome")
DAYS = 30


def norm(u):
    """'https://www.x.com/a?b' -> 'x.com/a?b' (no scheme, no www.)."""
    s = urlsplit(u if "://" in u else "https://" + u)
    host = (s.hostname or "").removeprefix("www.")
    rest = s.path + ("?" + s.query if s.query else "")
    return host + rest


def read_pages(path):
    pages = []
    for line in open(path, encoding="utf-8", errors="ignore"):
        line = line.rstrip("\r\n")
        m = re.match(r"^(\d+): (?:.* \()?(\w[\w+.-]*://[^ ]*?)\)?( \[selected\])?$", line)
        if m and m.group(2).startswith(("http://", "https://")):
            pages.append({"id": int(m.group(1)), "url": m.group(2)})
    return pages


def session_blob(pdir):
    files = sorted(glob.glob(os.path.join(ROOT, pdir, "Sessions", "Session_*")), key=os.path.getmtime)
    if not files:
        return b""
    return b"\n".join(re.findall(rb"[\x20-\x7e]{8,}", open(files[-1], "rb").read()))


def history_visits(pdir, site):
    src = os.path.join(ROOT, pdir, "History")
    if not os.path.exists(src):
        return 0
    tmp = tempfile.mkdtemp()
    try:
        dst = os.path.join(tmp, "History")
        shutil.copy2(src, dst)  # Chrome locks the original
        cutoff = int((time.time() - DAYS * 86400 + 11644473600) * 1_000_000)
        con = sqlite3.connect(dst)
        n = 0
        for (url, count) in con.execute(
            "SELECT url, visit_count FROM urls WHERE last_visit_time > ? AND url LIKE ?",
            (cutoff, "%" + site.split("/")[0] + "%"),
        ):
            if norm(url).startswith(site):
                n += count
        con.close()
        return n
    except Exception:
        return 0
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main():
    site = norm(sys.argv[1]).rstrip("/")
    pages = read_pages(sys.argv[2])
    try:
        info = json.load(open(os.path.join(ROOT, "Local State")))["profile"]["info_cache"]
    except PermissionError:
        sys.exit("ERROR: cannot read Chrome files in %s. The Antigravity terminal sandbox blocks them. "
                 "Turn off the terminal sandbox in Antigravity settings, then try again." % ROOT)

    blobs = {d: session_blob(d) for d in info}
    owner = {}  # page id -> profile dir (only when one profile matches)
    for p in pages:
        for size in (len(p["url"]), 60):
            hits = [d for d, b in blobs.items() if p["url"][:size].encode() in b]
            if len(hits) == 1:
                owner[p["id"]] = hits[0]
                break

    cands = []
    for d in info:
        own = [p for p in pages if owner.get(p["id"]) == d]
        if not own:
            continue  # profile is not open
        on_site = [p for p in own if norm(p["url"]).startswith(site)]
        cands.append({
            "dir": d, "name": info[d].get("name"), "email": info[d].get("user_name"),
            "opener": (on_site or own)[0]["id"], "tabs": len(on_site),
            "visits": history_visits(d, site),
        })

    with_tabs = [c for c in cands if c["tabs"]]
    with_hist = [c for c in cands if c["visits"]]
    if len(with_tabs) == 1:
        out = ("profile", "only this profile has a tab open on the site", with_tabs)
    elif len(with_tabs) > 1:
        out = ("ask", "more than one profile has a tab open on the site", with_tabs)
    elif len(with_hist) == 1:
        out = ("profile", "only this profile visited the site in the last %d days" % DAYS, with_hist)
    elif len(with_hist) > 1:
        out = ("ask", "more than one profile visited the site in the last %d days" % DAYS, with_hist)
    else:
        out = ("recent", "no open profile used the site; use the recent profile", [])
    mode, reason, chosen = out
    print(json.dumps({
        "mode": mode, "reason": reason,
        "profile": chosen[0] if mode == "profile" else None,
        "candidates": chosen if mode == "ask" else cands,
    }))


if __name__ == "__main__":
    main()
