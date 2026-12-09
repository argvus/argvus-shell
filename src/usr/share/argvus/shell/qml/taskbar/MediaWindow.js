// Match only the player represented by the visible media button.
function normalize(value) {
    return String(value || "").toLowerCase().replace(/^org\.mpris\.mediaplayer2\./, "")
        .replace(/\.desktop$/, "");
}

function browserFamily(value) {
    if (/firefox/.test(value)) return "firefox";
    // Chromium-based browsers can publish the generic "chromium" MPRIS name.
    if (/brave|vivaldi|opera|edge|chromium|chrome/.test(value)) return "chromium";
    return "";
}

function matches(appId, windowTitle, service, desktopEntry, trackTitle) {
    const app = normalize(appId);
    const player = normalize(service);
    const desktop = normalize(desktopEntry);
    if (!app || !player) return false;

    const playerBrowser = browserFamily(player) || browserFamily(desktop);
    if (playerBrowser) {
        const track = String(trackTitle || "").trim().toLowerCase();
        return browserFamily(app) === playerBrowser && track.length > 0
            && String(windowTitle || "").toLowerCase().includes(track);
    }

    if (browserFamily(app)) return false;
    const serviceName = player.split(".")[0];
    const identifiers = [desktop, serviceName].filter(Boolean);
    return identifiers.some(id => app === id || app.endsWith("." + id)
        || (id === "spotify" && app === "com.spotify.client"));
}

// Returns the toplevel that hosts the player: the active one when it is a match,
// otherwise the first match. Returns null when no window belongs to the player.
function findWindow(windows, service, desktopEntry, trackTitle) {
    const candidates = (windows || []).filter(window =>
        matches(window.wayland?.appId, window.title, service, desktopEntry, trackTitle));
    return candidates.find(window => window.activated) ?? candidates[0] ?? null;
}

function displayTitle(title, submap, mediaWindowFocused) {
    const shownTitle = mediaWindowFocused ? "" : String(title || "");
    const prefix = submap ? "[ " + String(submap).slice(0, 20) + " ]" : "";
    const truncated = shownTitle.slice(0, 50) + (shownTitle.length > 50 ? "…" : "");
    return prefix && truncated ? prefix + " " + truncated : prefix || truncated;
}
