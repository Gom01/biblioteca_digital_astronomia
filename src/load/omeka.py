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

# Omeka ids, found in the admin. Each class has its own template and collection.
CLASS_IDS = {"dctype:StillImage": 33, "dctype:MovingImage": 34, "dctype:Text": 31}
TEMPLATE_IDS = {"dctype:StillImage": 2, "dctype:MovingImage": 3, "dctype:Text": 4}
ITEM_SET_IDS = {"dctype:StillImage": 1, "dctype:MovingImage": 2, "dctype:Text": 3}
SUBJECT_ID = 3  # Omeka id of the dcterms:subject property


def text(property_id: int, value: str) -> dict:
    """Return a text value for Omeka."""
    return {"type": "literal", "property_id": property_id, "@value": value}


def link(property_id: int, url: str, label: str = "") -> dict:
    """Return a link value for Omeka (URL and label)."""
    return {"type": "uri", "property_id": property_id, "@id": url, "o:label": label}


def to_omeka_item(resource: dict) -> dict:
    """Turn a resource of the final format into an Omeka item."""
    media_url = resource["media"]["url"]
    return {
        "o:resource_class": {"o:id": CLASS_IDS[resource["class"]]},
        "o:resource_template": {"o:id": TEMPLATE_IDS[resource["class"]]},
        "o:item_set": [{"o:id": ITEM_SET_IDS[resource["class"]]}],
        # The numbers are the Omeka ids of the properties
        "dcterms:title": [text(1, resource["title"])],
        "dcterms:creator": [text(2, resource["creator"])],
        "dcterms:subject": [
            link(SUBJECT_ID, subject["uri"], subject["label"])
            for subject in resource["subjects"]
        ],
        "dcterms:description": [text(4, resource["description"])],
        "dcterms:date": [text(7, resource["date"])],
        "dcterms:identifier": [text(10, resource["identifier"])],
        "dcterms:source": [link(11, resource["source"])],
        "dcterms:language": [text(12, resource["language"])],
        "dcterms:rights": [text(15, resource["rights"])],
        "bibo:content": [text(91, resource["content"])],  # full text of the articles
        # The "youtube" ingester reads "o:source", the "url" one downloads "ingest_url"
        "o:media": [
            {
                "o:ingester": resource["media"]["ingester"],
                "o:source": media_url,
                "ingest_url": media_url,
            }
        ],
    }


def get_all_items() -> list[dict]:
    """Return all the items of Omeka."""
    params = {**AUTH, "per_page": "10000"}
    response = requests.get(f"{OMEKA_API_URL}/items", params=params, timeout=120)
    response.raise_for_status()
    return response.json()


def add_to_omeka(filename: str) -> int:
    """Add the resources of a final file that are not in Omeka yet (nothing is deleted)."""
    identifiers = {
        value["@value"]
        for item in get_all_items()
        for value in item.get("dcterms:identifier", [])
    }
    added = 0
    for resource in read_json(filename):
        if resource["identifier"] in identifiers:
            continue
        response = requests.post(
            f"{OMEKA_API_URL}/items",
            params=AUTH,
            json=to_omeka_item(resource),
            timeout=120,
        )
        response.raise_for_status()
        added += 1
    return added


def update_subject_filter() -> int:
    """Put all the subjects used in Omeka in the "Subject" filter of the Search page."""
    # Most used subjects first. Items added by hand in Omeka are counted too.
    subjects = Counter(
        value.get("o:label") or value.get("@id")
        for item in get_all_items()
        for value in item.get("dcterms:subject", [])
    )
    subject_list = "\n".join(label for label, _ in subjects.most_common())

    url = f"{OMEKA_API_URL}/faceted_browse_categories"
    for category in requests.get(url, params=AUTH, timeout=60).json():
        filters = category["o-module-faceted_browse:facet"]
        for search_filter in filters:
            data = search_filter["o:data"]  # an empty list for the text search box
            if isinstance(data, dict) and data.get("property_id") == SUBJECT_ID:
                data["values"] = subject_list
        # We only send the filters, the rest of the page does not change
        response = requests.patch(
            f"{url}/{category['o:id']}",
            params=AUTH,
            json={"o-module-faceted_browse:facet": filters},
            timeout=60,
        )
        response.raise_for_status()
    return len(subjects)
