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
    }
}
