.pragma library

function placement(vertical, atLeft, atTop, gap, anchorWidth, anchorHeight, popupWidth, popupHeight) {
    if (vertical) {
        return {
            x: atLeft ? anchorWidth + gap : -popupWidth - gap,
            y: (anchorHeight - popupHeight) / 2
        };
    }
    return {
        x: (anchorWidth - popupWidth) / 2,
        y: atTop ? anchorHeight + gap : -popupHeight - gap
    };
}
