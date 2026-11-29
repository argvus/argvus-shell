// Merge live workspaces with origins retained by the window service.
function entries(workspaces, minimized, output, projects) {
    const result = [];
    const indexes = new Map();
    for (const workspace of workspaces) {
        if (!workspace || !workspace.name || workspace.name.startsWith("special:") || workspace.monitor?.name !== output)
            continue;
        indexes.set(workspace.name, result.length);
        result.push({ name: workspace.name, live: workspace, hasMinimized: false });
    }
    for (const origin of minimized) {
        if (origin.output !== output || !origin.name || origin.name.startsWith("special:"))
            continue;
        const index = indexes.get(origin.name);
        if (index !== undefined) {
            result[index].hasMinimized = true;
            continue;
        }
        indexes.set(origin.name, result.length);
        result.push({ name: origin.name, live: null, hasMinimized: true });
    }
    return result.sort((a, b) => {
        const aProject = Object.prototype.hasOwnProperty.call(projects, a.name);
        const bProject = Object.prototype.hasOwnProperty.call(projects, b.name);
        if (aProject !== bProject)
            return aProject ? -1 : 1;
        return a.name.localeCompare(b.name, undefined, { numeric: true });
    });
}

// A minimized-only workspace can be absent from Hyprland's live workspace
// model. Focus its taskbar monitor before activating it so the dispatch does
// not accidentally target whichever monitor happened to be focused before.
function activationCommand(name, output) {
    const safeToken = value => typeof value === "string" && value.length > 0
        && !/[;,\s"'\\]/.test(value);
    if (!safeToken(name) || !safeToken(output))
        return [];
    const workspace = /^\d+$/.test(name) ? name : "name:" + name;
    return ["hyprctl", "--batch", "dispatch hl.dsp.focus({monitor=" + JSON.stringify(output)
        + "}); dispatch hl.dsp.focus({workspace=" + JSON.stringify(workspace) + "})"];
}
