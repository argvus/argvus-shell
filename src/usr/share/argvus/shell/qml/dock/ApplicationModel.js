.pragma library

function identity(window) {
    const candidates = [window.desktop_entry, window.app_id, window.class, window.initial_class];
    for (const candidate of candidates) {
        const value = String(candidate ?? "").trim();
        if (!value) continue;
        return value.replace(/^application:/i, "").toLowerCase().replace(/\.desktop$/i, "");
    }
    return "";
}

// Window names that differ from the name of their desktop entry.
const argvusAliases = {
    "capture-pin": "capture",
    "emoji-picker": "emoji",
    "layout-mode-selector": "layout-mode",
    "wallpaper-picker": "wallpapers",
    "window-mode": "layout-mode"
};

// ARGVUS windows without a desktop entry of their own.
const argvusIcons = {
    "ai-agents": "argvus-code-agent",
    "file-manager": "system-file-manager",
    "keybindings": "input-keyboard",
    "keys": "dialog-password",
    "ocr": "argvus-capture",
    "projects": "folder-development",
    "snippets": "argvus-code-tags",
    "speech-recognition": "audio-input-microphone",
    "ssh": "network-server"
};

// Name of an ARGVUS application from its window class, or "" for others.
// Handles "argvus-backup-tui", "org.argvus.Backup" and "org.argvus.Backup.Quick".
function argvusName(windowClass) {
    const value = String(windowClass ?? "").trim().replace(/\.desktop$/i, "");
    const reversed = /^(?:org|sh|com)\.argvus\.([A-Za-z0-9]+)(?:\.|$)/.exec(value);
    const plain = /^argvus-([a-z0-9]+(?:-[a-z0-9]+)*)$/.exec(value);
    if (!reversed && !plain) return "";
    const name = reversed ? reversed[1].replace(/([a-z0-9])([A-Z])/g, "$1-$2").toLowerCase()
        : plain[1].replace(/-tui$/, "");
    return argvusAliases[name] ?? name;
}

// Desktop entry ids an ARGVUS window can belong to, in order of preference.
function argvusEntryIds(windowClass) {
    const name = argvusName(windowClass);
    if (!name) return [];
    const title = name.split("-").map(word => word.charAt(0).toUpperCase() + word.slice(1)).join("");
    return ["argvus-" + name, "org.argvus." + title, "sh.argvus." + title];
}

function argvusIcon(window) {
    return argvusIcons[argvusName(window.initial_class)] ?? argvusIcons[argvusName(window.app_id)] ?? "";
}

function groups(windows, resolve) {
    const byId = new Map();
    for (const window of windows ?? []) {
        const entry = resolve ? resolve(window) : null;
        const key = entry ? desktopKey(entry.id) : identity(window);
        if (!key || !window.address) continue;
        if (!byId.has(key)) byId.set(key, { key, label: entry?.name || window.app_id || window.class || key, icon: entry?.icon || argvusIcon(window) || window.desktop_entry || window.app_id || window.class || "application-x-executable", desktopId: entry?.id || "", windows: [] });
        byId.get(key).windows.push(window);
    }
    return [...byId.values()];
}

// Windows of the ARGVUS application `name`, which a docklet opens.
function applicationWindows(apps, name) {
    if (!name) return [];
    return [].concat(...apps.map(app => app.windows)).filter(window =>
        argvusName(window.initial_class) === name || argvusName(window.app_id) === name);
}

// Running applications without those whose windows a docklet already shows.
function withoutClaimed(apps, claimed) {
    const addresses = new Set(claimed.map(window => window.address));
    return apps.filter(app => !app.windows.length || app.windows.some(window => !addresses.has(window.address)));
}

// Places the docklets around the applications. The trash is always the last item.
function placeDocklets(items, docklets, atStart) {
    const isTrash = docklet => docklet.key === "docklet:trash";
    const others = docklets.filter(docklet => !isTrash(docklet));
    return (atStart ? others.concat(items) : items.concat(others)).concat(docklets.filter(isTrash));
}

function merge(previous, windows) {
    const next = groups(windows);
    const old = new Map((previous ?? []).map(app => [app.key, app]));
    return next.map(app => {
        const stable = old.get(app.key);
        return stable ? Object.assign(stable, app) : app;
    });
}

function dockItems(pinned, running) {
    const active = new Map((running ?? []).map(app => [app.key, app]));
    const pins = (pinned ?? []).map(pin => {
        const app = active.get(pin.id);
        return { key: pin.id, id: pin.id, label: app?.label ?? pin.name ?? pin.id, icon: app?.icon ?? pin.icon ?? pin.id, windows: app?.windows ?? [], pinned: true };
    });
    const pinnedIds = new Set(pins.map(app => app.key));
    return { pinned: pins, running: (running ?? []).filter(app => !pinnedIds.has(app.key)).map(app => Object.assign(app, { pinned: false })) };
}

function desktopKey(id) {
    return "desktop:" + id;
}

function pinIds(value) {
    if (!Array.isArray(value)) return [];
    return [...new Set(value.filter(id => typeof id === "string" && /^[A-Za-z0-9_.+-]+$/.test(id)))];
}

// `shown` lists the pins the Dock displays; a move skips the hidden ones.
function changePin(pins, id, operation, shown) {
    const next = pinIds(pins);
    const index = next.indexOf(id);
    if (operation === "add") return pinIds(next.concat(id));
    if (index < 0) return next;
    if (operation === "remove") next.splice(index, 1);
    const step = operation === "left" ? -1 : operation === "right" ? 1 : 0;
    let destination = index + step;
    while (step && shown && destination >= 0 && destination < next.length && !shown.includes(next[destination]))
        destination += step;
    if (destination !== index && destination >= 0 && destination < next.length) {
        next.splice(index, 1);
        next.splice(destination, 0, id);
    }
    return next;
}

function indexOf(model, key) {
    for (let i = 0; i < model.count; i++)
        if (model.get(i).appKey === key) return i;
    return -1;
}

function reconcile(model, applications) {
    const keys = new Set(applications.map(app => app.key));
    for (let i = model.count - 1; i >= 0; i--)
        if (!keys.has(model.get(i).appKey)) model.remove(i);
    for (let i = 0; i < applications.length; i++) {
        const app = applications[i];
        const roles = { appKey: app.key, label: app.label, iconName: app.icon,
            desktopId: app.desktopId, windowJson: JSON.stringify(app.windows), pinned: app.pinned === true };
        const current = indexOf(model, app.key);
        if (current < 0) {
            model.insert(i, roles);
            continue;
        }
        if (current !== i) model.move(current, i, 1);
        const row = model.get(i);
        for (const role of Object.keys(roles))
            if (row[role] !== roles[role]) model.setProperty(i, role, roles[role]);
    }
}

function moveKey(order, key, destination) {
    const next = [...order];
    const index = next.indexOf(key);
    if (index < 0 || destination < 0 || destination >= next.length) return next;
    next.splice(index, 1);
    next.splice(destination, 0, key);
    return next;
}

function movePin(pins, id, destination) {
    return moveKey(pinIds(pins), id, destination);
}

// Rows an item can be dragged over: pinned items among pinned items, running
// ones among running ones. Docklets keep their place.
function dragRange(model, index) {
    const group = i => {
        const row = model.get(i);
        return row.appKey.startsWith("docklet:") ? "docklet" : row.pinned ? "pinned" : "running";
    };
    if (index < 0 || index >= model.count || group(index) === "docklet") return null;
    let first = index;
    let last = index;
    while (first > 0 && group(first - 1) === group(index)) first--;
    while (last + 1 < model.count && group(last + 1) === group(index)) last++;
    return { first, last };
}

// Presentation filters must never be passed as the known window list.
function activation(windows, output, policy, supportsNewWindow) {
    const local = windows.filter(window => window.output === output && window.current_workspace === true);
    if (!windows.length) return {kind: "launch"};
    if (!local.length && policy === "new_window")
        return supportsNewWindow ? {kind: "new"} : {kind: "unavailable", windows};
    return {kind: "existing", windows: local.length ? local : windows,
        move: !local.length && policy === "move", toggle: local.length > 0};
}

function contextMenuItems(state) {
    const items = [{id: "settings"}];
    if (state.launchable) items.push({id: "open"});
    if (!state.locked && (state.pinned || state.launchable))
        items.push({id: state.pinned ? "unpin" : "pin"});
    if (state.pinned && !state.locked) {
        items.push({id: "move_left"});
        items.push({id: "move_right"});
    }
    if (state.remoteWindows.length) {
        items.push({id: "switch_workspace"});
        items.push({id: "move_workspace"});
    }
    if (state.knownWindows.length) items.push({id: "show_windows"});
    if (state.windows.some(window => !window.minimized)) items.push({id: "minimize"});
    if (state.windows.some(window => window.minimized)) items.push({id: "restore"});
    if (state.windows.length === 1 && !state.windows[0].minimized) items.push({id: "maximize"});
    if (state.windows.length === 1) items.push({id: "close"});
    if (state.windows.length === 1 && !state.windows[0].active && !state.windows[0].minimized)
        items.push({id: "focus"});
    if (state.windows.length > 1) items.push({id: "close_all"});
    if (state.newWindowAction) items.push({id: "new_window", action: state.newWindowAction});
    for (const action of state.desktopActions) {
        if (action !== state.newWindowAction && action.command.length)
            items.push({id: "desktop_action", action});
    }
    return items;
}
