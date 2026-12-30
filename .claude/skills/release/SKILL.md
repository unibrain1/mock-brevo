---
name: release
description: "Release a new version of the mock-brevo fork. Use when you bump the version, tag a release, or merge an upstream release."
---

# Releasing (this fork)

The fork uses its own SemVer (see README "Fork versions"); `pom.xml` `<upstream.version>` records the upstream base.

1. Collect changes under `## [Unreleased]` in `CHANGELOG.md` as you go. In a PR, bump with upstream's script: `scripts/new_version.sh 1.1.0 --bump-only`. Run it **without** `-m`: then it moves the `[Unreleased]` content under the new version (with `-m` it inserts a new section and leaves `[Unreleased]` behind). It updates `pom.xml` and `CHANGELOG.md` without committing, and calls `./mvnw`, so run it where Java 25 is available (or in `eclipse-temurin:25-jdk`). Then edit the entry to state the upstream base, and add the version to the README's "Fork versions" table.
2. Merge the PR. Then create the GitHub release on `main`: `gh release create v1.5.0 --repo unibrain1/mock-brevo --target main --title v1.5.0 --notes-file <file>`. A tag push alone publishes nothing.
3. `container-image.yml` publishes `1.5.0`, `1.5` and `latest`. It moves `1.5` and `latest` only for the highest version. A pre-release `v1.5.0-rc.1` publishes `1.5.0-rc.1` only.

The release tag must agree with `<version>` in `pom.xml`, or `scripts/smoke-test.sh` fails and the image gets no tag. If a run fails **before** it adds the version tag (check `docker manifest inspect ghcr.io/unibrain1/mock-brevo:<version>`), fix it on `main`, delete the release and its tag, and create the release again. If the version tag exists, release the next patch version instead.

Follow the remote rules in root `CLAUDE.md` ("Releasing (this fork)"): keep only the `origin` remote, and pass `--repo unibrain1/mock-brevo` to `gh` write commands.

To merge an upstream release, fetch it from the URL. This adds no remote and imports no tags (an upstream tag such as `v1.1.0` would clash with the fork's own). `--no-ff` always makes a merge commit:

```bash
git fetch --no-tags https://github.com/c0boleis/mock-brevo.git refs/tags/vX.Y.Z   # an upstream tag, or a branch name
git merge --no-ff FETCH_HEAD
# then update <upstream.version> in pom.xml
```
