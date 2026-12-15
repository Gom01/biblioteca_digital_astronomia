import os
from collections import Counter

import requests
from dotenv import load_dotenv

from transform.uat import CATEGORIES
from utils import read_json

load_dotenv()

OMEKA_API_URL = os.getenv("OMEKA_API_URL", "http://localhost:8080/api")
AUTH = {
    "key_identity": os.getenv("OMEKA_API_ID", ""),
    "key_credential": os.getenv("OMEKA_API_KEY", ""),
}

# Omeka ids for the API
CLASS_IDS = {"dctype:StillImage": 33, "dctype:MovingImage": 34, "dctype:Text": 31}
TEMPLATE_IDS = {"dctype:StillImage": 2, "dctype:MovingImage": 3, "dctype:Text": 4}
ITEM_SET_IDS = {"dctype:StillImage": 1, "dctype:MovingImage": 2, "dctype:Text": 3}
SUBJECT_ID = 3
CATEGORY_FACET = "Category (UAT)"  # name of the category filter of the Search page


def text(property_id: int, value: str) -> dict:
    """Return a text value for Omeka."""
    return {"type": "literal", "property_id": property_id, "@value": value}


def link(property_id: int, url: str, label: str = "") -> dict:
    """Return a link value for Omeka (URL and label)."""
    return {"type": "uri", "property_id": property_id, "@id": url, "o:label": label}


def to_omeka_item(resource: dict, category_ids: dict[str, int]) -> dict:
    """Turn a resource of the final format into an Omeka item.

    The item is in the item set of its type and in the item sets of its categories.
    """
    media_url = resource["media"]["url"]
    item_sets = [ITEM_SET_IDS[resource["class"]]] + [
        category_ids[category["uri"]] for category in resource["categories"]
    ]
    return {
        "o:resource_class": {"o:id": CLASS_IDS[resource["class"]]},
        "o:resource_template": {"o:id": TEMPLATE_IDS[resource["class"]]},
        "o:item_set": [{"o:id": item_set_id} for item_set_id in item_sets],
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
        "o:media": [
            {
                "o:ingester": resource["media"]["ingester"],
                "o:source": media_url,
                "ingest_url": media_url,
            }
        ],
    }


def get_all(resource_type: str) -> list[dict]:
    """Return all the resources of a type of Omeka ("items", "item_sets"...)."""
    params = {**AUTH, "per_page": "10000"}
    url = f"{OMEKA_API_URL}/{resource_type}"
    response = requests.get(url, params=params, timeout=120)
    response.raise_for_status()
    return response.json()


def create_category_item_sets() -> dict[str, int]:
    """Return the item set id of every category (UAT URI -> id), creating the missing ones.

    An item set is found by its dcterms:subject, the URI of its UAT category.
    """
    ids = {
        value.get("@id"): item_set["o:id"]
        for item_set in get_all("item_sets")
        for value in item_set.get("dcterms:subject", [])
    }
    for category in CATEGORIES:
        if category["uri"] in ids:
            continue
        item_set = {
            "o:is_public": True,
            "dcterms:title": [text(1, category["label"])],
            "dcterms:subject": [link(SUBJECT_ID, category["uri"], category["label"])],
        }
        response = requests.post(
            f"{OMEKA_API_URL}/item_sets", params=AUTH, json=item_set, timeout=60
        )
        response.raise_for_status()
        ids[category["uri"]] = response.json()["o:id"]
    return {category["uri"]: ids[category["uri"]] for category in CATEGORIES}


def add_to_omeka(filename: str, category_ids: dict[str, int]) -> tuple[int, int]:
    """Add the resources of a final file that are not in Omeka yet (nothing is deleted).

    For the resources already in Omeka, only their category item sets are updated.
    Return the number of added items and of updated items.
    """
    items = {
        value["@value"]: item
        for item in get_all("items")
        for value in item.get("dcterms:identifier", [])
    }
    all_categories = set(category_ids.values())
    added = updated = 0
    for resource in read_json(filename):
        item = items.get(resource["identifier"])
        if item is None:
            response = requests.post(
                f"{OMEKA_API_URL}/items",
                params=AUTH,
                json=to_omeka_item(resource, category_ids),
                timeout=120,
            )
            response.raise_for_status()
            added += 1
            continue
        # The other item sets of the item (its type...) do not change
        current = {item_set["o:id"] for item_set in item.get("o:item_set", [])}
        categories = {category_ids[c["uri"]] for c in resource["categories"]}
        wanted = (current - all_categories) | categories
        if wanted != current:
            # PATCH only changes the fields that are sent: the values stay the same
            response = requests.patch(
                f"{OMEKA_API_URL}/items/{item['o:id']}",
                params=AUTH,
                json={"o:item_set": [{"o:id": i} for i in sorted(wanted)]},
                timeout=120,
            )
            response.raise_for_status()
            updated += 1
    return added, updated


def update_subject() -> int:
    """Put all the subjects used in Omeka in the "Subject" filter of the Search page."""
    # Counting every subject used in Omeka, to put them in the filter of the Search page
    subjects = Counter(
        value.get("o:label") or value.get("@id")
        for item in get_all("items")
        for value in item.get("dcterms:subject", [])
    )
    # The subjects are sorted by frequency, so that the most used ones are at the top of the filter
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


def update_category_filter(category_ids: dict[str, int]) -> None:
    """Put the category item sets in the "Category" filter of the Search page (added if missing)."""
    data = {
        "select_type": "multiple_list",
        "truncate_item_sets": "",
        "item_set_ids": list(category_ids.values()),
    }
    url = f"{OMEKA_API_URL}/faceted_browse_categories"
    for page in requests.get(url, params=AUTH, timeout=60).json():
        filters = page["o-module-faceted_browse:facet"]
        names = [search_filter["o:name"] for search_filter in filters]
        if CATEGORY_FACET in names:
            filters[names.index(CATEGORY_FACET)]["o:data"] = data
        else:
            # A filter without "o:id" is created, it goes after the "Collection" filter
            position = names.index("Collection") + 1 if "Collection" in names else 0
            new_filter = {
                "o:name": CATEGORY_FACET,
                "o-module-faceted_browse:type": "item_set",
                "o:data": data,
            }
            filters.insert(position, new_filter)
        # All the filters are sent: the ones that are not sent are deleted
        response = requests.patch(
            f"{url}/{page['o:id']}",
            params=AUTH,
            json={"o-module-faceted_browse:facet": filters},
            timeout=60,
        )
        response.raise_for_status()
