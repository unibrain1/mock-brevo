#!/usr/bin/env bash
# Start the image in IMAGE, call the API, and check the version and OCI labels.
# container-image.yml of unibrain1/ci finds this file by its path and runs it
# before the image gets a tag. If you move this file, the workflow skips the
# test with only a notice.
set -euo pipefail

: "${IMAGE:?IMAGE is not set. Set it to the image to test.}"
: "${VERSION:?VERSION is not set. Set it to X.Y.Z, X.Y.Z-rc.N, edge or pr.}"
: "${REVISION:?REVISION is not set. Set it to the full commit SHA.}"
source_url="https://github.com/unibrain1/mock-brevo"
container=""

fail() {
  echo "Smoke test failed: $1" >&2
  if [[ -n "$container" ]]; then
    docker logs "$container" >&2 || true
  fi
  exit 1
}

check() { # <name> <actual> <expected>
  [[ "$2" == "$3" ]] || fail "$1 is '$2'. Expected '$3'."
}

cleanup() {
  if [[ -n "$container" ]]; then
    docker rm -f -v "$container" >/dev/null || true
  fi
}
trap cleanup EXIT

# Docker selects a free host port, so the test can run next to a local server.
container="$(docker run -d -p 127.0.0.1::8080 "$IMAGE")" ||
  fail "docker cannot start the image."
address="$(docker port "$container" 8080/tcp)" ||
  fail "the container stopped before it opened a port."
url="http://$address"

info=""
for _ in $(seq 1 60); do
  if info="$(curl -fsS --max-time 5 "$url/mock-status/version" 2>/dev/null)"; then
    break
  fi
  sleep 1
done
[[ -n "$info" ]] || fail "the server did not answer in 60 tries."
echo "Build info: $info"

# A /v3 call creates an account, so it also tests the database.
curl -fsS --max-time 10 -H 'api-key: smoke-test' "$url/v3/account" >/dev/null ||
  fail "GET /v3/account did not return a success status."

labels="$(docker inspect --format '{{json .Config.Labels}}' "$IMAGE")" ||
  fail "docker cannot read the image labels."
echo "Labels: $labels"
label() { jq -r --arg key "org.opencontainers.image.$1" '.[$key] // ""' <<<"$labels"; }

source_label="$(label source)"
revision_label="$(label revision)"
version_label="$(label version)"
created_label="$(label created)"
check "the source label" "$source_label" "$source_url"
check "the revision label" "$revision_label" "$REVISION"
check "the version label" "$version_label" "$VERSION"
[[ -n "$created_label" ]] || fail "the created label is empty. Expected a date."

app_version="$(jq -r '.version // ""' <<<"$info")"
[[ -n "$app_version" ]] || fail "the app version is empty. Expected a version."
# edge and pr have no version number to compare with pom.xml. This check stops
# a release tag that does not agree with <version> in pom.xml.
if [[ "$VERSION" =~ ^([0-9]+\.[0-9]+\.[0-9]+)(-rc\.[0-9]+)?$ ]]; then
  release="${BASH_REMATCH[1]}"
  check "the app version from pom.xml" "${app_version%-rc.*}" "$release"
fi

echo "Smoke test passed."
