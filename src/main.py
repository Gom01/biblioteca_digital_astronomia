import subprocess
import sys

from extract.apod import extract_apod
from extract.nasa_science import extract_nasa_science
from extract.youtube import extract_youtube
from load.omeka import (
    add_to_omeka,
    create_category_item_sets,
    update_category_filter,
    update_subject,
)
from transform.apod import transform_apod
from transform.nasa_science import transform_nasa_science
from transform.uat import read_uat, read_uat_broader
from transform.youtube import transform_youtube

# All the files of the project
YOUTUBE_RAW = "data/raw/youtube.json"
YOUTUBE_INTERMEDIATE = "data/intermediate/youtube.json"
YOUTUBE_FINAL = "data/final/youtube.json"
NASA_SCIENCE_RAW = "data/raw/nasa_science.json"
NASA_SCIENCE_INTERMEDIATE = "data/intermediate/nasa_science.json"
NASA_SCIENCE_FINAL = "data/final/nasa_science.json"
APOD_RAW = "data/raw/apod.json"
APOD_INTERMEDIATE = "data/intermediate/apod.json"
APOD_FINAL = "data/final/apod.json"
UAT_FILE = "data/uat/UAT_list.json"
UAT_DEPRECATED_FILE = "data/uat/UAT_deprecated.json"
UAT_CHECK_SCRIPT = "scripts/check_uat.py"

if __name__ == "__main__":
    print("Extracting data...")
    try:
        print(f"  {len(extract_youtube(50, YOUTUBE_RAW))} videos downloaded")
    except RuntimeError as error:
        print(f"  YouTube skipped: {error}")
    print(f"  {len(extract_nasa_science(300, NASA_SCIENCE_RAW))} articles downloaded")
    print(f"  {len(extract_apod(100, APOD_RAW))} APOD posts downloaded")

    print("Transforming data...")
    # Reading UAT terms (term : {label, uri}) and their broader terms (uri : {uris})
    uat_terms = read_uat(UAT_FILE, UAT_DEPRECATED_FILE)
    uat_broader = read_uat_broader(UAT_FILE)
    videos = transform_youtube(
        YOUTUBE_RAW, YOUTUBE_INTERMEDIATE, YOUTUBE_FINAL, uat_terms, uat_broader
    )
    print(f"  {len(videos)} videos kept")
    articles = transform_nasa_science(
        NASA_SCIENCE_RAW,
        NASA_SCIENCE_INTERMEDIATE,
        NASA_SCIENCE_FINAL,
        uat_terms,
        uat_broader,
    )
    print(f"  {len(articles)} articles kept")
    images = transform_apod(
        APOD_RAW, APOD_INTERMEDIATE, APOD_FINAL, uat_terms, uat_broader
    )
    print(f"  {len(images)} APOD images kept")

    # Errors in the subjects stop the ETL before Omeka, warnings are only printed
    # flush: so that our messages are printed before the ones of the check script
    print("Checking the UAT subjects...", flush=True)
    if subprocess.run([sys.executable, UAT_CHECK_SCRIPT], check=False).returncode:
        sys.exit("The UAT check found errors: nothing was loaded into Omeka.")

    print("Loading data...")
    category_ids = create_category_item_sets()
    print(f"  {len(category_ids)} category item sets in Omeka")
    for name, final_file in (
        ("videos", YOUTUBE_FINAL),
        ("articles", NASA_SCIENCE_FINAL),
        ("images", APOD_FINAL),
    ):
        added, updated = add_to_omeka(final_file, category_ids)
        print(f"  {added} new {name} added, {updated} with new categories")
    print(f"  {update_subject()} subjects in the Search page")
    update_category_filter(category_ids)
    print("Done.")
