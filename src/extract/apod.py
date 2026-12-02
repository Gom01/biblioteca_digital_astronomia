"""Extract APOD (Astronomy Picture of the Day) posts.

APOD moved to science.nasa.gov, and the old api.nasa.gov/planetary/apod endpoint now
returns placeholder data ("NASA Science" + the NASA logo) for every date. So the APOD
posts are read from the science.nasa.gov WordPress API, like the NASA Science articles.
No API key is needed.
"""

from datetime import date, timedelta

import requests

from utils import save_to_json

APOD_API_URL = "https://science.nasa.gov/wp-json/wp/v2/image-article"
APOD_CATEGORY_ID = 22766  # WordPress category "APOD"
MAX_PER_REQUEST = 100  # WordPress API limit per request
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; NASAScienceCollector/1.0)"}


def get_raw_apod_posts(
    max_results: int,
    start_date: date | None = None,
    end_date: date | None = None,
) -> list[dict]:
    """Fetch the latest raw APOD posts (newest first), optionally within a date range."""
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
        if start_date:  # "after" is exclusive, so start from the end of the day before
            params["after"] = f"{(start_date - timedelta(days=1)).isoformat()}T23:59:59"
        if end_date:
            params["before"] = f"{end_date.isoformat()}T23:59:59"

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


def extract_apod(
    max_results: int,
    filename: str,
    start_date: date | None = None,
    end_date: date | None = None,
) -> list[dict]:
    """Return the raw data of the latest APOD posts and save it to a JSON file.

    It keeps every post (images and videos); the transform step keeps only the images.
    """
    raw_posts = get_raw_apod_posts(max_results, start_date, end_date)
    save_to_json(raw_posts, filename)
    return raw_posts
