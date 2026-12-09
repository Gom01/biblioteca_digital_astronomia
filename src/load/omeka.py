import os

import requests
from dotenv import load_dotenv

from utils import load_json

load_dotenv()

OMEKA_API_URL = os.getenv("OMEKA_API_URL", "http://localhost/omeka-s/api")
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


def text(property_id: int, value: str) -> dict:
    """Return an Omeka text value."""
    return {"type": "literal", "property_id": property_id, "@value": value}


def link(property_id: int, url: str, label: str = "") -> dict:
    """Return an Omeka link value (URL + label)."""
    return {"type": "uri", "property_id": property_id, "@id": url, "o:label": label}


def to_omeka(resource: dict) -> dict:
    """Convert one resource of the final format into an Omeka item."""
    return {
        "o:resource_class": {"o:id": CLASS_IDS[resource["class"]]},
        # The numbers are the Omeka ids of the Dublin Core properties
        "dcterms:title": [text(1, resource["title"])],
        "dcterms:creator": [text(2, resource["creator"])],
        "dcterms:subject": [
            link(3, s["uri"], s["label"]) for s in resource["subjects"]
        ],
        "dcterms:description": [text(4, resource["description"])],
        "dcterms:date": [text(7, resource["date"])],
        "dcterms:identifier": [text(10, resource["identifier"])],
        "dcterms:source": [link(11, resource["source"])],
        "dcterms:language": [text(12, resource["language"])],
        "dcterms:rights": [text(15, resource["rights"])],
        # "youtube" reads "o:source", "url" downloads "ingest_url"
        "o:media": [
            {
                "o:ingester": resource["media"]["ingester"],
                "o:source": resource["media"]["url"],
                "ingest_url": resource["media"]["url"],
            }
        ],
    }


def delete_all_items() -> None:
    """Delete every item of Omeka (and its media)."""
    params = {**AUTH, "per_page": "10000"}  # All items at once
    items = requests.get(f"{OMEKA_API_URL}/items", params=params, timeout=60).json()
    for item in items:
        url = f"{OMEKA_API_URL}/items/{item['o:id']}"
        requests.delete(url, params=AUTH, timeout=60).raise_for_status()


def load_to_omeka(filename: str) -> None:
    """Send every resource of a final JSON file to Omeka."""
    for resource in load_json(filename):
        url = f"{OMEKA_API_URL}/items"
        response = requests.post(url, params=AUTH, json=to_omeka(resource), timeout=120)
        response.raise_for_status()