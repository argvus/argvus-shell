import json
import shutil
import subprocess
from pathlib import Path


ROOT = Path(__file__).parents[1]
MODEL = ROOT / "src/usr/share/argvus/shell/qml/dock/ApplicationModel.js"


def test_application_model_identity_grouping_and_pins():
    node = shutil.which("node")
    if not node:
        return
    source = MODEL.read_text().replace(".pragma library", "")
    script = source + "\nconsole.log(JSON.stringify(dockItems([{id:'org.example.app',name:'Example'}], groups(["
    script += "{address:'a',app_id:'org.example.App',title:'One'},"
    script += "{address:'b',app_id:'org.example.App',title:'Two'},"
    script += "{address:'c',class:'Other.desktop'}, {address:'ignored',title:'No identity'}]))) );"
    result = subprocess.run([node, "-e", script], check=True, capture_output=True, text=True)
    model = json.loads(result.stdout)
    assert len(model["pinned"]) == 1
    assert len(model["pinned"][0]["windows"]) == 2
    assert [app["key"] for app in model["running"]] == ["other"]


def test_resolved_desktop_identity_groups_windows():
    node = shutil.which("node")
    if not node:
        return
    source = MODEL.read_text().replace(".pragma library", "")
    script = source + "\nconsole.log(JSON.stringify(groups([{address:'1',app_id:'alias'}, {address:'2',app_id:'org.example.App'}], () => ({id:'org.example.App', name:'Example', icon:'example-icon'}))));"
    result = subprocess.run([node, "-e", script], check=True, capture_output=True, text=True)
    apps = json.loads(result.stdout)
    assert len(apps) == 1
    assert apps[0]["desktopId"] == "org.example.App"
    assert apps[0]["icon"] == "example-icon"
    assert len(apps[0]["windows"]) == 2


def test_context_menu_model_omits_inapplicable_rows():
    node = shutil.which("node")
    if not node:
        return
    source = MODEL.read_text().replace(".pragma library", "")
    script = source + "\nconst newWindow = {id:'new-window',name:'New Window',command:'app --new-window'};"
    script += "const actions = contextMenuItems({launchable:true,pinned:true,locked:false,windows:[],"
    script += "knownWindows:[{address:'a'}],remoteWindows:[{address:'a'}],newWindowAction:newWindow,"
    script += "desktopActions:[newWindow,{id:'incognito',name:'New Incognito Window',command:'app --incognito'}]});"
    script += "console.log(JSON.stringify(actions.map(action => action.id)));"
    result = subprocess.run([node, "-e", script], check=True, capture_output=True, text=True)
    assert json.loads(result.stdout) == [
        "settings", "open", "unpin", "move_left", "move_right", "switch_workspace",
        "move_workspace", "show_windows", "new_window", "desktop_action",
    ]
