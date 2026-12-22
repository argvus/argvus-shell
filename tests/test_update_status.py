"""Exercise the Taskbar update module with fake package commands."""
import json
import os
import re
from pathlib import Path
import subprocess
import shutil
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/sh/taskbar/taskbar-update-status.sh"


class UpdateStatusTests(unittest.TestCase):
    def test_update_module_accepts_the_control_center_refresh_signal(self):
        config = (SCRIPT.parents[3] / 'taskbar/config/argvus-taskbar.jsonc').read_text()
        module, _ = json.JSONDecoder().raw_decode(config.split('"custom/update-status":', 1)[1].lstrip())
        self.assertEqual(module['signal'], 10)
        self.assertEqual(module['interval'], 3600)

    def setUp(self):
        Path('/tmp/argvus').mkdir(exist_ok=True)
        cache_home = tempfile.TemporaryDirectory(dir='/tmp/argvus')
        self.addCleanup(cache_home.cleanup)
        self.cache_home = Path(cache_home.name)
        self.cache = self.cache_home / 'argvus/taskbar/update-status'

    def write_cache(self, **sources):
        self.cache.mkdir(parents=True)
        for name, text in sources.items():
            (self.cache / name).write_text(text)

    def run_check(self, *args, **kwargs):
        lines = self.run_lines(*args, **kwargs)
        self.assertEqual(len(lines), 1)
        return lines[0]

    def run_lines(self, official, official_status=0, aur=None, aur_status=0, enabled=True,
                  installed='one 1\ntwo 1\nthree 1\n', arguments=()):
        with tempfile.TemporaryDirectory(dir='/tmp/argvus') as directory:
            root = Path(directory)
            for name in ("mkdir", "mktemp", "mv", "rm", "timeout", "awk", "jq"):
                (root / name).symlink_to(shutil.which(name))
            def command(name, body):
                path = root / name
                path.write_text('#!/bin/sh\n' + body + '\n')
                path.chmod(0o755)
            command('argvus', 'if [ "$1" = config ]; then printf "%s" "$CHECK_AUR"; else printf "%s" "$4"; fi')
            command('checkupdates', 'printf "%s" "$OFFICIAL"; exit "$OFFICIAL_STATUS"')
            command('pacman', 'printf "%s" "$INSTALLED"')
            if aur is not None:
                command('paru', 'printf "%s" "$AUR"; exit "$AUR_STATUS"')
            env = dict(os.environ, PATH=str(root), CHECK_AUR=str(enabled).lower(),
                       XDG_CACHE_HOME=str(self.cache_home), INSTALLED=installed,
                       OFFICIAL=official, OFFICIAL_STATUS=str(official_status), AUR=aur or '', AUR_STATUS=str(aur_status))
            result = subprocess.run(['/bin/sh', str(SCRIPT), *arguments], env=env,
                                    capture_output=True, text=True, check=True)
            self.assertEqual(result.stderr, '')
            return [json.loads(line) for line in result.stdout.splitlines()]

    def test_update_group_shares_focus_frame_and_background(self):
        css = (SCRIPT.parents[3] / 'taskbar/config/argvus-taskbar.css').read_text()
        blocks = re.findall(r'([^{}]+)\{([^{}]*)\}', css)
        shared = [(selectors, declarations) for selectors, declarations in blocks
                  if '#focus' in selectors and '#update-status' in selectors]
        self.assertTrue(any('border: 1px solid @th-border-rights' in declarations
                            and 'margin-left: 5px' in declarations for _, declarations in shared))
        self.assertTrue(any('background: @th-right02-bg' in declarations
                            for _, declarations in shared))

    def test_counts_distinct_sources(self):
        result = self.run_check('one 1 -> 2\ntwo 1 -> 2\n', aur='two 1 -> 2\nthree 1 -> 2\n')
        self.assertEqual(result['text'], '3')
        self.assertIn('AUR: 2', result['tooltip'])

    def test_no_updates(self):
        result = self.run_check('', official_status=2, aur='', aur_status=1)
        self.assertEqual(result['text'], '0')
        self.assertEqual(result['class'], 'current')

    def test_failure_is_not_zero(self):
        result = self.run_check('', official_status=1, enabled=False)
        self.assertEqual(result['text'], '0?')
        self.assertEqual(result['class'], 'error')

    def test_missing_helper_keeps_official_count(self):
        # No helper is installed in the isolated PATH used in CI.
        result = self.run_check('one 1 -> 2\n')
        self.assertEqual(result['text'], '1?')
        self.assertEqual(result['class'], 'error')

    def test_cached_result_is_printed_before_the_check(self):
        self.write_cache(official='one 1 -> 2\ntwo 1 -> 2\n')
        cached, checked = self.run_lines('one 1 -> 2\n', enabled=False, arguments=['--cached-first'])
        self.assertEqual((cached['text'], cached['class']), ('2', 'current'))
        self.assertEqual((checked['text'], checked['class']), ('1', 'current'))
        self.assertEqual((self.cache / 'official').read_text(), 'one 1 -> 2\n')

    def test_first_run_without_cache_prints_only_the_check(self):
        lines = self.run_lines('', official_status=1, enabled=False, arguments=['--cached-first'])
        self.assertEqual([(line['text'], line['class']) for line in lines], [('0?', 'error')])

    def test_failure_keeps_the_last_known_result(self):
        self.run_check('one 1 -> 2\ntwo 1 -> 2\n', enabled=False)
        cached, checked = self.run_lines('', official_status=1, enabled=False, arguments=['--cached-first'])
        self.assertEqual((cached['text'], cached['class']), ('2', 'current'))
        self.assertEqual((checked['text'], checked['class']), ('2', 'stale'))
        self.assertRegex(checked['tooltip'], r': 2 \(.+\)$')
        self.assertEqual((self.cache / 'official').read_text(), 'one 1 -> 2\ntwo 1 -> 2\n')

    def test_no_updates_is_a_cached_result(self):
        self.run_check('', official_status=2, enabled=False)
        result = self.run_check('', official_status=1, enabled=False)
        self.assertEqual((result['text'], result['class']), ('0', 'stale'))

    def test_cache_ignores_packages_upgraded_or_removed_since_the_check(self):
        self.write_cache(official='one 1 -> 2\ntwo 1 -> 2\nthree 1 -> 2\n')
        result = self.run_check('', official_status=1, enabled=False, installed='one 1\ntwo 2\n')
        self.assertEqual(result['text'], '1')

    def test_sources_recover_independently(self):
        self.write_cache(official='one 1 -> 2\n', aur='two 1 -> 2\nthree 1 -> 2\n')
        result = self.run_check('', official_status=2, aur='', aur_status=2)
        self.assertEqual((result['text'], result['class']), ('2', 'stale'))
        self.assertEqual((self.cache / 'official').read_text(), '')

    def test_source_without_cache_still_reports_an_error(self):
        self.write_cache(official='one 1 -> 2\n')
        result = self.run_check('', official_status=1, aur='', aur_status=2)
        self.assertEqual((result['text'], result['class']), ('1?', 'error'))

    def test_aur_cache_is_ignored_when_the_option_is_off(self):
        self.write_cache(official='one 1 -> 2\n', aur='two 1 -> 2\n')
        cached, checked = self.run_lines('', official_status=1, enabled=False, arguments=['--cached-first'])
        for line in (cached, checked):
            self.assertEqual(line['text'], '1')
            self.assertNotIn('AUR', line['tooltip'])

    def test_unwritable_cache_keeps_the_check_result(self):
        # A file in place of the directory also fails for root, unlike permissions.
        (self.cache_home / 'argvus').write_text('')
        result = self.run_check('one 1 -> 2\n', enabled=False)
        self.assertEqual((result['text'], result['class']), ('1', 'current'))

    def test_shell_requests_the_cached_result_and_retries_stale_ones(self):
        qml = SCRIPT.parents[2] / 'qml/taskbar'
        self.assertIn('[script("update-status"), "--cached-first"]', (qml / 'Taskbar.qml').read_text())
        self.assertIn('["error", "stale"].includes(root.status)', (qml / 'TaskbarIndicator.qml').read_text())


if __name__ == '__main__':
    unittest.main()
