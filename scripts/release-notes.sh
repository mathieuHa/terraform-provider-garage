#!/usr/bin/env bash
# Usage: release-notes.sh check | release-notes.sh vX.Y.Z
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
changelog="${CHANGELOG:-$root/CHANGELOG.md}"
repo_url="${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-mathieuHa/terraform-provider-garage}"

check() {
  awk '
    function fail(msg) { printf "CHANGELOG.md:%d: %s\n", NR, msg > "/dev/stderr"; bad = 1 }
    BEGIN { n = split("Security Added Changed Deprecated Removed Fixed", names, " "); for (i = 1; i <= n; i++) rank[names[i]] = i }
    /^```/ { fenced = !fenced; next }
    fenced { next }
    NR == 1 { if ($0 != "# Changelog") fail("the first line must be \"# Changelog\""); next }
    /^## / {
      title = substr($0, 4)
      if (title == "Unreleased") {
        if (versions > 0) fail("\"## Unreleased\" must come before every version")
      } else if (title !~ /^[0-9]+\.[0-9]+\.[0-9]+ \([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\)$/) {
        fail("expected \"## Unreleased\" or \"## X.Y.Z (YYYY-MM-DD)\", got \"" $0 "\"")
      } else {
        split(title, parts, " ")
        if (seen[parts[1]]++) fail("version " parts[1] " appears twice")
        versions++
      }
      inversion = 1; last = 0; next
    }
    /^### / {
      s = substr($0, 5)
      if (!inversion) fail("\"" $0 "\" is not inside a version")
      else if (!(s in rank)) fail("unknown section \"" s "\": use Security, Added, Changed, Deprecated, Removed or Fixed")
      else if (rank[s] <= last) fail("\"" $0 "\" is out of order or repeated: Security, Added, Changed, Deprecated, Removed, Fixed")
      else last = rank[s]
      next
    }
    /^#/ { fail("unexpected heading \"" $0 "\"") }
    END { exit bad }
  ' "$changelog"
}

notes() {
  local tag="$1" version="${1#v}" previous body
  body="$(awk -v version="$version" '
    index($0, "## " version " (") == 1 { found = 1; next }
    found && /^## / { exit }
    found { print }
  ' "$changelog" | sed -e '/./,$!d' | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')"
  if [[ -z "${body//[[:space:]]/}" ]]; then
    echo "CHANGELOG.md has no \"## $version (YYYY-MM-DD)\" section with entries: add one before tagging $tag." >&2
    exit 1
  fi

  printf '%s\n\n---\n\n' "$body"
  if previous="$(git -C "$root" describe --tags --abbrev=0 --match 'v*' "$tag^" 2>/dev/null)"; then
    printf '**Full changes**: %s/compare/%s...%s\n\n' "$repo_url" "$previous" "$tag"
  else
    printf '**Full changes**: %s/commits/%s\n\n' "$repo_url" "$tag"
  fi
  printf '**Verification**: `terraform-provider-garage_%s_SHA256SUMS` is signed with the key in [`signing-key.asc`](%s/blob/%s/signing-key.asc), fingerprint `9C0F 4550 B465 8640 4262  B87E 051F D91A 3514 DDDA`.\n' \
    "$version" "$repo_url" "$tag"
}

case "${1:-}" in
  check) check ;;
  v[0-9]*) check && notes "$1" ;;
  *) echo "usage: $0 check | vX.Y.Z" >&2; exit 2 ;;
esac
