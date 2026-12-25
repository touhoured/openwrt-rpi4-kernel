#!/bin/bash
set -euo pipefail
snapshot=$RUNNER_TEMP/snapshot
bash snapshot.sh fetch "$snapshot"
inputs=$(bash snapshot.sh hash)
revision=$(jq -er .revision "$snapshot/upstream.json")
tag=$revision-${inputs:0:8}
echo "tag=$tag" >> "$GITHUB_OUTPUT"

gh api graphql -F owner='{owner}' -F repo='{repo}' -f tag="$tag" -f query='
  query($owner:String!, $repo:String!, $tag:String!) {
    repository(owner:$owner, name:$repo) {
      release(tagName:$tag) { tagName }
      latestRelease { tagName publishedAt releaseAssets(first:20) { nodes { name } } }
    }
  }' --jq .data.repository > "$RUNNER_TEMP/releases.json"
if jq -e .release "$RUNNER_TEMP/releases.json" >/dev/null; then
  exit 0
fi
if [[ $GITHUB_EVENT_NAME != workflow_dispatch ]] &&
   jq -e '.latestRelease | any(.releaseAssets.nodes[]?; .name == "build.json") and
          (now - (.publishedAt | fromdateiso8601) < 7 * 86400)' "$RUNNER_TEMP/releases.json" >/dev/null; then
  latest=$(jq -r .latestRelease.tagName "$RUNNER_TEMP/releases.json")
  gh release download "$latest" --pattern build.json --dir "$RUNNER_TEMP"
  if jq -e --arg hash "$inputs" --slurpfile current "$snapshot/upstream.json" \
      '.builder.config_hash == $hash and .upstream.kernel == $current[0].kernel' "$RUNNER_TEMP/build.json" >/dev/null; then
    exit 0
  fi
fi
echo 'publish=true' >> "$GITHUB_OUTPUT"
