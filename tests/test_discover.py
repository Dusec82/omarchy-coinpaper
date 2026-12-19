import subprocess
import unittest
from unittest.mock import patch

from tools import discover


class DiscoveryTests(unittest.TestCase):
    def setUp(self):
        self.tag = 'v1.2.0-alpha.3'
        self.sha = 'b' * 40
        self.release = dict(tag_name=self.tag, draft=False, published_at='2026-01-02')
        self.run = dict(head_branch=self.tag, head_sha=self.sha, conclusion='success')

    def find(self, releases, runs):
        with patch.object(discover, 'api', side_effect=[releases, {'workflow_runs': runs}]), \
                patch.object(discover.delivery, 'pinned', return_value=('v1.0.0', 'a' * 40)), \
                patch.object(subprocess, 'check_output', return_value=self.sha), \
                patch.object(subprocess, 'run') as ancestry:
            result = discover.candidate('core')
            if result:
                ancestry.assert_called_once_with(
                    ['git', '-C', 'core', 'merge-base', '--is-ancestor', 'a' * 40, self.sha],
                    check=True)
            return result

    def test_latest_published_including_prerelease(self):
        older = dict(self.release, tag_name='v1.0.0', published_at='2026-01-01')
        draft = dict(self.release, tag_name='v2.0.0', draft=True, published_at=None)
        self.assertEqual(self.find([draft, older, self.release], [self.run]), (self.tag, self.sha))

    def test_no_update(self):
        self.assertIsNone(self.find([], []))
        self.assertIsNone(self.find([dict(self.release, tag_name='v1.0.0')], []))

    def test_exact_success_required(self):
        for changes in (dict(head_branch='other'), dict(head_sha='c' * 40),
                        dict(conclusion=None), dict(conclusion='failure')):
            with self.subTest(changes=changes):
                self.assertIsNone(self.find([self.release], [dict(self.run, **changes)]))

    def test_invalid_tag(self):
        with self.assertRaises(ValueError):
            self.find([dict(self.release, tag_name='bad\nTAG=other')], [])
