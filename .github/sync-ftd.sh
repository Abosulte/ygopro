#!/usr/bin/env bash
set -euo pipefail
before=$(cat .ftd-upstream)
git fetch --no-tags https://github.com/Fluorohydride/ygopro.git refs/heads/master
after=$(git rev-parse FETCH_HEAD)
if [[ $before != "$after" ]]; then
    git merge-base --is-ancestor "$before" "$after"
    # Apply only upstream source changes. Keep the fork's FTD workflow.
    git diff --binary --full-index --no-renames "$before" "$after" -- . ':!.github/workflows' ':!ocgcore' ':!script' > "$RUNNER_TEMP/upstream.patch"
    if [[ -s "$RUNNER_TEMP/upstream.patch" ]]; then
        git apply --index --3way "$RUNNER_TEMP/upstream.patch"
    fi
    printf '%s\n' "$after" > .ftd-upstream
    git add .ftd-upstream
fi
core=$(git ls-remote --exit-code https://github.com/Abosulte/ygopro-core.git refs/heads/ftd | cut -f1)
git update-index --add --cacheinfo "160000,$core,ocgcore"
git fetch --no-tags --depth=1 https://github.com/Abosulte/ygopro-ftd.git refs/heads/main
server=$(git rev-parse FETCH_HEAD)
lock=$(git show "$server:upstream.lock")
scripts=$(sed -n 's/^SCRIPT=//p' <<< "$lock")
git update-index --add --cacheinfo "160000,$scripts,script"
printf '%s\n' "$server" > .ftd-server
git add .ftd-server
echo "server=$server" >> "$GITHUB_OUTPUT"
echo "core=$core" >> "$GITHUB_OUTPUT"
build=true
if ! git diff --cached --quiet; then
    git config user.name 'github-actions[bot]'
    git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
    git commit -m "Sync FTD sources with upstream $after"
    git push origin HEAD:ftd
elif [[ $GITHUB_EVENT_NAME == schedule ]]; then
    build=false
fi
echo "revision=$(git rev-parse HEAD)" >> "$GITHUB_OUTPUT"
echo "build=$build" >> "$GITHUB_OUTPUT"
