import html

from bs4 import BeautifulSoup

from transform.uat import find_categories, find_uat_subjects, keep_specific
from utils import read_json, small_image, write_json

RIGHTS = "Credit: NASA"
# Blocks of the NASA pages that are menus or share buttons, not article text
MENU_BLOCKS = [
    "wp-block-nasa-blocks-secondary-navigation",
    "wp-block-nasa-blocks-featured-link-list",
    "wp-block-nasa-blocks-social-media-links",
]


def is_valid(post: dict) -> bool:
    """Keep only real astronomy articles (no Earth science, schedules or tables)."""
    if post.get("read_time", 0) <= 1:
        return False
    # Earth Observatory articles are about the Earth (floods, storms...)
    if (
        post.get("parsely", {}).get("meta", {}).get("articleSection")
        == "Earth Observatory"
    ):
        return False
    slug = post.get("slug", "").lower()
    if any(word in slug for word in ("schedule", "agenda", "hyperwall", "timetable")):
        return False
    # A page with a table and almost no text is a schedule, not an article
    soup = BeautifulSoup(post.get("content", {}).get("rendered", ""), "html.parser")
    paragraphs = soup.find_all("p", class_="wp-block-paragraph")
    return not (soup.find("table") and len(paragraphs) < 3)


def html_to_text(html_text: str) -> str:
    """Return the text of an HTML string, without the NASA menus."""
    if not html_text:
        return ""
    soup = BeautifulSoup(html_text, "html.parser")
    for block in soup.find_all("div", class_=MENU_BLOCKS):
        block.decompose()
    return html.unescape(soup.get_text(separator="\n", strip=True))


def to_intermediate(post: dict) -> dict:
    """Keep the useful fields of a raw NASA Science post."""
    meta = post.get("parsely", {}).get("meta", {})
    authors = meta.get("author", [])
    title = meta.get("headline") or post.get("title", {}).get("rendered", "")
    return {
        "id": str(post["id"]),
        "title": html_to_text(title),
        "summary": html_to_text(post.get("excerpt", {}).get("rendered", "")),
        "content": html_to_text(post.get("content", {}).get("rendered", "")),
        "date": post.get("date", "")[:10],
        "author": html.unescape(authors[0].get("name", "NASA") if authors else "NASA"),
        "language": post.get("meta", {}).get("nasa_hds_core_meta_l10n", "en-US"),
        "primary_category": html.unescape(meta.get("articleSection", "")),
        "categories": [html.unescape(word) for word in meta.get("keywords", [])],
        "read_time": post.get("read_time", 0),
        "image_url": post.get("featured_image_url", ""),
        "url": post.get("link", ""),
    }


def to_final(
    article: dict, uat_terms: dict[str, dict], uat_broader: dict[str, set[str]]
) -> dict:
    """Put an article in the final format shared by the 3 sources."""
    text = f"{article['summary']} {article['content']}"
    found = find_uat_subjects(article["title"], text, uat_terms)
    subjects = keep_specific(found, uat_broader)
    return {
        "identifier": f"nasa-science-{article['id']}",
        "class": "dctype:Text",
        "title": article["title"],
        "description": article["summary"],
        "content": article["content"],
        "date": article["date"],
        "creator": article["author"],
        "rights": RIGHTS,
        "language": article["language"].split("-")[0],  # "en-US" -> "en"
        "subjects": subjects,
        "categories": find_categories(subjects, uat_broader),
        "source": article["url"],
        "media": {"ingester": "url", "url": small_image(article["image_url"])},
    }


def transform_nasa_science(
    raw_file: str,
    intermediate_file: str,
    final_file: str,
    uat_terms: dict[str, dict],
    uat_broader: dict[str, set[str]],
) -> list[dict]:
    """Clean the raw posts, then put them in the final format (both steps are saved)."""
    articles = [to_intermediate(post) for post in read_json(raw_file) if is_valid(post)]
    write_json(articles, intermediate_file)
    final = [to_final(article, uat_terms, uat_broader) for article in articles]
    write_json(final, final_file)
    return final
