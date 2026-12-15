#!/bin/bash
# Usage: push-image.bash <image:tag> <container-tag-file>
#
# Pushes the image. A plain release tag (vX.Y.Z) is never overwritten: if it is
# already on the registry, only a unique <tag>-pmk-<suffix> tag is pushed.
# An explicit OVERRIDE_LUIGI_VERSION skips this check and pushes as before.
set -euo pipefail

IMG="$1"
OUT="$2"
REPO="${IMG%:*}"
TAG="${IMG##*:}"

if [[ -z "${OVERRIDE_LUIGI_VERSION:-}" && "${TAG}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    if err=$(docker manifest inspect "${IMG}" 2>&1 >/dev/null); then
        SUFFIX=${TEAMCITY_BUILD_ID:-$(git rev-parse --short HEAD)}
        IMG="${REPO}:${TAG}-pmk-${SUFFIX}"
        echo "WARNING: ${REPO}:${TAG} already exists, not overwriting it. Pushing ${IMG} instead."
        echo "WARNING: for new changes, release a new patch version."
        docker tag "${REPO}:${TAG}" "${IMG}"
    elif [[ "${err}" == *"no such manifest"* || "${err}" == *"manifest unknown"* ]]; then
        echo "${IMG} does not exist yet, publishing it."
    else
        echo "ERROR: cannot check whether ${IMG} exists, refusing to push: ${err}" >&2
        exit 1
    fi
fi

docker push "${IMG}"
echo "${IMG}" > "${OUT}"
