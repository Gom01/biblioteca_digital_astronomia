"""Make data/uat/UAT_deprecated.json: the deprecated UAT concepts and the concept to use instead.

UAT_list.json has the deprecated concepts too, but without saying that they are deprecated.
Only UAT.rdf says it (owl:deprecated) and gives the new concept (a changeNote "Use instead").
Run it again only when UAT_list.json is updated to a new UAT version:

    uv run scripts/build_uat_deprecated.py
"""

import json
import xml.etree.ElementTree as ET
from pathlib import Path

import requests

UAT_VERSION = "v6.0.0"  # same version as data/uat/UAT_list.json
RDF_URL = f"https://raw.githubusercontent.com/astrothesaurus/UAT/{UAT_VERSION}/UAT.rdf"
OUTPUT = Path(__file__).parent.parent / "data/uat/UAT_deprecated.json"

RDF = "{http://www.w3.org/1999/02/22-rdf-syntax-ns#}"
SKOS = "{http://www.w3.org/2004/02/skos/core#}"
RDFS = "{http://www.w3.org/2000/01/rdf-schema#}"
OWL = "{http://www.w3.org/2002/07/owl#}"
DCTERMS = "{http://purl.org/dc/terms/}"
LANG = "{http://www.w3.org/XML/1998/namespace}lang"


def main() -> None:
    response = requests.get(RDF_URL, timeout=120)
    response.raise_for_status()
    root = ET.fromstring(response.content)

    labels: dict[str, str] = {}
    deprecated: set[str] = set()
    notes: dict[str, list[str]] = {}  # concept -> ids of its change notes
    note_text: dict[str, dict[str, str]] = {}  # change note id -> {tag: text}
    for block in root:
        uri, node = block.get(f"{RDF}about"), block.get(f"{RDF}nodeID")
        for child in block:
            if node:
                note_text.setdefault(node, {})[child.tag] = child.text or ""
            elif not uri:
                continue
            elif child.tag == f"{SKOS}prefLabel" and child.get(LANG) == "en":
                labels[uri] = child.text or ""
            elif child.tag == f"{RDFS}label":  # deprecated concepts have no prefLabel
                labels.setdefault(uri, child.text or "")
            elif child.tag == f"{OWL}deprecated" and child.text == "true":
                deprecated.add(uri)
            elif child.tag == f"{SKOS}changeNote" and child.get(f"{RDF}nodeID"):
                notes.setdefault(uri, []).append(child.get(f"{RDF}nodeID", ""))

    def use_instead(uri: str) -> str | None:
        for note in notes.get(uri, []):
            text = note_text.get(note, {})
            if text.get(f"{DCTERMS}title", "").lower().startswith("use instead"):
                return text.get(f"{RDFS}comment", "").strip() or None
        return None

    result = []
    for uri in sorted(deprecated, key=lambda u: int(u.rsplit("/", 1)[1])):
        new = use_instead(uri)
        seen = {uri}
        # The new concept can be deprecated too
        while new in deprecated and new not in seen:
            seen.add(new)
            new = use_instead(new)
        replaced_by = None
        if new is not None and new in labels and new not in deprecated:
            replaced_by = {"label": labels[new], "uri": new}
        result.append({"label": labels[uri], "uri": uri, "replaced_by": replaced_by})

    OUTPUT.write_text(
        json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    without = sum(1 for term in result if term["replaced_by"] is None)
    print(
        f"{len(result)} deprecated concepts ({without} without a replacement) -> {OUTPUT}"
    )


if __name__ == "__main__":
    main()
