import re

from utils import read_json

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


def read_uat_terms(filename: str) -> dict[str, dict]:
    """Return a dictionary "name -> UAT term", longest names first."""
    terms = {}
    for concept in read_json(filename):
        term = {"label": concept["name"], "uri": concept["uri"]}
        names = [concept["name"]] + (concept.get("altNames") or [])
        for name in names:
            if name.lower() in STOPLIST:
                continue
            # Abbreviations ("dE", "DO stars", "AGN") keep their case: an uppercase
            # letter inside a word ("Near-Earth" is two words). Others go lowercase.
            words = re.split(r"[\s-]", name)
            is_abbreviation = any(c.isupper() for word in words for c in word[1:])
            terms[name if is_abbreviation else name.lower()] = term
    return dict(sorted(terms.items(), key=lambda item: len(item[0]), reverse=True))


def find_uat_subjects(
    title: str, description: str, terms: dict[str, dict]
) -> list[dict]:
    """Return the UAT terms (MAX_TERMS max) of the title first, then of the description."""
    found: list[dict] = []
    # The title is searched first so that its terms are never cut by MAX_TERMS
    for text in (title, description):
        lower_text = text.lower()
        for name, term in terms.items():
            if len(found) == MAX_TERMS:
                return found
            # Names stored with uppercase letters are abbreviations: search them as written
            text_to_search = text if name != name.lower() else lower_text
            is_written = name in text_to_search and re.search(
                rf"\b{re.escape(name)}\b", text_to_search
            )
            if is_written and term not in found:
                found.append(term)
    return found
