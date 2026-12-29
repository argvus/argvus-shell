import QtQuick
import QtTest
import "../src/usr/share/argvus/shell/qml/dock/ApplicationModel.js" as Apps

TestCase {
    name: "DockModel"

    ListModel { id: rows }
    Repeater {
        id: delegates
        model: rows
        delegate: Item {
            required property string windowJson
        }
    }

    function test_workspaceActivation() {
        const remote = {address: "1", output: "A", workspace: "2", current_workspace: false};
        const local = {address: "2", output: "A", workspace: "1", current_workspace: true};
        compare(Apps.activation([], "A", "switch", false).kind, "launch");
        for (const minimized of [false, true]) {
            remote.minimized = minimized;
            const plan = Apps.activation([remote], "A", "switch", false);
            compare(plan.kind, "existing");
            compare(plan.windows[0].minimized, minimized);
            compare(plan.windows[0].workspace, "2");
            compare(plan.toggle, false);
        }
        compare(Apps.activation([remote], "A", "move", false).move, true);
        compare(Apps.activation([remote], "A", "new_window", true).kind, "new");
        compare(Apps.activation([remote], "A", "new_window", false).kind, "unavailable");
        const plan = Apps.activation([remote, local], "A", "new_window", true);
        compare(plan.windows, [local]);
        compare(plan.toggle, true);
        compare(Apps.activation([remote, local], "B", "switch", false).windows.length, 2);
    }

    function test_reconcilePreservesDelegate() {
        const app = {key: "desktop:editor", label: "Editor", icon: "editor", desktopId: "editor",
            windows: [{address: "1", title: "Before", active: false}], pinned: false};
        Apps.reconcile(rows, [app]);
        const delegate = delegates.itemAt(0);
        verify(delegate !== null);
        app.windows[0].title = "After";
        app.windows[0].active = true;
        app.pinned = true;
        Apps.reconcile(rows, [app]);
        compare(delegates.itemAt(0), delegate);
        compare(JSON.parse(delegate.windowJson)[0].title, "After");
        compare(rows.get(0).pinned, true);
        Apps.reconcile(rows, []);
        compare(delegates.count, 0);
    }

    function test_pinOrder() {
        let pins = Apps.changePin([], "editor", "add");
        pins = Apps.changePin(pins, "browser", "add");
        pins = Apps.changePin(pins, "browser", "left");
        compare(Apps.pinIds(JSON.parse(JSON.stringify(pins))), ["browser", "editor"]);
        compare(Apps.changePin(pins, "browser", "add"), pins);
        compare(Apps.changePin(pins, "editor", "remove"), ["browser"]);
        compare(Apps.movePin(pins, "browser", 1), ["editor", "browser"]);
        compare(Apps.movePin(pins, "browser", 2), pins);
        compare(Apps.moveKey(["a", "b", "c"], "a", 2), ["b", "c", "a"]);
        compare(Apps.moveKey(["a", "b", "c"], "c", 0), ["c", "a", "b"]);
        compare(Apps.moveKey(["a", "b"], "x", 0), ["a", "b"]);
        compare(Apps.moveKey(["a", "b"], "a", -1), ["a", "b"]);
    }

    function test_dragRangeStaysInGroup() {
        const app = (key, pinned) => ({key, label: key, icon: key, desktopId: key, windows: [], pinned});
        Apps.reconcile(rows, [app("docklet:launcher", false), app("p1", true), app("p2", true),
            app("r1", false), app("r2", false), app("docklet:devices", false)]);
        compare(Apps.dragRange(rows, 0), null);
        compare(Apps.dragRange(rows, 1), {first: 1, last: 2});
        compare(Apps.dragRange(rows, 2), {first: 1, last: 2});
        compare(Apps.dragRange(rows, 3), {first: 3, last: 4});
        compare(Apps.dragRange(rows, 5), null);
        compare(Apps.dragRange(rows, 9), null);
        Apps.reconcile(rows, []);
    }

    function test_argvusEntryIds_data() {
        return [
            {tag: "argvus-backup-tui", id: "org.argvus.Backup"},
            {tag: "argvus-weather-tui", id: "argvus-weather"},
            {tag: "argvus-wallpapers-tui", id: "sh.argvus.Wallpapers"},
            {tag: "argvus-removable-devices-tui", id: "argvus-removable-devices"},
            {tag: "argvus-emoji-picker-tui", id: "argvus-emoji"},
            {tag: "argvus-capture-pin", id: "argvus-capture"},
            {tag: "sh.argvus.PasswordGenerator", id: "argvus-password-generator"},
            {tag: "sh.argvus.LayoutModeSelector", id: "argvus-layout-mode"},
            {tag: "org.argvus.Backup.Quick", id: "org.argvus.Backup"}
        ];
    }

    function test_argvusEntryIds(data) {
        verify(Apps.argvusEntryIds(data.tag).includes(data.id));
    }

    function test_otherClassesHaveNoArgvusEntry() {
        for (const id of ["firefox", "kitty", "org.gnome.Nautilus", "my-argvus-backup-tui", "argvus", "", undefined])
            compare(Apps.argvusEntryIds(id), []);
    }

    function test_iconOfArgvusWindowWithoutEntry() {
        const icon = window => Apps.groups([Object.assign({address: "1"}, window)], () => null)[0].icon;
        compare(icon({app_id: "argvus-ssh-tui", initial_class: "argvus-ssh-tui"}), "network-server");
        compare(icon({app_id: "sh.argvus.Keybindings"}), "input-keyboard");
        compare(icon({app_id: "firefox"}), "firefox");
    }
}
