"""Check the UAT subjects of the final files (data/final/*.json).

Errors (exit code 1):
  - a subject without "uri" or "label"
  - a URI that is not in the UAT
  - a label that is not the exact UAT label of its URI (capital letters, plurals, US spelling)
  - a deprecated term that has a replacement in the UAT
  - the same URI with different labels (in one source or between the sources)
  - a category (item set) without "uri" or "label", not in the UAT, or with a wrong label
Warnings (exit code 0):
  - a deprecated term without replacement (it has a "review" note)
  - a general term used together with a more specific one ("Solar system" + "Neptune"),
    except when the general term is also a category of the resource (kept on purpose)

src/main.py runs it before loading into Omeka (errors stop the ETL). It can also be run alone:

    uv run scripts/check_uat.py
"""

import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).parent.parent
UAT_FILE = ROOT / "data/uat/UAT_list.json"
UAT_DEPRECATED_FILE = ROOT / "data/uat/UAT_deprecated.json"
FINAL_FILES = {
    "apod": ROOT / "data/final/apod.json",
    "nasa_science": ROOT / "data/final/nasa_science.json",
    "youtube": ROOT / "data/final/youtube.json",
}


def read(path: Path) -> list[dict]:
    with open(path, encoding="utf-8") as file:
        return json.load(file)


def all_broader(uri: str, broader: dict[str, set[str]]) -> set[str]:
    """Return all the more general terms of a term (parents, grandparents...)."""
    found: set[str] = set()
    to_visit = list(broader[uri])
    while to_visit:
        parent = to_visit.pop()
        if parent not in found:
            found.add(parent)
            to_visit.extend(broader[parent])
    return found


def check() -> int:
    """Print the problems and return the number of errors."""
    labels: dict[str, str] = {}
    broader: dict[str, set[str]] = defaultdict(set)
    for concept in read(UAT_FILE):
        labels[concept["uri"]] = concept["name"]
        broader[concept["uri"]] = {b["uri"] for b in concept.get("broader") or []}
    deprecated = {term["uri"]: term for term in read(UAT_DEPRECATED_FILE)}

    errors: list[str] = []
    warnings: list[str] = []
    labels_used: dict[str, set[str]] = defaultdict(set)
    for source, path in FINAL_FILES.items():
        resources = read(path)
        subjects = sum(len(resource["subjects"]) for resource in resources)
        empty = sum(1 for resource in resources if not resource["subjects"])
        no_category = sum(1 for resource in resources if not resource["categories"])
        print(
            f"  {source}: {len(resources)} resources, {subjects} subjects, "
            f"{empty} without subject, {no_category} without category"
        )
        for resource in resources:
            where = f"{source} {resource['identifier']}"
            uris = set()
            for subject in resource["subjects"]:
                uri, label = subject.get("uri"), subject.get("label")
                if not uri or not label:
                    errors.append(f"{where}: subject without uri or label: {subject}")
                    continue
                uris.add(uri)
                labels_used[uri].add(label)
                if uri not in labels:
                    errors.append(f"{where}: URI not in the UAT: {uri}")
                elif label != labels[uri]:
                    errors.append(
                        f"{where}: label '{label}' is not the UAT label '{labels[uri]}'"
                    )
                if uri in deprecated:
                    new = deprecated[uri]["replaced_by"]
                    if new:
                        errors.append(
                            f"{where}: '{label}' is deprecated, use '{new['label']}' ({new['uri']})"
                        )
                    else:
                        warnings.append(
                            f"{where}: '{label}' is deprecated, without replacement (to review)"
                        )
            categories = set()
            for category in resource["categories"]:
                uri, label = category.get("uri"), category.get("label")
                if not uri or not label:
                    errors.append(f"{where}: category without uri or label: {category}")
                elif uri not in labels or label != labels[uri]:
                    errors.append(
                        f"{where}: category '{label}' ({uri}) is not a UAT term"
                    )
                else:
                    categories.add(uri)
            for uri in uris:
                for general in (all_broader(uri, broader) & uris) - categories:
                    warnings.append(
                        f"{where}: '{labels[general]}' is more general than '{labels[uri]}'"
                    )

    for uri, used in labels_used.items():
        if len(used) > 1:
            errors.append(f"{uri} has different labels: {sorted(used)}")

    for title, problems in (("Errors", errors), ("Warnings", warnings)):
        print(f"  {title}: {len(problems)}")
        for problem in problems:
            print(f"    - {problem}")
    return len(errors)


if __name__ == "__main__":
    sys.exit(1 if check() else 0)
