"""Regression coverage for workspaces retained by minimized windows."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'src/usr/share/argvus/shell/qml/taskbar/Workspaces.js'

@unittest.skipUnless(shutil.which('node'), 'requires node')
class WorkspacesTest(unittest.TestCase):
    def test_minimized_origins_merge_with_live_workspaces(self):
        code = '''
const fs = require('fs'), vm = require('vm');
const context = {};
vm.runInNewContext(fs.readFileSync(process.argv[1], 'utf8'), context);
const live = [{name:'1', monitor:{name:'DP-1'}}, {name:'special:argvus-minimized', monitor:{name:'DP-1'}}];
const origins = [{name:'1',output:'DP-1'}, {name:'2',output:'DP-1'},
    {name:'project-argvus',output:'DP-1'}, {name:'project-argvus',output:'DP-1'},
    {name:'3',output:'HDMI-A-1'}];
process.stdout.write(JSON.stringify(context.entries(live, origins, 'DP-1', {'project-argvus': {}}).map(w => [w.name, !!w.live])));
'''
        result = subprocess.check_output(['node', '-e', code, str(SCRIPT)], text=True)
        self.assertEqual(json.loads(result), [['project-argvus', False], ['1', True], ['2', False]])

    def test_minimized_workspace_activation_targets_its_taskbar_monitor(self):
        code = '''
const fs = require('fs'), vm = require('vm');
const context = {};
vm.runInNewContext(fs.readFileSync(process.argv[1], 'utf8'), context);
const entries = context.entries(
    [{name:'1', monitor:{name:'DP-1'}}],
    [{name:'1', output:'DP-1'}, {name:'2', output:'DP-1'}],
    'DP-1', {});
process.stdout.write(JSON.stringify({
    states: entries.map(entry => [entry.name, entry.hasMinimized]),
    numeric: context.activationCommand('2', 'DP-1'),
    named: context.activationCommand('project-argvus', 'HDMI-A-1'),
    rejectsBatchInjection: context.activationCommand('2; dispatch exec touch /tmp/pwned', 'DP-1')
}));
'''
        result = subprocess.check_output(['node', '-e', code, str(SCRIPT)], text=True)
        self.assertEqual(json.loads(result), {
            'states': [['1', True], ['2', True]],
            'numeric': ['hyprctl', '--batch', 'dispatch hl.dsp.focus({monitor="DP-1"}); dispatch hl.dsp.focus({workspace="2"})'],
            'named': ['hyprctl', '--batch', 'dispatch hl.dsp.focus({monitor="HDMI-A-1"}); dispatch hl.dsp.focus({workspace="name:project-argvus"})'],
            'rejectsBatchInjection': [],
        })
