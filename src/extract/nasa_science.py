import requests

from utils import write_json

NASA_URL = "https://science.nasa.gov/wp-json/wp/v2/posts"
PAGE_SIZE = 100
# The API hides some posts, so a page can have fewer posts than PAGE_SIZE, or none at all.
# An empty page does not mean that there are no more posts: we stop after MAX_PAGES pages.
MAX_PAGES = 20
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; NASAScienceCollector/1.0)"}


def extract_nasa_science(count: int, filename: str) -> list[dict]:
    """Download the last NASA Science posts and save them as they are."""
    posts: list[dict] = []
    page = 1
    while len(posts) < count and page <= MAX_PAGES:
        params = {"per_page": PAGE_SIZE, "page": page}
        response = requests.get(NASA_URL, params=params, headers=HEADERS, timeout=60)
        if response.status_code == 400:  # the page is after the last one
            break
        response.raise_for_status()
        posts.extend(response.json())
        page += 1

    posts = posts[:count]
    write_json(posts, filename)
    return posts
