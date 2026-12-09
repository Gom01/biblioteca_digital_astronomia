from transform.uat import find_uat_subjects
from utils import read_json, write_json

YOUTUBE_WATCH_URL = "https://www.youtube.com/watch?v="
RIGHTS = "Standard YouTube License – Credit: NASA"


def is_publishable(video: dict) -> bool:
    """Return True if the video can be added to the library."""
    snippet = video["snippet"]
    status = video.get("status", {})
    if snippet.get("liveBroadcastContent") in ("live", "upcoming"):
        return False
    if status.get("privacyStatus") != "public":
        return False
    return bool(status.get("embeddable", True))


def to_intermediate(video: dict) -> dict:
    """Convert one raw YouTube video into the intermediate YouTube format."""
    snippet = video["snippet"]
    details = video.get("contentDetails", {})
    statistics = video.get("statistics", {})
    live = video.get("liveStreamingDetails", {})
    url = YOUTUBE_WATCH_URL + video["id"]

    live_date = live.get("actualStartTime")
    comments = statistics.get("commentCount")

    return {
        "identifier": "youtube-" + video["id"],
        "class": "dctype:MovingImage",
        "title": snippet["title"],
        "description": snippet.get("description", ""),
        "date_issued": snippet["publishedAt"][:10],
        "date_created": live_date[:10] if live_date else None,
        "creator": snippet.get("channelTitle", ""),
        "publisher": snippet.get("channelTitle", "") + " (YouTube)",
        "rights": RIGHTS,
        "language": snippet.get("defaultLanguage")
        or snippet.get("defaultAudioLanguage")
        or "en",
        "extent": details.get("duration", ""),  # ISO 8601, e.g. PT1H36M46S
        "format": "Video (YouTube)",
        "views": int(statistics.get("viewCount", 0)),
        "likes": int(statistics.get("likeCount", 0)),
        "comments": int(comments) if comments else None,
        "topics": video.get("topicDetails", {}).get("topicCategories", []),
        "source": url,
        "subjects": [],
        "media": {"ingester": "youtube", "url": url},
    }


def to_final(video: dict, uat_terms: dict[str, dict]) -> dict:
    """Convert one intermediate YouTube video into the final common format."""
    return {
        "identifier": video["identifier"],
        "class": video["class"],
        "title": video["title"],
        "description": video["description"],
        "content": "",
        "date": video["date_created"] or video["date_issued"],
        "creator": video["creator"],
        "rights": video["rights"],
        "language": video["language"].split("-")[0],  # "en-US" -> "en"
        "subjects": find_uat_subjects(video["title"], video["description"], uat_terms),
        "source": video["source"],
        "media": video["media"],
    }


def transform_youtube_intermediate(input_file: str, output_file: str) -> list[dict]:
    """Filter the raw videos, convert them to the intermediate format and save them."""
    videos = [
        to_intermediate(video)
        for video in read_json(input_file)
        if is_publishable(video)
    ]
    write_json(videos, output_file)
    return videos


def transform_youtube_final(
    input_file: str, output_file: str, uat_terms: dict[str, dict]
) -> list[dict]:
    """Convert the intermediate videos to the final common format and save them."""
    videos = [to_final(video, uat_terms) for video in read_json(input_file)]
    write_json(videos, output_file)
    return videos
