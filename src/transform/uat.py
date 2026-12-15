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
    "apex",  # mostly "reaching their apex" (the peak), not the solar apex
}

# Note added to a deprecated term that has no replacement, so that someone checks it
REVIEW_NOTE = "Deprecated in the UAT, without a replacement"

UAT = "http://astrothesaurus.org/uat/"
# Closed list of broad UAT terms used as thematic categories (one Omeka item set each).
# A resource is in a category if one of its subjects is the category or a narrower term of it.
# "also" adds another UAT branch: in the UAT, "Solar physics" is not under "The Sun".
CATEGORIES: list[dict] = [
    {"label": "The Sun", "uri": UAT + "1693", "also": [UAT + "1476"]},
    {"label": "Solar system planets", "uri": UAT + "1260"},
    {"label": "Natural satellites (Solar system)", "uri": UAT + "1089"},
    {"label": "Small Solar System bodies", "uri": UAT + "1469"},
    {"label": "Meteoroids", "uri": UAT + "1040"},
    {"label": "Planetary atmospheres", "uri": UAT + "1244"},
    {"label": "Exoplanet astronomy", "uri": UAT + "486"},
    {"label": "Stellar astronomy", "uri": UAT + "1583"},
    {"label": "Interstellar medium", "uri": UAT + "847"},
    {"label": "Galactic and extragalactic astronomy", "uri": UAT + "563"},
    {"label": "Cosmology", "uri": UAT + "343"},
    {"label": "High energy astrophysics", "uri": UAT + "739"},
    {"label": "Astronomical instrumentation", "uri": UAT + "799"},
    {"label": "Astronomical techniques", "uri": UAT + "1684"},
]


def read_uat(filename: str, deprecated_filename: str) -> dict[str, dict]:
    """Read the UAT file and return every name of every term, longest names first.

    A deprecated term is replaced by the term to use instead (see scripts/build_uat_deprecated.py),
    or is kept with a "review" note if the UAT gives no replacement.
    """
    deprecated = {term["uri"]: term for term in read_json(deprecated_filename)}
    terms = {}
    for concept in read_json(filename):
        # Keeping one {label, uri}
        term = {"label": concept["name"], "uri": concept["uri"]}
        if concept["uri"] in deprecated:
            replaced_by = deprecated[concept["uri"]]["replaced_by"]
            term = dict(replaced_by) if replaced_by else {**term, "review": REVIEW_NOTE}
        names = [concept["name"]] + (concept.get("altNames") or [])
        # Attributing the same term to all its names and synonymes
        for name in names:
            if name.lower() in STOPLIST:
                continue
            # Abbreviations like "AGN" or "dE" keep their capital letters, so that
            words = re.split(r"[\s-]", name)
            is_abbreviation = any(c.isupper() for word in words for c in word[1:])
            terms[name if is_abbreviation else name.lower()] = term
    return dict(sorted(terms.items(), key=lambda item: len(item[0]), reverse=True))


def find_uat_subjects(
    title: str, description: str, terms: dict[str, dict]
) -> list[dict]:
    """Find the UAT terms written in the title, then in the description."""
    found: list[dict] = []
    for text in (title, description):
        lower_text = text.lower()
        for name, term in terms.items():
            if len(found) == MAX_TERMS:
                return found
            # Abbreviations are searched with their capital letters
            text_to_search = text if name != name.lower() else lower_text
            # \b = whole word only
            is_written = name in text_to_search and re.search(
                rf"\b{re.escape(name)}\b", text_to_search
            )
            if is_written and term not in found:
                found.append(term)
    return found


def read_uat_broader(filename: str) -> dict[str, set[str]]:
    """Return all the broader terms (parents, grandparents...) of every UAT term (URIs)."""
    parents = {
        concept["uri"]: [term["uri"] for term in concept.get("broader") or []]
        for concept in read_json(filename)
    }
    broader = {}
    for uri, uri_parents in parents.items():
        found: set[str] = set()
        to_visit = list(uri_parents)
        while to_visit:
            parent = to_visit.pop()
            if parent not in found:
                found.add(parent)
                to_visit.extend(parents.get(parent, []))
        broader[uri] = found
    return broader


def is_category(uri: str) -> bool:
    """Say if a UAT term is one of the categories (or in the "also" of one)."""
    return any(uri in (c["uri"], *c.get("also", [])) for c in CATEGORIES)


def keep_specific(subjects: list[dict], broader: dict[str, set[str]]) -> list[dict]:
    """Remove the subjects that are broader than another subject ("Solar system" + "Neptune").

    The subjects that are also categories are kept, so that no resource loses them.
    """
    more_general = set().union(*(broader.get(s["uri"], set()) for s in subjects))
    return [
        s for s in subjects if s["uri"] not in more_general or is_category(s["uri"])
    ]


def find_categories(subjects: list[dict], broader: dict[str, set[str]]) -> list[dict]:
    """Return the categories ({label, uri}) of the subjects or of their broader terms."""
    family = set()
    for subject in subjects:
        family |= {subject["uri"]} | broader.get(subject["uri"], set())
    return [
        {"label": category["label"], "uri": category["uri"]}
        for category in CATEGORIES
        if family & {category["uri"], *category.get("also", [])}
    ]
