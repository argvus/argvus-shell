// StatusNotifier IDs and Wayland app IDs often differ only in punctuation or
// a reverse-domain prefix (for example TelegramDesktop and org.telegram.desktop).
function normalize(value) {
    return String(value || "").toLowerCase().replace(/^(org|com|io|net)\./, "").replace(/[^a-z0-9]/g, "");
}

function find(id, windows) {
    const target = normalize(id);
    if (!target)
        return null;
    const matches = (windows || []).filter(window => {
        const ipc = window.lastIpcObject || {};
        return [window.wayland?.appId, ipc.class, ipc.initialClass]
            .some(value => normalize(value) === target);
    });
    // Do not switch to an arbitrary application when the identifier is shared.
    if (matches.length === 1)
        return matches[0];
    return matches.find(window => window.activated) || null;
}
