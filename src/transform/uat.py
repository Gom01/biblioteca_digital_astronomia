import re

from utils import read_json

MAX_TERMS = 6  # max number of subjects for one resource

# UAT words that are too common to say what a resource is about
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


def read_uat_terms(filename: str) -> dict[str, dict]:
    """Read the UAT file and return every name of every term, longest names first."""
    terms = {}
    for concept in read_json(filename):
        term = {"label": concept["name"], "uri": concept["uri"]}
        names = [concept["name"]] + (concept.get("altNames") or [])
        for name in names:
            if name.lower() in STOPLIST:
                continue
            # Abbreviations like "AGN" or "dE" keep their capital letters, so that
            # "dE" (a galaxy type) does not match the word "de". The others go lowercase.
            words = re.split(r"[\s-]", name)
            is_abbreviation = any(c.isupper() for word in words for c in word[1:])
            terms[name if is_abbreviation else name.lower()] = term
    return dict(sorted(terms.items(), key=lambda item: len(item[0]), reverse=True))


def find_uat_subjects(
    title: str, description: str, terms: dict[str, dict]
) -> list[dict]:
    """Find the UAT terms written in the title, then in the description (6 max)."""
    found: list[dict] = []
    # We start with the title because its terms are the most important
    for text in (title, description):
        lower_text = text.lower()
        for name, term in terms.items():
            if len(found) == MAX_TERMS:
                return found
            # Abbreviations are searched with their capital letters
            text_to_search = text if name != name.lower() else lower_text
            # \b = whole word only ("Mars" but not "Marshall")
            is_written = name in text_to_search and re.search(
                rf"\b{re.escape(name)}\b", text_to_search
            )
            if is_written and term not in found:
                found.append(term)
    return found
