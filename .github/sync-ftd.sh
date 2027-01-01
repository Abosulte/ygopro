#!/usr/bin/env bash
set -euo pipefail

# Retry reads only. Conflicts, validation failures and pushes must stop the run.
read_remote() {
    local delay
    for delay in 0 3 9; do
        sleep "$delay"
        if git -c http.lowSpeedLimit=256 -c http.lowSpeedTime=45 "$@"; then return 0; fi
    done
    return 1
}

before=$(cat .ftd-upstream)
[[ $before =~ ^[0-9a-f]{40}$ ]]
read_remote fetch --no-tags https://github.com/Fluorohydride/ygopro.git refs/heads/master
after=$(git rev-parse FETCH_HEAD)
if [[ $before != "$after" ]]; then
    git merge-base --is-ancestor "$before" "$after"
    # Keep the fork's automation and submodule pins.
    git diff --binary --full-index --no-renames "$before" "$after" -- . ':!.github' ':!.gitmodules' ':!ocgcore' ':!script' > "$RUNNER_TEMP/upstream.patch"
    # Keep file changes in the next commit: create-pull-request cannot parse combined merge diffs.
    git merge --no-ff -s ours -m "记录 FTD 上游历史 $after" "$after"
    if [[ -s "$RUNNER_TEMP/upstream.patch" ]]; then
        git apply --index --3way "$RUNNER_TEMP/upstream.patch"
    fi
    printf '%s\n' "$after" > .ftd-upstream
    git add .ftd-upstream
fi

# The client builds the core sources with its premake5.lua. A release or CI
# change in the core repository alone must not move the submodule.
old_core=$(git rev-parse HEAD:ocgcore)
read_remote fetch --no-tags --depth=1 https://github.com/Abosulte/ygopro-core.git refs/heads/ftd "$old_core"
core=$(git rev-parse FETCH_HEAD)
core_changes=$(git diff --name-only "$old_core" "$core" -- '*.cpp' '*.h' premake5.lua)
if [[ -n $core_changes ]]; then
    git update-index --cacheinfo "160000,$core,ocgcore"
fi

# Pin a new server commit only for client inputs, ignoring unrelated deploys.
old_server=$(cat .ftd-server)
[[ $old_server =~ ^[0-9a-f]{40}$ ]]
read_remote fetch --no-tags --depth=1 https://github.com/Abosulte/ygopro-ftd.git refs/heads/main "$old_server"
server=$(git rev-parse FETCH_HEAD)
old_lock=$(git show "$old_server:upstream.lock" | grep -E '^(CORE|SCRIPT)=')
lock=$(git show "$server:upstream.lock" | grep -E '^(CORE|SCRIPT)=')
scripts=$(sed -n 's/^SCRIPT=//p' <<< "$lock")
[[ $scripts =~ ^[0-9a-f]{40}$ ]]
grep -Eq '^CORE=[0-9a-f]{40}$' <<< "$lock"
git update-index --cacheinfo "160000,$scripts,script"
changes=$(git diff --name-only "$old_server" "$server" -- \
    patches/core.patch patches/client-replay.patch expansions/script/special.lua)
if [[ $old_lock != "$lock" || -n $changes ]]; then
    printf '%s\n' "$server" > .ftd-server
    git add .ftd-server
fi
