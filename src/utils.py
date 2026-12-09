import json
from pathlib import Path


def read_json(filename: str) -> list[dict]:
    """Read a JSON file."""
    with open(filename, encoding="utf-8") as file:
        return json.load(file)


def write_json(data: list[dict], filename: str) -> None:
    """Write data to a JSON file (the folder is created if it does not exist)."""
    Path(filename).parent.mkdir(parents=True, exist_ok=True)
    with open(filename, "w", encoding="utf-8") as file:
        json.dump(data, file, ensure_ascii=False, indent=2)


def small_image(url: str) -> str:
    """Ask the NASA image server for a 1280 px wide image instead of the original."""
    # Some originals are more than 20000 px wide and Omeka runs out of memory with them
    if "dynamicimage" in url:
        return url.split("?")[0] + "?w=1280"
    return url
