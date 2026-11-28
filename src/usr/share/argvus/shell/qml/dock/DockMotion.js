.pragma library

function scale(pointer, center, pitch, radius, strength) {
    const distance = Math.min(1, Math.abs(pointer - center) / (pitch * radius));
    return 1 + (strength - 1) * (1 + Math.cos(Math.PI * distance)) / 2;
}
