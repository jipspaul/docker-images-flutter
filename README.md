# Docker images for [Flutter](https://flutter.dev/)

A fork of [cirruslabs/docker-images-flutter](https://github.com/cirruslabs/docker-images-flutter),
which stopped publishing images in May 2026 (last one: Flutter 3.44.0). This fork keeps the same
image, built for newer Flutter stable releases.

```bash
docker run --rm -it -v ${PWD}:/build --workdir /build ghcr.io/jipspaul/flutter:3.50.3 flutter test
```

- Flutter SDK in `/sdks/flutter`, running as `root`, on top of `ghcr.io/cirruslabs/android-sdk:36`
  (itself no longer updated).
- Android and web artifacts are precached.
- `linux/amd64` and `linux/arm64`.
- Tags are Flutter versions (`3.50.3`). There is no `stable` or `latest` tag: pin a version, or
  better a digest.

## Building

There is no CI: images are built and pushed by hand.

```bash
./build.sh                          # both architectures, local only
FLUTTER_VERSION=3.50.3 ./build.sh --push
```

To move to a new Flutter release, change `flutter_version` in `sdk/Dockerfile` and run
`./build.sh --push`.

## Registry

https://github.com/jipspaul/docker-images-flutter/pkgs/container/flutter
