# Adaptive Video Streaming Pipeline (HLS)

## Overview

This project implements an adaptive bitrate video streaming pipeline using HTTP Live Streaming (HLS). The system transcodes a source MP4 video into multiple quality renditions (1080p, 720p, 480p), segments the video into small `.ts` files, generates HLS playlists, and serves the content through a containerized Nginx web server.

The entire pipeline is fully automated using Docker and Docker Compose.

---

## Objective

The goal of this project is to simulate how modern video platforms deliver adaptive streaming content. Instead of serving a single large video file, the system:

- Encodes multiple quality levels
- Splits video into small segments
- Generates a master playlist
- Allows dynamic quality switching based on network conditions

This mimics the architecture used by platforms such as YouTube and Netflix.

---

## Technology Stack

- FFmpeg (video transcoding and segmentation)
- Nginx (static HTTP server)
- Docker (containerization)
- Docker Compose (service orchestration)
- Bash (processing automation script)

---

## Project Structure

```
adaptive-streaming-pipeline/
│
├── docker-compose.yml
├── Dockerfile.nginx
├── nginx.conf
├── process.sh
├── README.md
├── .env.example
├── .gitignore
│
├── video/
│   └── source.mp4
│
└── media/
    └── output/
        ├── master.m3u8
        ├── 1080/
        ├── 720/
        └── 480/
```

---

## How It Works

1. The `processor` service runs FFmpeg inside a container.
2. The video is transcoded into three renditions:
   - 1080p (5000 kbps)
   - 720p (2500 kbps)
   - 480p (800 kbps)
3. Each rendition is segmented into 6-second `.ts` files.
4. A `master.m3u8` playlist is generated referencing all variants.
5. The `web_server` service (Nginx) serves the generated files.
6. CORS headers and correct MIME types are configured for browser playback.

---

## Running the Project

### Step 1: Clone the Repository

```
git clone [https://github.com/manasa1349/adaptive-streaming-pipeline.git](https://github.com/manasa1349/adaptive-streaming-pipeline.git)
cd adaptive-streaming-pipeline
```

### Step 2: Add Source Video

Place your input video inside:

```
video/source.mp4
```

### Step 3: Build and Run

```
docker-compose up --build
```

The processor will:
- Transcode the video
- Generate HLS segments
- Create the master playlist

Once completed, the web server will start serving the content.

---

## Master Playlist URL

After startup, the stream can be accessed at:

```
http://localhost:8080/media/output/master.m3u8
```

---

## Testing the Stream

### Using curl

```
curl -I http://localhost:8080/media/output/master.m3u8
```

Expected:
- HTTP 200 OK
- Content-Type: application/vnd.apple.mpegurl
- Access-Control-Allow-Origin: *

### Using VLC

1. Open VLC
2. Go to Media → Open Network Stream
3. Paste:
   ```
   http://localhost:8080/media/output/master.m3u8
   ```

### Using a Browser Player

You can test with an HLS.js-based web player.

---

## Core Requirements Satisfaction

- Fully containerized using Docker and Docker Compose
- Automated video processing using FFmpeg
- Three adaptive bitrate renditions
- Proper HLS master and variant playlists
- Segmented video files
- Correct directory structure
- CORS headers configured
- Correct MIME types served
- Healthcheck implemented in Docker Compose

---

## Environment Configuration

See `.env.example` for configurable variables such as:

- Input video path
- Output directory
- Segment duration
- Bitrate ladder

---

## Notes

- The processing script is idempotent. If the output already exists, it skips reprocessing.
- The system works with video-only files and videos with audio.
- All generated media files are excluded from version control.

---

## Author

Name: Manasa Tadi
Project: Adaptive Video Streaming Pipeline (HLS)
Domain: Backend Development / DevOps
