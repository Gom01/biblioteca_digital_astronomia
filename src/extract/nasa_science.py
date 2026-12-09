import requests

from utils import write_json

NASA_URL = "https://science.nasa.gov/wp-json/wp/v2/posts"
PAGE_SIZE = 10  # the NASA server answers faster with its default page size
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; NASAScienceCollector/1.0)"}


def extract_nasa_science(count: int, filename: str) -> list[dict]:
    """Download the last NASA Science posts and save them as they are."""
    posts: list[dict] = []
    page = 1
    while len(posts) < count:
        params = {"per_page": PAGE_SIZE, "page": page}
        response = requests.get(NASA_URL, params=params, headers=HEADERS, timeout=15)
        if response.status_code in (400, 403):  # no more pages
            break
        response.raise_for_status()
        if not response.json():
            break
        posts.extend(response.json())
        page += 1

    posts = posts[:count]
    write_json(posts, filename)
    return posts
