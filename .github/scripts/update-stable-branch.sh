#!/usr/bin/env bash
set -euo pipefail

tag="${RELEASE_TAG:-}"
prerelease="${RELEASE_PRERELEASE:-false}"

if [ "$prerelease" = "true" ]; then
    echo "Prerelease ${tag:-release}; stable branch not updated."
    exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

git fetch origin --tags --force

if [ -n "$tag" ] && ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
    tag=""
fi

if [ -z "$tag" ]; then
    tag="$(gh api "/repos/${GITHUB_REPOSITORY}/releases/latest" --jq '.tag_name')"
fi

if [ -z "$tag" ]; then
    echo "No stable release found." >&2
    exit 1
fi

target="$(git rev-list -n 1 "$tag")"
remote="$(git ls-remote origin refs/heads/stable | cut -f1)"

if [ "$remote" = "$target" ]; then
    echo "stable already points to $tag ($target); skipping."
    exit 0
fi

git branch -f stable "$target"
git push origin refs/heads/stable:refs/heads/stable --force
echo "stable -> $tag ($target)"
