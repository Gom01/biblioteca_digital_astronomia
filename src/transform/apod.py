import html
import re

from bs4 import BeautifulSoup, Tag

from transform.uat import find_categories, find_uat_subjects, keep_specific
from utils import read_json, small_image, write_json

# An APOD post is one block of text: title, "Explanation:", date, credit, "Authors & editors:".
# The labels change a bit between years ("Date:" or "Date", "Credit:" or "Credit & Copyright:"),
# so we cut the text with these regular expressions.
DATE = r"Date:?\s+\w+ \d{1,2}, \d{4}"
# "Tomorrow's picture: ..." or "Tomorrow: ..." announces the next APOD, it is not part of this one
EXPLANATION_END = rf"(?:Tomorrow(?:.s picture)?:|{DATE}|Authors & editors:|$)"
EXPLANATION_RE = re.compile(rf"Explanation:\s*(.*?)\s*{EXPLANATION_END}", re.DOTALL)
CREDIT_RE = re.compile(rf"{DATE}\s*(.*?)\s*Authors & editors:", re.DOTALL)
CREDIT_LABEL_RE = re.compile(
    r"^(?:(?:Image |Photo |Video |Illustration |Color )?Credits?(?: (?:&|and) (?:Copyright|License))?:?\s*)+",
    re.IGNORECASE,
)
AUTHORS_RE = re.compile(r"Authors & editors:\s*(.*?)\s*(?:A service of:|$)", re.DOTALL)
TITLE_START_RE = re.compile(
    r"^APOD:\s*\d{4} \w+ \d{1,2}\s*[–-]\s*"
)  # "APOD: 2026 Dec 9 - "
# Message added to some posts when APOD moved to science.nasa.gov
MOVING_MESSAGE_RE = re.compile(r"\s*APOD.s main (?:NASA )?site is moving.*$", re.DOTALL)
VIDEO_SITES = ("youtube.com", "youtu.be", "vimeo.com")


def clean_text(text: str) -> str:
    """Remove extra spaces, also the ones left before punctuation by the HTML links."""
    text = re.sub(r"\s+", " ", html.unescape(text)).strip()
    text = re.sub(r"\(\s+", "(", text)
    text = re.sub(r"\s+(-\w)", r"\1", text)  # "bow-shock -like" -> "bow-shock-like"
    return re.sub(r"\s+([,.;:!?)’]|'s\b)", r"\1", text)  # "binary ’s" -> "binary’s"


def find_explanation(text: str, title: str) -> str:
    """Return the explanation of the picture (after "Explanation:", or after the title)."""
    match = EXPLANATION_RE.search(text)
    if not match and title and title in text:  # some posts have no "Explanation:" label
        after_title = text[text.index(title) + len(title) :]
        match = re.match(rf"\s*(.*?)\s*{EXPLANATION_END}", after_title, re.DOTALL)
    if not match:
        return ""
    return MOVING_MESSAGE_RE.sub("", clean_text(match.group(1)))


def read_html(post: dict) -> BeautifulSoup:
    """Read the HTML of a post, without the APOD menu."""
    soup = BeautifulSoup(post.get("content", {}).get("rendered", ""), "html.parser")
    for menu in soup.find_all(
        "div", class_="wp-block-nasa-blocks-secondary-navigation"
    ):
        menu.decompose()
    return soup


def find_media(soup: BeautifulSoup) -> tuple[str, str]:
    """Return the type ("image", "video" or "other") and the URL of the APOD of the day."""
    for iframe in soup.find_all("iframe"):
        src = str(iframe.get("src", ""))
        if any(site in src for site in VIDEO_SITES):
            return "video", src
    for tag_name in ("source", "video"):
        tag = soup.find(tag_name)
        if isinstance(tag, Tag) and tag.get("src"):
            return "video", str(tag["src"])
    image = soup.find("img")
    if isinstance(image, Tag) and image.get("src"):
        return "image", str(image["src"])
    return "other", ""


def is_image(post: dict) -> bool:
    """Keep only the days where the APOD is an image (not a video)."""
    media_type, _ = find_media(read_html(post))
    return media_type == "image"


def to_intermediate(post: dict) -> dict:
    """Keep the classic APOD fields of a raw post, with clean text."""
    soup = read_html(post)
    text = soup.get_text(separator=" ", strip=True)
    title = TITLE_START_RE.sub(
        "", clean_text(post.get("title", {}).get("rendered", ""))
    )

    # "Credit & Copyright: X" means X owns the picture, "Credit: X" only gives the name
    credit = CREDIT_RE.search(text)
    credit_text = clean_text(credit.group(1)) if credit else ""
    label = CREDIT_LABEL_RE.match(credit_text)
    creator = credit_text[label.end() :] if label else credit_text
    has_copyright = label is not None and "copyright" in label.group(0).lower()
    rights = f"© {creator}" if has_copyright else f"Credit: {creator}"

    authors = AUTHORS_RE.search(text)
    _, image_url = find_media(soup)
    # The featured image has size parameters (?w=...&h=...), without them it is full size
    featured_image = post.get("featured_image_url") or ""
    return {
        "id": str(post["id"]),
        "class": "dctype:StillImage",
        "date": post.get("date", "")[:10],
        "title": title,
        "explanation": find_explanation(text, title),
        "creator": creator,
        "rights": rights if creator else "",
        "authors": clean_text(authors.group(1)) if authors else "",
        "language": post.get("meta", {}).get("nasa_hds_core_meta_l10n", "en-US"),
        "subjects": [],  # filled later with the UAT
        "main_subject": None,
        "image_url": image_url or featured_image,
        "hd_image_url": featured_image.split("?")[0],
        "thumbnail_url": featured_image,
        "url": post.get("link", ""),
    }


def to_final(
    image: dict, uat_terms: dict[str, dict], uat_broader: dict[str, set[str]]
) -> dict:
    """Put an APOD image in the final format shared by the 3 sources."""
    found = find_uat_subjects(image["title"], image["explanation"], uat_terms)
    subjects = keep_specific(found, uat_broader)
    return {
        "identifier": f"apod-{image['date']}",  # one APOD per day
        "class": image["class"],
        "title": image["title"],
        "description": image["explanation"],
        "content": "",  # the whole text is already in the description
        "date": image["date"],
        "creator": image["creator"],
        "rights": image["rights"],
        "language": image["language"].split("-")[0],  # "en-US" -> "en"
        "subjects": subjects,
        "categories": find_categories(subjects, uat_broader),
        "source": image["url"],
        "media": {"ingester": "url", "url": small_image(image["image_url"])},
    }


def transform_apod(
    raw_file: str,
    intermediate_file: str,
    final_file: str,
    uat_terms: dict[str, dict],
    uat_broader: dict[str, set[str]],
) -> list[dict]:
    """Clean the raw posts, then put them in the final format (both steps are saved)."""
    images = [to_intermediate(post) for post in read_json(raw_file) if is_image(post)]
    write_json(images, intermediate_file)
    final = [to_final(image, uat_terms, uat_broader) for image in images]
    write_json(final, final_file)
    return final
