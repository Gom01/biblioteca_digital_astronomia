import os

import requests
from dotenv import load_dotenv

from utils import write_json

load_dotenv()

YT_API_KEY = os.getenv("YT_API_KEY", "")
YT_API_URL = "https://www.googleapis.com/youtube/v3"
NASA_CHANNEL_ID = "UCLA_DiR1FfKNvjuUpBHmylQ"
# The "uploads" playlist of a channel has the same id, with "UU" instead of "UC"
UPLOADS_PLAYLIST = "UU" + NASA_CHANNEL_ID[2:]
VIDEO_PARTS = (
    "id,snippet,contentDetails,status,statistics,topicDetails,"
    "player,recordingDetails,localizations,liveStreamingDetails,"
    "paidProductPlacementDetails"
)


def get_video_ids(count: int) -> list[str]:
    """Return the ids of the last videos of the NASA channel."""
    params: dict[str, str | int] = {
        "part": "contentDetails",
        "playlistId": UPLOADS_PLAYLIST,
        "maxResults": count,
        "key": YT_API_KEY,
    }
    response = requests.get(f"{YT_API_URL}/playlistItems", params=params, timeout=30)
    response.raise_for_status()
    return [item["contentDetails"]["videoId"] for item in response.json()["items"]]


def get_videos(video_ids: list[str]) -> list[dict]:
    """Return everything YouTube knows about these videos."""
    params = {"part": VIDEO_PARTS, "id": ",".join(video_ids), "key": YT_API_KEY}
    response = requests.get(f"{YT_API_URL}/videos", params=params, timeout=30)
    response.raise_for_status()
    return response.json()["items"]


def extract_youtube(count: int, filename: str) -> list[dict]:
    """Download the last NASA videos (50 max) and save them as they are."""
    if not YT_API_KEY:
        raise RuntimeError("YT_API_KEY is missing in the .env file")
    if count > 50:
        raise ValueError("YouTube gives 50 videos max in one request")

    videos = get_videos(get_video_ids(count))
    write_json(videos, filename)
    return videos
