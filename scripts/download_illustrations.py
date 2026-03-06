#!/usr/bin/env python3
import json, urllib.request, os, sys

BASE = os.path.dirname(os.path.dirname(__file__))
OUT_DIR = os.path.join(BASE, "assets", "images")

SEARCHES = {
    "paris":   "eiffel+tower+watercolor+painting+illustration",
    "tokyo":   "tokyo+japan+watercolor+painting+illustration",
    "newyork": "new+york+statue+liberty+watercolor+painting",
    "sydney":  "sydney+opera+house+watercolor+painting",
    "rome":    "rome+colosseum+watercolor+painting+illustration",
    "cairo":   "egypt+pyramids+watercolor+painting+illustration",
    "rio":     "rio+de+janeiro+christ+redeemer+watercolor+painting",
    "london":  "london+big+ben+watercolor+painting+illustration",
}

def search_unsplash(query, per_page=10):
    url = f"https://unsplash.com/napi/search/photos?query={query}&per_page={per_page}"
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req) as resp:
        return json.loads(resp.read())

def download_image(url, path):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req) as resp:
        data = resp.read()
    with open(path, "wb") as f:
        f.write(data)
    return len(data)

def main():
    for city, query in SEARCHES.items():
        print(f"\n{'='*50}")
        print(f"Searching: {city} ({query})")
        print(f"{'='*50}")

        try:
            data = search_unsplash(query)
        except Exception as e:
            print(f"  ERROR searching: {e}")
            continue

        results = data.get("results", [])
        if not results:
            print("  No results found!")
            continue

        for i, r in enumerate(results[:8]):
            desc = r.get("description") or r.get("alt_description") or "N/A"
            photo_id = r["id"]
            small_url = r["urls"]["small"]
            regular_url = r["urls"]["regular"]

            is_plus = "plus.unsplash.com" in small_url
            tag = " [PLUS-skip]" if is_plus else ""

            print(f"  [{i}] {photo_id}{tag}: {desc[:80]}")

        selected = None
        for r in results:
            url = r["urls"]["regular"]
            if "plus.unsplash.com" not in url:
                selected = r
                break

        if not selected:
            for r in results:
                url = r["urls"]["small"]
                if "plus.unsplash.com" not in url:
                    selected = r
                    break

        if not selected:
            print(f"  WARNING: No free image found for {city}, using first result")
            selected = results[0]

        dl_url = selected["urls"]["regular"]
        if "plus.unsplash.com" in dl_url:
            dl_url = selected["urls"]["small"]

        photo_id = selected["id"]
        desc = selected.get("description") or selected.get("alt_description") or "N/A"
        print(f"\n  >> Selected: {photo_id}: {desc[:80]}")

        out_path = os.path.join(OUT_DIR, f"{city}.jpg")
        try:
            size = download_image(dl_url, out_path)
            print(f"  >> Saved: {out_path} ({size/1024:.0f}KB)")
        except Exception as e:
            print(f"  ERROR downloading: {e}")

    print("\n\nDone!")

if __name__ == "__main__":
    main()
