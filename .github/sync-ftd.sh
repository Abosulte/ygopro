#!/usr/bin/env bash
set -euo pipefail
before=$(cat .ftd-upstream)
git fetch --no-tags https://github.com/Fluorohydride/ygopro.git refs/heads/master
after=$(git rev-parse FETCH_HEAD)
if [[ $before != "$after" ]]; then
    git merge-base --is-ancestor "$before" "$after"
    # Keep the fork's automation and submodule pins.
    git diff --binary --full-index --no-renames "$before" "$after" -- . ':!.github' ':!.gitmodules' ':!ocgcore' ':!script' > "$RUNNER_TEMP/upstream.patch"
    # Record the real parent, then stage only the allowed upstream changes.
    git merge --no-ff --no-commit -s ours "$after"
    if [[ -s "$RUNNER_TEMP/upstream.patch" ]]; then
        git apply --index --3way "$RUNNER_TEMP/upstream.patch"
    fi
    printf '%s\n' "$after" > .ftd-upstream
    git add .ftd-upstream
fi

# The client builds the core sources with its premake5.lua. A release or CI
# change in the core repository alone must not move the submodule.
old_core=$(git rev-parse HEAD:ocgcore)
git fetch --no-tags --depth=1 https://github.com/Abosulte/ygopro-core.git refs/heads/test/yrp2-408 "$old_core"
core=$(git rev-parse FETCH_HEAD)
core_changes=$(git diff --name-only "$old_core" "$core" -- '*.cpp' '*.h' premake5.lua)
if [[ -n $core_changes ]]; then
    git update-index --cacheinfo "160000,$core,ocgcore"
fi

# Pin a new server commit only for client inputs, ignoring unrelated deploys.
old_server=$(cat .ftd-server)
[[ $old_server =~ ^[0-9a-f]{40}$ ]]
git fetch --no-tags --depth=1 https://github.com/Abosulte/ygopro-ftd.git refs/heads/develop "$old_server"
server=$(git rev-parse FETCH_HEAD)
old_lock=$(git show "$old_server:upstream.lock" | grep -E '^(CORE|SCRIPT)=')
lock=$(git show "$server:upstream.lock" | grep -E '^(CORE|SCRIPT)=')
scripts=$(sed -n 's/^SCRIPT=//p' <<< "$lock")
[[ $scripts =~ ^[0-9a-f]{40}$ ]]
grep -Eq '^CORE=[0-9a-f]{40}$' <<< "$lock"
git update-index --cacheinfo "160000,$scripts,script"
changes=$(git diff --name-only "$old_server" "$server" -- \
    patches/core.patch native/rules408.h native/check-rules408.cpp rules408.lock)
if [[ $old_lock != "$lock" || -n $changes ]]; then
    printf '%s\n' "$server" > .ftd-server
    git add .ftd-server
fi
