import os
from collections import Counter

import requests
from dotenv import load_dotenv

from utils import read_json

load_dotenv()

OMEKA_API_URL = os.getenv("OMEKA_API_URL", "http://localhost:8080/api")
AUTH = {
    "key_identity": os.getenv("OMEKA_API_ID", ""),
    "key_credential": os.getenv("OMEKA_API_KEY", ""),
}

# Omeka ids of the Dublin Core classes
CLASS_IDS = {
    "dctype:Text": 31,  # Articles (NASA Science)
    "dctype:StillImage": 33,  # Images (APOD)
    "dctype:MovingImage": 34,  # Videos (YouTube)
}

# Omeka ids of our resource templates
TEMPLATE_IDS = {
    "dctype:StillImage": 2,  # Image
    "dctype:MovingImage": 3,  # Video
    "dctype:Text": 4,  # Article
}

# Omeka ids of our item sets (collections)
ITEM_SET_IDS = {
    "dctype:StillImage": 1,  # APOD Images
    "dctype:MovingImage": 2,  # NASA Videos
    "dctype:Text": 3,  # NASA Science Articles
}


def literal_value(property_id: int, value: str) -> dict:
    """Return an Omeka text value."""
    return {"type": "literal", "property_id": property_id, "@value": value}


def uri_value(property_id: int, url: str, label: str = "") -> dict:
    """Return an Omeka link value (URL + label)."""
    return {"type": "uri", "property_id": property_id, "@id": url, "o:label": label}


def to_omeka_item(resource: dict) -> dict:
    """Convert one resource of the final format into an Omeka item."""
    return {
        "o:resource_class": {"o:id": CLASS_IDS[resource["class"]]},
        "o:resource_template": {"o:id": TEMPLATE_IDS[resource["class"]]},
        "o:item_set": [{"o:id": ITEM_SET_IDS[resource["class"]]}],
        # The numbers are the Omeka ids of the Dublin Core properties
        "dcterms:title": [literal_value(1, resource["title"])],
        "dcterms:creator": [literal_value(2, resource["creator"])],
        "dcterms:subject": [
            uri_value(3, subject["uri"], subject["label"])
            for subject in resource["subjects"]
        ],
        "dcterms:description": [literal_value(4, resource["description"])],
        "dcterms:date": [literal_value(7, resource["date"])],
        "dcterms:identifier": [literal_value(10, resource["identifier"])],
        "dcterms:source": [uri_value(11, resource["source"])],
        "dcterms:language": [literal_value(12, resource["language"])],
        "dcterms:rights": [literal_value(15, resource["rights"])],
        # Full text of the articles (empty for videos and images)
        "bibo:content": [literal_value(91, resource["content"])],
        # "youtube" reads "o:source", "url" downloads "ingest_url"
        "o:media": [
            {
                "o:ingester": resource["media"]["ingester"],
                "o:source": resource["media"]["url"],
                "ingest_url": resource["media"]["url"],
            }
        ],
    }


def get_all_items() -> list[dict]:
    """Return every item of Omeka."""
    params = {**AUTH, "per_page": "10000"}  # All items at once
    response = requests.get(f"{OMEKA_API_URL}/items", params=params, timeout=120)
    response.raise_for_status()
    return response.json()


def get_existing_identifiers() -> set[str]:
    """Return the dcterms:identifier of every item already in Omeka."""
    return {
        value["@value"]
        for item in get_all_items()
        for value in item.get("dcterms:identifier", [])
    }


def load_to_omeka(filename: str) -> int:
    """Add the resources of a final JSON file that are not in Omeka yet (no deletion)."""
    existing = get_existing_identifiers()
    added = 0
    for resource in read_json(filename):
        if resource["identifier"] in existing:
            continue
        url = f"{OMEKA_API_URL}/items"
        response = requests.post(
            url, params=AUTH, json=to_omeka_item(resource), timeout=120
        )
        response.raise_for_status()
        added += 1
    return added


def update_subject_facet() -> int:
    """Put every subject used in Omeka in the "Subject" filter of the Search page."""
    # Most used subjects first; items added by hand are counted too
    subjects = Counter(
        value.get("o:label") or value.get("@id")
        for item in get_all_items()
        for value in item.get("dcterms:subject", [])
    )
    values = "\n".join(label for label, _ in subjects.most_common())

    url = f"{OMEKA_API_URL}/faceted_browse_categories"
    categories = requests.get(url, params=AUTH, timeout=60).json()
    for category in categories:
        facets = category["o-module-faceted_browse:facet"]
        for facet in facets:
            data = facet["o:data"]  # an empty list for the full-text facet
            if isinstance(data, dict) and data.get("property_id") == 3:  # subject
                data["values"] = values
        # PATCH only changes the facets, the rest of the category stays the same
        response = requests.patch(
            f"{url}/{category['o:id']}",
            params=AUTH,
            json={"o-module-faceted_browse:facet": facets},
            timeout=60,
        )
        response.raise_for_status()
    return len(subjects)
