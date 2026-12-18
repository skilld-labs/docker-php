#!/bin/sh
#
# Add the arm64 image to tags that already hold the amd64 image.
#
# Usage: add-arm64.sh TAGS SOURCE
#
# TAGS is the comma-separated tag list of the job.  SOURCE is the arm64
# image, pushed by digest (repo@sha256:...).  Each tag becomes a multi-arch
# index of its amd64 image and SOURCE.
#
# First the PHP version of SOURCE is compared with the PHP version of the
# amd64 image in the first tag.  When the Alpine edge mirror for aarch64 is
# behind, the arm64 image can have an older PHP.  Then the tags stay amd64
# only, so that a tag never gives an old PHP on arm64.

set -eu

[ $# -eq 2 ] || { echo "usage: $0 TAGS SOURCE" >&2; exit 2; }

tags=$(echo "$1" | tr ',' ' ')
first=${tags%% *}

php_version() {
    docker run --rm --pull always --platform "$1" --entrypoint php "$2" \
        -r 'echo PHP_VERSION;'
}

amd64=$(php_version linux/amd64 "$first")
arm64=$(php_version linux/arm64 "$2")

echo "PHP amd64 $amd64, arm64 $arm64"

if [ "$amd64" != "$arm64" ]; then
    echo "::warning::arm64 has PHP $arm64, amd64 has PHP $amd64: arm64 is not added, the tags hold amd64 only"
    exit 0
fi

for tag in $tags; do
    docker buildx imagetools create -t "$tag" "$tag" "$2"
done
