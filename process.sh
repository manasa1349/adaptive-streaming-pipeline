#!/bin/bash

set -e

INPUT="/app/video/source.mp4"
OUTPUT_ROOT="/app/media/output"

echo "Starting HLS processing pipeline..."

# Validate input
if [ ! -f "$INPUT" ]; then
  echo "ERROR: Source video not found at $INPUT"
  exit 1
fi

# Idempotency check
if [ -f "$OUTPUT_ROOT/master.m3u8" ]; then
  echo "HLS output already exists. Skipping processing."
  exit 0
fi

# Create output directories
mkdir -p $OUTPUT_ROOT

echo "Transcoding to 1080p, 720p, 480p renditions..."

ffmpeg -y -i $INPUT \
  -filter_complex "\
    [0:v]split=3[v1080][v720][v480]; \
    [v1080]scale=w=1920:h=1080[v1080out]; \
    [v720]scale=w=1280:h=720[v720out]; \
    [v480]scale=w=854:h=480[v480out]" \
  \
  -map "[v1080out]" -map 0:a \
  -c:v:0 libx264 -b:v:0 5000k -maxrate:v:0 5350k -bufsize:v:0 7500k \
  -c:a:0 aac -b:a:0 128k \
  \
  -map "[v720out]" -map 0:a \
  -c:v:1 libx264 -b:v:1 2500k -maxrate:v:1 2675k -bufsize:v:1 3750k \
  -c:a:1 aac -b:a:1 128k \
  \
  -map "[v480out]" -map 0:a \
  -c:v:2 libx264 -b:v:2 800k -maxrate:v:2 856k -bufsize:v:2 1200k \
  -c:a:2 aac -b:a:2 96k \
  \
  -f hls \
  -hls_time 6 \
  -hls_playlist_type vod \
  -hls_flags independent_segments \
  -hls_segment_filename "$OUTPUT_ROOT/%v/segment_%03d.ts" \
  -master_pl_name master.m3u8 \
  -var_stream_map "v:0,a:0,name:1080 v:1,a:1,name:720 v:2,a:2,name:480" \
  "$OUTPUT_ROOT/%v/stream.m3u8"

echo "HLS processing complete!"
