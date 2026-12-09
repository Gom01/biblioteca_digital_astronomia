import html
import re

from bs4 import BeautifulSoup, Tag

from transform.uat import find_uat_subjects
from utils import read_json, write_json

# Labels that split the text of an APOD post into sections.
# They vary between years: "Date:" / "Date", "Credit:" / "Credit & Copyright:" / "Credit Credit:"...
DATE_LABEL = r"Date:?\s+\w+ \d{1,2}, \d{4}"
EXPLANATION_END = rf"(?:Tomorrow.s picture:|{DATE_LABEL}|Authors & editors:|$)"
EXPLANATION_RE = re.compile(rf"Explanation:\s*(.*?)\s*{EXPLANATION_END}", re.DOTALL)
# Notice added to some posts during the move to science.nasa.gov
MOVING_NOTICE_RE = re.compile(r"\s*APOD.s main (?:NASA )?site is moving.*$", re.DOTALL)
CREDIT_RE = re.compile(rf"{DATE_LABEL}\s*(.*?)\s*Authors & editors:", re.DOTALL)
CREDIT_LABEL_RE = re.compile(
    r"^(?:(?:Image |Photo |Video |Illustration |Color )?Credits?(?: (?:&|and) (?:Copyright|License))?:?\s*)+",
    re.IGNORECASE,
)
AUTHORS_RE = re.compile(r"Authors & editors:\s*(.*?)\s*(?:A service of:|$)", re.DOTALL)
TITLE_PREFIX_RE = re.compile(r"^APOD:\s*\d{4} \w+ \d{1,2}\s*[–-]\s*")
VIDEO_HOSTS = ("youtube.com", "youtu.be", "vimeo.com")


def clean_text(text: str) -> str:
    """Collapse whitespace and remove the spaces left around punctuation by inline links."""
    text = re.sub(r"\s+", " ", html.unescape(text)).strip()
    text = re.sub(r"\(\s+", "(", text)
    text = re.sub(r"\s+(-\w)", r"\1", text)  # "bow-shock -like" -> "bow-shock-like"
    return re.sub(r"\s+([,.;:!?)’]|'s\b)", r"\1", text)  # "binary ’s" -> "binary’s"


def find_explanation(text: str, title: str) -> str:
    """Return the explanation of an APOD post.

    It usually follows the "Explanation:" label, but some posts have no label: then it is
    the text right after the title.
    """
    match = EXPLANATION_RE.search(text)
    if not match and title and title in text:
        after_title = text[text.index(title) + len(title) :]
        match = re.match(rf"\s*(.*?)\s*{EXPLANATION_END}", after_title, re.DOTALL)
    if not match:
        return ""
    return MOVING_NOTICE_RE.sub("", clean_text(match.group(1)))


def parse_post_html(post: dict) -> BeautifulSoup:
    """Parse the HTML of a post, without the APOD navigation menu."""
    soup = BeautifulSoup(post.get("content", {}).get("rendered", ""), "html.parser")
    for block in soup.find_all(
        "div", class_="wp-block-nasa-blocks-secondary-navigation"
    ):
        block.decompose()
    return soup


def find_media(soup: BeautifulSoup) -> tuple[str, str]:
    """Return the media type ("image", "video" or "other") and URL of an APOD post."""
    for iframe in soup.find_all("iframe"):
        src = str(iframe.get("src", ""))
        if any(host in src for host in VIDEO_HOSTS):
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
    """Return True if the APOD of that day is an image (not a video or interactive page)."""
    media_type, _ = find_media(parse_post_html(post))
    return media_type == "image"


def to_intermediate(post: dict) -> dict:
    """Keep only the classic APOD fields of a post, with clean text."""
    soup = parse_post_html(post)
    text = soup.get_text(separator=" ", strip=True)

    credit = CREDIT_RE.search(text)
    authors = AUTHORS_RE.search(text)

    # "Credit & Copyright: X" -> X owns the image; "Credit: X" -> no copyright notice
    credit_text = clean_text(credit.group(1)) if credit else ""
    label = CREDIT_LABEL_RE.match(credit_text)
    creator = credit_text[label.end() :] if label else credit_text
    has_copyright = label is not None and "copyright" in label.group(0).lower()
    rights = f"© {creator}" if has_copyright else f"Credit: {creator}"

    title = TITLE_PREFIX_RE.sub(
        "", clean_text(post.get("title", {}).get("rendered", ""))
    )
    _, image_url = find_media(soup)
    # The featured image URL has resize parameters (?w=...&h=...); without them it is full size
    featured_image = post.get("featured_image_url") or ""

    return {
        "id": str(post["id"]),
        "class": "dctype:StillImage",  # only image posts are kept
        "date": post.get("date", "")[:10],
        "title": title,
        "explanation": find_explanation(text, title),
        "creator": creator,
        "rights": rights if creator else "",
        "authors": clean_text(authors.group(1)) if authors else "",
        "language": post.get("meta", {}).get("nasa_hds_core_meta_l10n", "en-US"),
        # Not in the APOD data: filled later by the UAT annotator
        "subjects": [],
        "main_subject": None,
        "image_url": image_url or featured_image,
        "hd_image_url": featured_image.split("?")[0],
        "thumbnail_url": featured_image,
        "url": post.get("link", ""),
    }


def to_final(image: dict, uat_terms: dict[str, dict]) -> dict:
    """Convert one intermediate APOD image into the final common format."""
    image_url = image["image_url"]
    if "dynamicimage" in image_url:  # Omeka runs out of memory with huge images
        image_url = image_url.split("?")[0] + "?w=1280"
    return {
        "identifier": f"apod-{image['date']}",  # one APOD per day
        "class": image["class"],
        "title": image["title"],
        "description": image["explanation"],
        "content": "",  # the full text is already in the description
        "date": image["date"],
        "creator": image["creator"],
        "rights": image["rights"],
        "language": image["language"].split("-")[0],  # "en-US" -> "en"
        "subjects": find_uat_subjects(image["title"], image["explanation"], uat_terms),
        "source": image["url"],
        "media": {"ingester": "url", "url": image_url},
    }


def transform_apod_intermediate(input_file: str, output_file: str) -> list[dict]:
    """Keep only the image posts, convert them to the intermediate format and save them."""
    images = [to_intermediate(post) for post in read_json(input_file) if is_image(post)]
    write_json(images, output_file)
    return images


def transform_apod_final(
    input_file: str, output_file: str, uat_terms: dict[str, dict]
) -> list[dict]:
    """Convert the intermediate APOD images to the final common format and save them."""
    images = [to_final(image, uat_terms) for image in read_json(input_file)]
    write_json(images, output_file)
    return images
