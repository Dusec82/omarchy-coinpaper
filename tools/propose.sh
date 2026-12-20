#!/usr/bin/env bash
# Run only from a clean checkout of develop after validating the exact base SHA.
set -euo pipefail
repo=${1:?core git repository}
tag=${2:?version tag}
sha=${3:?full commit}
target=Dusec82/omarchy-coinpaper
test -z "$(git status --porcelain --untracked-files=no)"
base=$(git rev-parse HEAD)
before=$(python3 -B tools/delivery.py "$repo")
python3 -B tools/delivery.py "$repo" --update "$tag" "$sha"
git add -- core.lock runtime/core
if git diff --cached --quiet; then
    echo "Core is already pinned to $tag"
    exit 0
fi
# An out-of-order release event must not propose a downgrade.
git -C "$repo" merge-base --is-ancestor "${before##* }" "$sha" || {
    echo 'Review divergent history or rollback manually.' >&2
    exit 1
}
branch="automation/core-$tag"
git -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
    commit -m "Update Coinpaper Core to $tag"
if [[ ${PROPOSE_LOCAL_ONLY:-0} == 1 ]]; then
    echo "Local candidate $branch from $base"
    exit 0
fi
remote_git() {
    git -c credential.helper= -c 'credential.helper=!gh auth git-credential' "$@"
}
test "$(remote_git ls-remote origin refs/heads/develop | cut -f1)" = "$base"
existing=$(gh pr list --repo "$target" --base develop --head "$branch" --state all --json number --jq 'length')
if [[ "$existing" != 0 ]]; then
    echo "A PR for $tag already exists or was closed."
    exit 0
fi
if remote_git ls-remote --exit-code origin "refs/heads/$branch" >/dev/null; then
    remote_git fetch origin "refs/heads/$branch"
    # Never overwrite an existing branch or open a PR on unrelated content.
    git diff --exit-code HEAD FETCH_HEAD
else
    remote_git push origin "HEAD:refs/heads/$branch"
fi
gh pr create --repo "$target" --base develop --head "$branch" \
    --title "Update Coinpaper Core to $tag" \
    --body "Core: $before → $tag ($sha). Review the vendored diff and test the plugin before a separate Omarchy release."
