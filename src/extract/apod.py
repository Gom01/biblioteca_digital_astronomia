import requests

from utils import write_json

# APOD moved to science.nasa.gov, so we use the WordPress API of that site
APOD_URL = "https://science.nasa.gov/wp-json/wp/v2/image-article"
APOD_CATEGORY = 22766  # id of the "APOD" category on science.nasa.gov
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; NASAScienceCollector/1.0)"}


def extract_apod(count: int, filename: str) -> list[dict]:
    """Download the last APOD posts (100 max) and save them as they are."""
    params: dict[str, str | int] = {
        "categories": APOD_CATEGORY,
        "per_page": count,  # WordPress gives 100 posts max in one request
        "orderby": "date",
        "order": "desc",
    }
    response = requests.get(APOD_URL, params=params, headers=HEADERS, timeout=60)
    response.raise_for_status()
    posts = response.json()
    write_json(posts, filename)
    return posts
