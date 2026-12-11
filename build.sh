#!/usr/bin/env bash
# Build the Flutter image for linux/amd64 and linux/arm64 and, with --push, publish it.
#
#   ./build.sh                 build both architectures locally
#   ./build.sh --push          build, then push ghcr.io/<owner>/flutter:<version>
#
# FLUTTER_VERSION  Flutter tag to build (default: the Dockerfile's)
# IMAGE            image name (default: ghcr.io/jipspaul/flutter)
# PLATFORMS        default: linux/amd64,linux/arm64
# ENGINE           podman or docker (default: podman if installed)
#
# Log in first: echo <token with write:packages> | $ENGINE login ghcr.io -u <user> --password-stdin
set -euo pipefail
cd "$(dirname "$0")"

VERSION="${FLUTTER_VERSION:-$(sed -n 's/^ARG flutter_version=//p' sdk/Dockerfile)}"
IMAGE="${IMAGE:-ghcr.io/jipspaul/flutter}"
PLATFORMS="${PLATFORMS:-linux/amd64,linux/arm64}"
ENGINE="${ENGINE:-$(command -v podman >/dev/null && echo podman || echo docker)}"
TAG="$IMAGE:${VERSION/+/-}"
PUSH=0
[ "${1:-}" = "--push" ] && PUSH=1

if [ "$ENGINE" = podman ]; then
    podman manifest rm "$TAG" 2>/dev/null || true
    podman build --platform "$PLATFORMS" --manifest "$TAG" \
        --build-arg flutter_version="$VERSION" sdk
    if [ "$PUSH" = 1 ]; then
        podman manifest push --all --digestfile digest.txt "$TAG" "docker://$TAG"
        echo "pushed $TAG@$(cat digest.txt)"
    fi
else
    args=(--platform "$PLATFORMS" --tag "$TAG" --build-arg flutter_version="$VERSION")
    [ "$PUSH" = 1 ] && args+=(--push)
    docker buildx build "${args[@]}" sdk
fi
