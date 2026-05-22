fn matchCell(actual: u32, expected: u32) -> bool {
    if (expected == ANY)       { return true; }
    if (expected == NON_EMPTY) { return actual != EMPTY; }
    return actual == expected;
}

fn hasPattern(x:u32, y:u32, width: u32, height: u32, id:u32) -> bool {
    let topLeft = getter(x, y, width, height);
    let topRight = getter(x+1, y, width, height);
    let bottomLeft = getter(x, y+1, width, height);
    let bottomRight = getter(x+1, y+1, width, height);

    if(
        matchCell(topLeft, id) || matchCell(topRight, id) || matchCell(bottomLeft, id) || matchCell(bottomRight, id)
    ) {
        return true;
    }
    return false;
}

fn exactPattern(x: u32, y: u32, width: u32, height: u32,
                topLeftId: u32, topRightId: u32,
                bottomLeftId: u32, bottomRightId: u32) -> bool {
    return matchCell(getter(x,   y,   width, height), topLeftId)
        && matchCell(getter(x+1, y,   width, height), topRightId)
        && matchCell(getter(x,   y+1, width, height), bottomLeftId)
        && matchCell(getter(x+1, y+1, width, height), bottomRightId);
}

fn empty(x: u32, y: u32, width: u32, height: u32) -> bool {
    return exactPattern(x, y, width, height, EMPTY, EMPTY, EMPTY, EMPTY);
}