from extract.apod import extract_apod
from extract.nasa_science import extract_nasa_science
from extract.youtube import extract_youtube
from load.omeka import load_to_omeka, update_subject_facet
from transform.apod import transform_apod_final, transform_apod_intermediate
from transform.nasa_science import (
    transform_nasa_science_final,
    transform_nasa_science_intermediate,
)
from transform.uat import read_uat_terms
from transform.youtube import transform_youtube_final, transform_youtube_intermediate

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

if __name__ == "__main__":
    print("Starting extraction...")
    try:
        raw_videos = extract_youtube(50, YOUTUBE_RAW)
        print(f"  {len(raw_videos)} videos saved to {YOUTUBE_RAW}")
    except RuntimeError as error:
        print(f"  YouTube skipped ({error}), using existing {YOUTUBE_RAW}")
    raw_articles = extract_nasa_science(300, NASA_SCIENCE_RAW)
    print(f"  {len(raw_articles)} articles saved to {NASA_SCIENCE_RAW}")
    raw_apod = extract_apod(100, APOD_RAW)
    print(f"  {len(raw_apod)} APOD posts saved to {APOD_RAW}")

    print("Starting transformation...")
    uat_terms = read_uat_terms(UAT_FILE)
    print(f"  {len(uat_terms)} UAT names loaded")
    videos = transform_youtube_intermediate(YOUTUBE_RAW, YOUTUBE_INTERMEDIATE)
    print(f"  {len(videos)} videos saved to {YOUTUBE_INTERMEDIATE}")
    videos_final = transform_youtube_final(
        YOUTUBE_INTERMEDIATE, YOUTUBE_FINAL, uat_terms
    )
    print(f"  {len(videos_final)} videos saved to {YOUTUBE_FINAL}")
    articles = transform_nasa_science_intermediate(
        NASA_SCIENCE_RAW, NASA_SCIENCE_INTERMEDIATE
    )
    print(f"  {len(articles)} articles saved to {NASA_SCIENCE_INTERMEDIATE}")
    articles_final = transform_nasa_science_final(
        NASA_SCIENCE_INTERMEDIATE, NASA_SCIENCE_FINAL, uat_terms
    )
    print(f"  {len(articles_final)} articles saved to {NASA_SCIENCE_FINAL}")
    apod_images = transform_apod_intermediate(APOD_RAW, APOD_INTERMEDIATE)
    print(f"  {len(apod_images)} APOD images saved to {APOD_INTERMEDIATE}")
    apod_final = transform_apod_final(APOD_INTERMEDIATE, APOD_FINAL, uat_terms)
    print(f"  {len(apod_final)} APOD images saved to {APOD_FINAL}")

    print("Starting loading (only the new resources)...")
    print(f"  {load_to_omeka(YOUTUBE_FINAL)} new videos added to Omeka")
    print(f"  {load_to_omeka(NASA_SCIENCE_FINAL)} new articles added to Omeka")
    print(f"  {load_to_omeka(APOD_FINAL)} new APOD images added to Omeka")
    print(f"  {update_subject_facet()} UAT subjects listed in the Search page")
