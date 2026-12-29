.pragma library

function scale(pointer, center, pitch, radius, strength) {
    const distance = Math.min(1, Math.abs(pointer - center) / (pitch * radius));
    return 1 + (strength - 1) * (1 + Math.cos(Math.PI * distance)) / 2;
}

// Lays out the whole row in one pass, so icon sizes, positions and the row
// origin always belong to the same frame.
//
// state: count, baseSize, gap (added to each icon along the axis), spacing,
// start (row start at rest), pointer (row coordinates), radius, strength,
// amount (0 at rest, 1 fully magnified), minimum and maximum (axis limits),
// anchored (false keeps the start fixed, for a scrolling row).
// Positions are relative to the returned origin.
function layout(state) {
    const pitch = state.baseSize + state.gap + state.spacing;
    const firstCenter = (state.baseSize + state.gap) / 2;
    const sizes = [];
    const positions = [];
    let length = 0;
    for (let i = 0; i < state.count; i++) {
        const magnified = state.amount > 0
            ? scale(state.pointer, state.start + firstCenter + i * pitch, pitch, state.radius, state.strength) : 1;
        const size = state.baseSize * (1 + (magnified - 1) * state.amount);
        if (i > 0) length += state.spacing;
        sizes.push(size);
        positions.push(length);
        length += size + state.gap;
    }
    let origin = state.start;
    if (state.anchored && state.count > 0 && state.amount > 0) {
        // Keep the magnified row under the pointer.
        const index = Math.max(0, Math.min(state.count - 1, (state.pointer - state.start - firstCenter) / pitch));
        const left = Math.floor(index);
        const right = Math.ceil(index);
        const center = i => positions[i] + (sizes[i] + state.gap) / 2;
        const visual = center(left) + (center(right) - center(left)) * (index - left);
        origin = Math.max(state.minimum, Math.min(state.maximum - length,
            state.start + firstCenter + index * pitch - visual));
    }
    return { sizes, positions, origin, length };
}

// Slot shown by the row at `index` while `from` is dragged over `to`.
function dragSlot(index, from, to) {
    if (from < 0 || index === from) return index;
    if (from < index && index <= to) return index - 1;
    if (to <= index && index < from) return index + 1;
    return index;
}
