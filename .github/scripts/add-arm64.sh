#!/bin/sh
#
# Add the arm64 image to tags that already hold the amd64 image.
#
# Usage: add-arm64.sh TAGS SOURCE
#
# TAGS is the comma-separated tag list of the job.  SOURCE is the arm64
# image, pushed by digest (repo@sha256:...).  Each tag becomes a multi-arch
# index of its amd64 image and SOURCE.

set -eu

[ $# -eq 2 ] || { echo "usage: $0 TAGS SOURCE" >&2; exit 2; }

for tag in $(echo "$1" | tr ',' ' '); do
    docker buildx imagetools create -t "$tag" "$tag" "$2"
done
