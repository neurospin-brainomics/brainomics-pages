#!/usr/bin/env bash
#
# Check the files of a Deploy release before publishing them (Deploy #193)
#
# Usage: verify-release.sh <dir> <tag> <public key (DER)>
#   <dir> holds the files of the GitHub release, and nothing else
#   EXPECTED_BINARIES: number of binaries (default: 8)
#
# Same checks as the clients (deploylib::release) and as the end of
# Deploy/.github/sign-release.sh: a release that passes here is accepted by
# `deploy install` and `deploy update`.

set -euo pipefail

if [ $# -ne 3 ]; then
    echo "Usage: $(basename "$0") <dir> <tag> <public key (DER)>" >&2
    exit 2
fi

dir="$1"
tag="$2"
pubkey="$(realpath "$3")"

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "invalid release tag (expected vx.y.z): $tag"
[ -f "$pubkey" ] || fail "public key not found: $3"
cd "$dir"

# the files every signed release has
for f in TAG RELEASE SHA256SUMS SHA256SUMS.sig; do
    [ -f "$f" ] || fail "missing file: $f"
done
shopt -s nullglob
binaries=(deploy-*)
if [ "${#binaries[@]}" -ne "${EXPECTED_BINARIES:-8}" ]; then
    fail "${#binaries[@]} binaries, expected ${EXPECTED_BINARIES:-8}: ${binaries[*]}"
fi

# signature first: nothing of SHA256SUMS is trusted before
openssl pkeyutl -verify -rawin -pubin -keyform DER -inkey "$pubkey" \
    -in SHA256SUMS -sigfile SHA256SUMS.sig >/dev/null \
    || fail "invalid signature of SHA256SUMS"

[ "$(cat TAG)" = "$tag" ] || fail "TAG is '$(cat TAG)', expected '$tag'"

# every file listed, present and unchanged
sha256sum --check --strict --quiet SHA256SUMS || fail "checksum mismatch"

# and no file that is not signed (the checksum files aside)
listed="$(awk '{ sub(/^\*/, "", $2); print $2 }' SHA256SUMS)"
for f in * .[!.]*; do
    case "$f" in SHA256SUMS | SHA256SUMS.sig) continue ;; esac
    grep -qxF -- "$f" <<<"$listed" || fail "file not listed in SHA256SUMS: $f"
done

echo "Release $tag verified: $(wc -l <SHA256SUMS | tr -d ' ') signed files"
