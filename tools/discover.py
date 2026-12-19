"""Find the newest published Core release with a matching successful release run."""
import json
import subprocess
import sys

from . import delivery

UPSTREAM = 'Dusec82/coinpaper-core'


def api(path):
    return json.loads(subprocess.check_output(['gh', 'api', f'repos/{UPSTREAM}/{path}']))


def candidate(repo):
    releases = [item for item in api('releases?per_page=100') if not item['draft'] and item['published_at']]
    if not releases:
        return None
    tag = max(releases, key=lambda item: item['published_at'])['tag_name']
    current, old = delivery.pinned()
    if tag == current:
        print(f"Core is already pinned to {tag}")
        return None
    delivery.validate(tag, old)
    sha = subprocess.check_output(
        ['git', '-C', repo, 'rev-parse', '--verify', f'refs/tags/{tag}^{{commit}}'], text=True
    ).strip()
    delivery.validate(tag, sha)
    runs = api('actions/workflows/release.yml/runs?event=release&per_page=100')['workflow_runs']
    run = next((r for r in runs if r['head_branch'] == tag and r['head_sha'] == sha), None)
    if not run or run['conclusion'] != 'success':
        print(f'Waiting for successful release checks on {tag}')
        return None
    subprocess.run(['git', '-C', repo, 'merge-base', '--is-ancestor', old, sha], check=True)
    return tag, sha


if __name__ == '__main__':
    found = candidate(sys.argv[1])
    if found:
        with open(sys.argv[2], 'a', encoding='utf-8') as output:
            print(f'TAG={found[0]}\nSHA={found[1]}', file=output)
