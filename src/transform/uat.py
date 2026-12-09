import re

from utils import load_json

MAX_TERMS = 6

# Generic UAT terms ignored because they are not useful for classification
STOPLIST = {
    "star",
    "stars",
    "galaxy",
    "galaxies",
    "planet",
    "planets",
    "gravity",
    "clouds",
    "astronomers",
    "telescopes",
    "classification",
    "horizon",
    "twilight",
    "jets",
    "lenses",
    "orbits",
    "titan",
    "of stars",
}


def load_uat(filename: str) -> dict[str, dict]:
    """Return a dictionary "name -> UAT term", longest names first."""
    terms = {}
    for concept in load_json(filename):
        term = {"label": concept["name"], "uri": concept["uri"]}
        names = [concept["name"]] + (concept.get("altNames") or [])
        for name in names:
            if name.lower() not in STOPLIST:
                terms[name.lower()] = term
    return dict(sorted(terms.items(), key=lambda item: len(item[0]), reverse=True))


def find_uat(title: str, description: str, terms: dict[str, dict]) -> list[dict]:
    """Return the UAT terms (MAX_TERMS max) written in the title or the description."""
    text = f"{title} {description}".lower()
    found = []
    for name, term in terms.items():
        is_written = name in text and re.search(rf"\b{re.escape(name)}\b", text)
        if is_written and term not in found:
            found.append(term)
        if len(found) == MAX_TERMS:
            break
    return found
