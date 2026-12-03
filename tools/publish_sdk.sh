#!/usr/bin/env bash
# GitHub Actions only. Create the tag through the release API, never a git push.
set -euo pipefail

fail() { printf '%s\n' "$*" >&2; exit 1; }

[[ "${GITHUB_EVENT_NAME:-}" == push && "${GITHUB_REF:-}" == refs/heads/main ]] ||
  fail "Automatic preliminary releases only run for pushes to main."
[[ "${GITHUB_SHA:-}" =~ ^[0-9a-f]{40}$ ]] || fail "Invalid commit SHA."
[[ "${GH_REPO:-}" == Sharzhukov/WithLand-Core-Rebuild ]] ||
  fail "Automatic preliminary releases run only for Sharzhukov/WithLand-Core-Rebuild."
: "${GH_TOKEN:?GitHub token needed}"
cd -- "${1:?release asset directory needed}"

tag="build-$GITHUB_SHA"
root="repos/$GH_REPO"
archives=(
  withland-core-sdk-linux-x86_64.zip
  withland-core-sdk-macos-universal.zip
  withland-core-sdk-windows-x64.zip
)
files=("${archives[@]}" SHA256SUMS.txt)
for asset in "${files[@]}"; do
  [[ -s "$asset" ]] || fail "Missing release asset: $asset"
done
sha256sum -- "${archives[@]}" | cmp SHA256SUMS.txt -
sha256sum --check --strict SHA256SUMS.txt

assert_tag() {
  local required="$1" refs
  refs=$(gh api "$root/git/matching-refs/tags/$tag")
  jq -e --arg ref "refs/tags/$tag" --arg sha "$GITHUB_SHA" --arg req "$required" \
    '[.[] | select(.ref == $ref)] as $matching |
      if ($matching | length) == 0 then $req == "optional"
      else ($matching | length) == 1 and
        $matching[0].object.type == "commit" and $matching[0].object.sha == $sha
      end' <<<"$refs" >/dev/null || fail "Release tag is absent or points elsewhere."
}

find_release() {
  gh api --paginate "$root/releases?per_page=100" |
    jq -cs --arg tag "$tag" \
      '[.[][] | select(.tag_name == $tag)] |
       if length > 1 then error("Duplicate releases for the tag") else .[0] end'
}

json=$(find_release)
if [[ "$json" == null ]]; then
  assert_tag optional
  jq -n --arg tag "$tag" --arg sha "$GITHUB_SHA" \
    --arg name "WithLand Core SDK — build ${GITHUB_SHA:0:12}" \
    --arg body "Preliminary developer SDK for commit $GITHUB_SHA. Includes static libraries, headers, CMake package files and licenses for Linux x86_64, macOS Universal and Windows x64. These are development packages, not a playable game. Verify downloads against SHA256SUMS.txt." \
    '{tag_name:$tag,target_commitish:$sha,name:$name,body:$body,
      draft:true,prerelease:true,make_latest:"false"}' |
    gh api --method POST "$root/releases" --input - >/dev/null
  json=$(find_release)
fi
id=$(jq -er '.id | select(type == "number")' <<<"$json")
jq -e --arg tag "$tag" '.tag_name == $tag and .prerelease == true' <<<"$json" >/dev/null ||
  fail "Existing release is not the expected preliminary release; leaving it untouched."

asset_json() { gh api --paginate "$root/releases/$id/assets?per_page=100" | jq -ces 'flatten'; }
asset_for() {
  jq -c --arg name "$1" '[.[] | select(.name == $name)] |
    if length > 1 then error("Duplicate release asset") else .[0] end' <<<"$assets"
}

if jq -e '.draft == false' <<<"$json" >/dev/null; then
  assert_tag required
  assets=$(asset_json)
  for asset in "${files[@]}"; do
    asset_for "$asset" | jq -e '.state == "uploaded" and (.digest | test("^sha256:[0-9a-f]{64}$"))' >/dev/null ||
      fail "Published asset missing or unverified: $asset; leaving release untouched."
  done
  echo "This preliminary release is already published; preserving its title, notes and assets."
  exit 0
fi

jq -e --arg sha "$GITHUB_SHA" '.draft == true and .target_commitish == $sha' <<<"$json" >/dev/null ||
  fail "Existing draft has a different target; leaving it untouched."
assert_tag optional
assets=$(asset_json)
for asset in "${files[@]}"; do
  digest=$(sha256sum -- "$asset")
  digest="sha256:${digest%% *}"
  existing=$(asset_for "$asset")
  if [[ "$existing" == null ]]; then
    # Fixed official upload host, with a known numeric release ID and fixed asset names.
    curl --fail-with-body --silent --show-error --max-time 120 \
      -H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" \
      -H "Content-Type: application/octet-stream" --data-binary "@$asset" \
      "https://uploads.github.com/$root/releases/$id/assets?name=$asset" >/dev/null
  else
    jq -e --arg digest "$digest" '.state == "uploaded" and .digest == $digest' <<<"$existing" >/dev/null ||
      fail "Existing draft asset differs: $asset; leaving it untouched."
  fi
done

assets=$(asset_json)
for asset in "${files[@]}"; do
  digest=$(sha256sum -- "$asset")
  digest="sha256:${digest%% *}"
  asset_for "$asset" | jq -e --arg digest "$digest" '.state == "uploaded" and .digest == $digest' >/dev/null ||
    fail "Remote asset digest did not match: $asset. The release remains a draft."
done
gh api --method PATCH "$root/releases/$id" -F draft=false -F prerelease=true -f make_latest=false |
  jq -e --arg tag "$tag" '.tag_name == $tag and .draft == false and .prerelease == true' >/dev/null
assert_tag required
echo "Published verified preliminary SDK release $tag."
