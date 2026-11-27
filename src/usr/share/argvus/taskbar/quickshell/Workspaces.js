// Merge live workspaces with origins retained by the window service.
function entries(workspaces, minimized, output) {
    const result = [];
    const names = new Set();
    for (const workspace of workspaces) {
        if (!workspace || !workspace.name || workspace.name.startsWith("special:") || workspace.monitor?.name !== output)
            continue;
        result.push({ name: workspace.name, live: workspace });
        names.add(workspace.name);
    }
    for (const origin of minimized) {
        if (origin.output !== output || !origin.name || origin.name.startsWith("special:") || names.has(origin.name))
            continue;
        result.push({ name: origin.name, live: null });
        names.add(origin.name);
    }
    return result.sort((a, b) => a.name.localeCompare(b.name, undefined, { numeric: true }));
}
