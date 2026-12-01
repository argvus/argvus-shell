// Merge live workspaces with origins retained by the window service.
function entries(workspaces, minimized, output) {
    const result = [];
    const indexes = new Map();
    for (const workspace of workspaces) {
        if (!workspace || !workspace.name || workspace.name.startsWith("special:") || (output && workspace.monitor?.name !== output))
            continue;
        indexes.set(workspace.name, result.length);
        result.push({ name: workspace.name, live: workspace, output: workspace.monitor?.name, hasMinimized: false });
    }
    for (const origin of minimized) {
        if ((output && origin.output !== output) || !origin.name || origin.name.startsWith("special:"))
            continue;
        const index = indexes.get(origin.name);
        if (index !== undefined) {
            result[index].hasMinimized = true;
            continue;
        }
        indexes.set(origin.name, result.length);
        result.push({ name: origin.name, live: null, output: origin.output, hasMinimized: true });
    }
    return result.sort((a, b) => a.name.localeCompare(b.name, undefined, { numeric: true }));
}

function isProject(projects, name) {
    return Object.prototype.hasOwnProperty.call(projects, name)
        && typeof projects[name]?.label === "string" && projects[name].label !== "";
}

function workspaceLabel(name, active, projects) {
    return active && isProject(projects, name) ? projects[name].label : name;
}

function shouldShowWorkspace(entry, projects) {
    return !isProject(projects, entry.name) || entry.live?.active === true;
}

function projectEntries(workspaces, minimized, projects) {
    return entries(workspaces, minimized, "").filter(entry => isProject(projects, entry.name))
        .map(entry => {
            const { label, tooltip } = projects[entry.name];
            const details = typeof tooltip === "string" && tooltip.startsWith(label + "\n")
                ? tooltip.slice(label.length + 1) : "";
            return Object.assign({}, entry, { label, details });
        }).sort((a, b) => a.label.localeCompare(b.label) || a.details.localeCompare(b.details)
            || a.name.localeCompare(b.name));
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
