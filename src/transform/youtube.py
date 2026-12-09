from transform.uat import find_uat_subjects
from utils import read_json, write_json

WATCH_URL = "https://www.youtube.com/watch?v="
RIGHTS = "Standard YouTube License – Credit: NASA"


def is_valid(video: dict) -> bool:
    """Keep only public videos that are finished and can be played on another site."""
    if video["snippet"].get("liveBroadcastContent") in ("live", "upcoming"):
        return False
    status = video.get("status", {})
    return status.get("privacyStatus") == "public" and status.get("embeddable", True)


def to_intermediate(video: dict) -> dict:
    """Keep the useful fields of a raw YouTube video."""
    snippet = video["snippet"]
    stats = video.get("statistics", {})
    live_date = video.get("liveStreamingDetails", {}).get("actualStartTime")
    comments = stats.get("commentCount")
    url = WATCH_URL + video["id"]
    return {
        "identifier": "youtube-" + video["id"],
        "class": "dctype:MovingImage",
        "title": snippet["title"],
        "description": snippet.get("description", ""),
        "date_issued": snippet["publishedAt"][:10],
        "date_created": live_date[:10] if live_date else None,  # for past live streams
        "creator": snippet.get("channelTitle", ""),
        "publisher": snippet.get("channelTitle", "") + " (YouTube)",
        "rights": RIGHTS,
        "language": snippet.get("defaultLanguage")
        or snippet.get("defaultAudioLanguage")
        or "en",
        "extent": video.get("contentDetails", {}).get(
            "duration", ""
        ),  # e.g. PT1H36M46S
        "format": "Video (YouTube)",
        "views": int(stats.get("viewCount", 0)),
        "likes": int(stats.get("likeCount", 0)),
        "comments": int(comments) if comments else None,
        "topics": video.get("topicDetails", {}).get("topicCategories", []),
        "source": url,
        "subjects": [],
        "media": {"ingester": "youtube", "url": url},
    }


def to_final(video: dict, uat_terms: dict[str, dict]) -> dict:
    """Put a video in the final format shared by the 3 sources."""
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


def transform_youtube(
    raw_file: str, intermediate_file: str, final_file: str, uat_terms: dict[str, dict]
) -> list[dict]:
    """Clean the raw videos, then put them in the final format (both steps are saved)."""
    videos = [
        to_intermediate(video) for video in read_json(raw_file) if is_valid(video)
    ]
    write_json(videos, intermediate_file)
    final = [to_final(video, uat_terms) for video in videos]
    write_json(final, final_file)
    return final
