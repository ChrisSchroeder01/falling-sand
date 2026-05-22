// Goes around in the horizontal axis to find the closest 'slope' down
// Also treats WATERR/WATERL as passable on the way
fn closestWayDown(x: u32, y: u32, width: u32, height: u32) -> i32 {
    var canMoveLeft = true;
    var canMoveRight = true;

    for (var offset = 1u; offset < width; offset = offset + 1u) {
        let currentLIndex = (width + x - offset) % width;
        let leftCell = getter(currentLIndex, y, width, height);
        let leftPassable = leftCell == EMPTY || leftCell == WATERR || leftCell == WATERL;

        if (canMoveLeft && leftPassable) {
            if (getter(currentLIndex, y + 1u, width, height) == EMPTY) {
                return -i32(currentLIndex);
            }
        }
        if (canMoveLeft && !leftPassable) {
            canMoveLeft = false;
        }

        let currentRIndex = (x + offset) % width;
        let rightCell = getter(currentRIndex, y, width, height);
        let rightPassable = rightCell == EMPTY || rightCell == WATERR || rightCell == WATERL;

        if (canMoveRight && rightPassable) {
            if (getter(currentRIndex, y + 1u, width, height) == EMPTY) {
                return i32(currentRIndex);
            }
        }
        if (canMoveRight && !rightPassable) {
            canMoveRight = false;
        }

        if (!canMoveLeft && !canMoveRight) {
            break;
        }
    }

    return 0;
}

fn waterBehaviour(x: u32, y: u32, width: u32, height: u32) {

    // -------------------------
    // WATER: fall straight down
    // -------------------------
    if (
           exactPattern(x, y, width, height, WATER,  ANY, EMPTY, ANY)
        || exactPattern(x, y, width, height, WATERL, ANY, EMPTY, ANY)
        || exactPattern(x, y, width, height, WATERR, ANY, EMPTY, ANY)
    ) {
        setter(x, y,   width, height, EMPTY);
        setter(x, y+1, width, height, WATER);
        return;
    }

    if (
           exactPattern(x, y, width, height, ANY, WATER,  ANY, EMPTY)
        || exactPattern(x, y, width, height, ANY, WATERL, ANY, EMPTY)
        || exactPattern(x, y, width, height, ANY, WATERR, ANY, EMPTY)
    ) {
        setter(x+1, y,   width, height, EMPTY);
        setter(x+1, y+1, width, height, WATER);
        return;
    }

    // -------------------------
    // WATER: diagonal down
    // -------------------------
    if (exactPattern(x, y, width, height, WATER, EMPTY, NON_EMPTY, EMPTY)) {
        setter(x,   y,   width, height, EMPTY);
        setter(x+1, y+1, width, height, WATER);
        return;
    }

    if (exactPattern(x, y, width, height, EMPTY, WATER, EMPTY, NON_EMPTY)) {
        setter(x+1, y,   width, height, EMPTY);
        setter(x,   y+1, width, height, WATER);
        return;
    }

    // -------------------------
    // WATER: search horizontally
    // -------------------------
    if (exactPattern(x, y, width, height, WATER, EMPTY, NON_EMPTY, NON_EMPTY)) {
        if (closestWayDown(x, y, width, height) > 0) {
            setter(x,   y, width, height, EMPTY);
            setter(x+1, y, width, height, WATERR);
            return;
        }
    }

    if (exactPattern(x, y, width, height, EMPTY, WATER, NON_EMPTY, NON_EMPTY)) {
        if (closestWayDown(x+1, y, width, height) < 0) {
            setter(x+1, y, width, height, EMPTY);
            setter(x,   y, width, height, WATERL);
            return;
        }
    }

    if (exactPattern(x, y, width, height, EMPTY, EMPTY, WATER, EMPTY)) {
        if (closestWayDown(x, y+1, width, height) > 0) {
            setter(x,   y+1, width, height, EMPTY);
            setter(x+1, y+1, width, height, WATER);
            return;
        }
    }

    if (exactPattern(x, y, width, height, EMPTY, EMPTY, EMPTY, WATER)) {
        if (closestWayDown(x+1, y+1, width, height) < 0) {
            setter(x+1, y+1, width, height, EMPTY);
            setter(x,   y+1, width, height, WATER);
            return;
        }
    }

    // -------------------------
    // WATERR: move right
    // -------------------------
    // Continue moving right if the path is clear
    if (exactPattern(x, y, width, height, WATERR, EMPTY, NON_EMPTY, ANY)) {
        setter(x,   y, width, height, EMPTY);
        setter(x+1, y, width, height, WATERR);
        return;
    }

    // Blocked right or floating with nothing below — revert to WATER
    if (
           exactPattern(x, y, width, height, WATERR, NON_EMPTY, ANY, ANY)
        || exactPattern(x, y, width, height, WATERR, EMPTY,     EMPTY, EMPTY)
    ) {
        setter(x, y, width, height, WATER);
        return;
    }

    // WATERR in bottom-left slot moving right along the floor
    if (exactPattern(x, y, width, height, EMPTY, EMPTY, WATERR, EMPTY)) {
        setter(x,   y+1, width, height, EMPTY);
        setter(x+1, y+1, width, height, WATERR);
        return;
    }

    // WATERR in bottom-left, blocked — revert
    if (exactPattern(x, y, width, height, EMPTY, ANY, WATERR, NON_EMPTY)) {
        setter(x, y+1, width, height, WATER);
        return;
    }

    // -------------------------
    // WATERL: move left
    // -------------------------
    // Continue moving left if the path is clear
    if (exactPattern(x, y, width, height, EMPTY, WATERL, ANY, NON_EMPTY)) {
        setter(x+1, y, width, height, EMPTY);
        setter(x,   y, width, height, WATERL);
        return;
    }

    // Blocked left or floating — revert to WATER
    if (
           exactPattern(x, y, width, height, NON_EMPTY, WATERL, ANY, ANY)
        || exactPattern(x, y, width, height, EMPTY,     WATERL, EMPTY, EMPTY)
    ) {
        setter(x+1, y, width, height, WATER);
        return;
    }

    // WATERL in bottom-right slot moving left along the floor
    if (exactPattern(x, y, width, height, EMPTY, EMPTY, EMPTY, WATERL)) {
        setter(x+1, y+1, width, height, EMPTY);
        setter(x,   y+1, width, height, WATERL);
        return;
    }

    // WATERL in bottom-right, blocked — revert
    if (exactPattern(x, y, width, height, ANY, EMPTY, NON_EMPTY, WATERL)) {
        setter(x+1, y+1, width, height, WATER);
        return;
    }
}