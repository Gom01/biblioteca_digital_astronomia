from extract.apod import extract_apod
from extract.nasa_science import extract_nasa_science
from extract.youtube import extract_youtube
from load.omeka import add_to_omeka, update_subject_filter
from transform.apod import transform_apod
from transform.nasa_science import transform_nasa_science
from transform.uat import read_uat_terms
from transform.youtube import transform_youtube

# All the files of the project (run this script from the project folder)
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
    print("1. Extract")
    try:
        print(f"  {len(extract_youtube(50, YOUTUBE_RAW))} videos downloaded")
    except RuntimeError as error:
        # Without a YouTube key we keep the videos already in data/raw
        print(f"  YouTube skipped: {error}")
    print(f"  {len(extract_nasa_science(300, NASA_SCIENCE_RAW))} articles downloaded")
    print(f"  {len(extract_apod(100, APOD_RAW))} APOD posts downloaded")

    print("2. Transform")
    uat_terms = read_uat_terms(UAT_FILE)
    videos = transform_youtube(
        YOUTUBE_RAW, YOUTUBE_INTERMEDIATE, YOUTUBE_FINAL, uat_terms
    )
    print(f"  {len(videos)} videos kept")
    articles = transform_nasa_science(
        NASA_SCIENCE_RAW, NASA_SCIENCE_INTERMEDIATE, NASA_SCIENCE_FINAL, uat_terms
    )
    print(f"  {len(articles)} articles kept")
    images = transform_apod(APOD_RAW, APOD_INTERMEDIATE, APOD_FINAL, uat_terms)
    print(f"  {len(images)} APOD images kept")

    print("3. Load (only the new resources)")
    print(f"  {add_to_omeka(YOUTUBE_FINAL)} new videos added to Omeka")
    print(f"  {add_to_omeka(NASA_SCIENCE_FINAL)} new articles added to Omeka")
    print(f"  {add_to_omeka(APOD_FINAL)} new images added to Omeka")
    print(f"  {update_subject_filter()} subjects in the Search page")
