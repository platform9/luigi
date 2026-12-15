#!/bin/bash
# On a release branch named vX.Y.Z (e.g. v0.5.9) the image tag is the branch
# name itself, so the plain release tag is published without having to set
# OVERRIDE_LUIGI_VERSION. All other branches keep the <tag>-pmk-<suffix> label.
BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [[ "${BRANCH}" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "${BRANCH}"
    exit 0
fi

#First set the suffix to some value, either Teamcity build-id or <abbrev-sha1>
if [[ -z "${TEAMCITY_BUILD_ID}" ]]; then
    SUFFIX=$(git rev-parse --short HEAD)
else
    SUFFIX=${TEAMCITY_BUILD_ID}
fi

# Get the tag as the version
TAG=$(git describe --tags HEAD)
if [[ $? -ne 0 ]]
then
    # if we cannot get the tag, lets use the <branch>-pmk-<suffix> as the tag name
    TAG=$(git rev-parse --abbrev-ref HEAD | sed 's/[^a-zA-Z0-9_.]/-/g')-pmk-${SUFFIX}
else
    TAG=$(echo $TAG | sed 's/-.*//')-pmk-${SUFFIX}
fi
echo $TAG