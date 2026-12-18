pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    visible: false
    required property string command
    property var snapshot: null
    property bool ready: false
    property bool waiting: false
    property bool finished: false
    property string error: ""
    property int nextId: 0
    property int pendingId: 0
    property string session: ""
    property string revision: "0"
    property string pendingAction: ""
    property int pollInterval: 1000
    signal result(string action, var data)
    property var queued: []
    signal failed()
    signal quitAccepted()

    function send(action: string, args = null): void {
        if (finished || (!ready && action !== "hello"))
            return
        if (waiting) {
            if (action !== "state")
                queued.push({ action: action, args: args })
            return
        }
        pendingId = ++nextId
        pendingAction = action
        waiting = true
        socket.write(JSON.stringify({ version: 1, id: pendingId, action: action, args: args }) + "\n")
        socket.flush()
        responseTimeout.restart()
    }

    function fail(): void {
        if (finished)
            return
        finished = true
        responseTimeout.stop()
        retry.stop()
        socket.connected = false
        failed()
    }

    function retryClockHandshake(): void {
        // A rapid reopen can reach the previous Clock process while it exits.
        responseTimeout.stop()
        waiting = false
        session = ""
        revision = "0"
        retry.start()
        socket.connected = false
        Quickshell.execDetached(["argvus", command, "--morphing-session"])
    }

    function receive(line: string): void {
        if (finished)
            return
        let reply
        try {
            reply = JSON.parse(line)
        } catch (error) {
            fail()
            return
        }
        const nextRevision = reply.revision
        if (reply.version !== 1 || reply.id !== pendingId || !waiting || typeof reply.session !== "string"
            || (session !== "" && session !== reply.session) || typeof nextRevision !== "string"
            || nextRevision.length < revision.length
            || (nextRevision.length === revision.length && nextRevision <= revision)) {
            fail()
            return
        }
        if (command === "clock" && !ready && !reply.ok && reply.error === "unavailable") {
            retryClockHandshake()
            return
        }
        session = reply.session
        revision = nextRevision
        responseTimeout.stop()
        waiting = false
        if (!reply.ok && !ready) {
            fail()
            return
        }
        const action = pendingAction
        if (!reply.ok || action !== "state")
            error = reply.ok ? "" : reply.error
        if (reply.ok && reply.state === null) {
            finished = true
            quitAccepted()
            return
        }
        if (reply.ok) {
            if (reply.state.result === undefined) {
                const update = reply.state
                let changed = !snapshot
                if (snapshot) {
                    for (const key of Object.keys(update)) {
                        if (JSON.stringify(snapshot[key]) === JSON.stringify(update[key]))
                            update[key] = snapshot[key]
                        else
                            changed = true
                    }
                }
                if (changed)
                    snapshot = update
                startupTimeout.stop()
                ready = true
            }
            result(action, reply.state.result ?? reply.state)
        }
        if (queued.length) {
            const request = queued.shift()
            send(request.action, request.args)
        }
    }

    Component.onCompleted: {
        Quickshell.execDetached(["argvus", command, "--morphing-session"])
        startupTimeout.start()
        socket.connected = true
    }

    Socket {
        id: socket
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/argvus/" + root.command + "-morphing.sock"
        parser: SplitParser {
            onRead: line => root.receive(line)
        }
        onConnectionStateChanged: {
            if (connected) {
                retry.stop()
                root.send("hello")
            } else if (root.ready) {
                root.fail()
            } else if (!root.finished && root.command === "clock" && root.waiting) {
                root.retryClockHandshake()
            } else if (!root.finished && !root.waiting) {
                retry.start()
            }
        }
        onError: {
            if (root.ready)
                root.fail()
            else if (!root.finished && !root.waiting)
                retry.start()
        }
    }
    Timer {
        id: retry
        interval: root.command === "clock" ? 50 : 150
        repeat: true
        onTriggered: if (!socket.connected) socket.connected = true
    }
    Timer {
        // Clock is a single instance: a launch that reaches a previous process
        // while it exits is lost, and no socket ever appears. Launching again is
        // harmless when the first one is only slow. Calendar cannot do this, a
        // second process hides the first.
        id: relaunch
        interval: 300
        repeat: true
        running: root.command === "clock" && !root.ready && !root.waiting && !root.finished
        onTriggered: Quickshell.execDetached(["argvus", root.command, "--morphing-session"])
    }
    Timer {
        id: startupTimeout
        interval: 4500
        onTriggered: if (!root.ready) root.fail()
    }
    Timer {
        id: responseTimeout
        interval: 7500
        onTriggered: root.fail()
    }
    Timer {
        interval: Math.max(1, root.pollInterval)
        repeat: true
        running: root.ready && !root.finished && root.pollInterval > 0
        onTriggered: root.send("state")
    }
}
