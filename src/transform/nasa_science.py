import html

from bs4 import BeautifulSoup

from transform.uat import find_uat_subjects
from utils import read_json, write_json

RIGHTS = "Credit: NASA"


def is_real_article(article: dict) -> bool:
    """Return True if the post is a real astronomy article (not Earth science or a schedule)."""
    if article.get("read_time", 0) <= 1:
        return False

    # Earth Observatory articles are about the Earth (floods, storms...), not astronomy
    section = article.get("parsely", {}).get("meta", {}).get("articleSection", "")
    if section == "Earth Observatory":
        return False

    slug = article.get("slug", "").lower()
    excluded_keywords = ("schedule", "agenda", "hyperwall", "timetable")
    if any(word in slug for word in excluded_keywords):
        return False

    html_content = article.get("content", {}).get("rendered", "")
    soup = BeautifulSoup(html_content, "html.parser")
    has_table = soup.find("table") is not None
    paragraphs = soup.find_all("p", class_="wp-block-paragraph")

    return not (has_table and len(paragraphs) < 3)


def html_to_text(html_content: str, remove_nasa_blocks: bool = False) -> str:
    """Strip HTML tags, decode HTML entities, and optionally remove NASA navigation/social blocks."""
    if not html_content:
        return ""
    soup = BeautifulSoup(html_content, "html.parser")

    if remove_nasa_blocks:
        noise_classes = [
            "wp-block-nasa-blocks-secondary-navigation",
            "wp-block-nasa-blocks-featured-link-list",
            "wp-block-nasa-blocks-social-media-links",
        ]
        for block in soup.find_all("div", class_=noise_classes):
            block.decompose()

    return html.unescape(soup.get_text(separator="\n", strip=True))


def to_intermediate(article: dict) -> dict:
    """Keep only the selected metadata and clean text of a NASA Science article."""
    parsely_meta = article.get("parsely", {}).get("meta", {})
    authors = parsely_meta.get("author", [])
    author_name = authors[0].get("name", "NASA") if authors else "NASA"
    title = parsely_meta.get("headline") or article.get("title", {}).get("rendered", "")

    return {
        "id": str(article["id"]),
        "title": html_to_text(title),
        "summary": html_to_text(article.get("excerpt", {}).get("rendered", "")),
        "content": html_to_text(
            article.get("content", {}).get("rendered", ""), remove_nasa_blocks=True
        ),
        "date": article.get("date", "")[:10],
        "author": html.unescape(author_name),
        "language": article.get("meta", {}).get("nasa_hds_core_meta_l10n", "en-US"),
        "primary_category": html.unescape(parsely_meta.get("articleSection", "")),
        "categories": [html.unescape(cat) for cat in parsely_meta.get("keywords", [])],
        "read_time": article.get("read_time", 0),
        "image_url": article.get("featured_image_url", ""),
        "url": article.get("link", ""),
    }


def to_final(article: dict, uat_terms: dict[str, dict]) -> dict:
    """Convert one intermediate NASA Science article into the final common format."""
    image_url = article["image_url"]
    if "dynamicimage" in image_url:  # Omeka runs out of memory with huge images
        image_url = image_url.split("?")[0] + "?w=1280"
    text = f"{article['summary']} {article['content']}"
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
        "subjects": find_uat_subjects(article["title"], text, uat_terms),
        "source": article["url"],
        "media": {"ingester": "url", "url": image_url},
    }


def transform_nasa_science_intermediate(
    input_file: str, output_file: str
) -> list[dict]:
    """Filter the raw articles, convert them to the intermediate format and save them."""
    articles = [
        to_intermediate(article)
        for article in read_json(input_file)
        if is_real_article(article)
    ]
    write_json(articles, output_file)
    return articles


def transform_nasa_science_final(
    input_file: str, output_file: str, uat_terms: dict[str, dict]
) -> list[dict]:
    """Convert the intermediate articles to the final common format and save them."""
    articles = [to_final(article, uat_terms) for article in read_json(input_file)]
    write_json(articles, output_file)
    return articles
