"""Extract APOD (Astronomy Picture of the Day) posts.

APOD moved to science.nasa.gov, and the old api.nasa.gov/planetary/apod endpoint now
returns placeholder data ("NASA Science" + the NASA logo) for every date. So the APOD
posts are read from the science.nasa.gov WordPress API, like the NASA Science articles.
No API key is needed.
"""

import requests

from utils import write_json

APOD_API_URL = "https://science.nasa.gov/wp-json/wp/v2/image-article"
APOD_CATEGORY_ID = 22766  # WordPress category "APOD"
MAX_PER_REQUEST = 100  # WordPress API limit per request
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; NASAScienceCollector/1.0)"}


def fetch_apod_posts(max_results: int) -> list[dict]:
    """Fetch the latest raw APOD posts (newest first)."""
    raw_posts: list[dict] = []
    page = 1

    while len(raw_posts) < max_results:
        params: dict[str, str | int] = {
            "categories": APOD_CATEGORY_ID,
            "per_page": min(MAX_PER_REQUEST, max_results - len(raw_posts)),
            "page": page,
            "orderby": "date",
            "order": "desc",
        }
        response = requests.get(
            APOD_API_URL, params=params, headers=HEADERS, timeout=60
        )
        if response.status_code == 400:  # Asked for a page past the last one
            break
        response.raise_for_status()

        items = response.json()
        if not items:
            break
        raw_posts.extend(items)

        if page >= int(response.headers.get("X-WP-TotalPages", page)):
            break
        page += 1

    return raw_posts[:max_results]


def extract_apod(max_results: int, filename: str) -> list[dict]:
    """Return the raw data of the latest APOD posts (images and videos) and save it."""
    raw_posts = fetch_apod_posts(max_results)
    write_json(raw_posts, filename)
    return raw_posts
