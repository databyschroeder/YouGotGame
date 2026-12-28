from PIL import Image
import os

SRC = r"C:\Users\jacki\.cursor\projects\c-Users-jacki-code-YouGotGame\assets"
DST = r"C:\Users\jacki\code\YouGotGame\assets"

# Walk order: stride, rear boot lifted, feet together, front boot reaching.
# The rear-boot frames are a low step, not a kick.
SETS = {
    "hero_walk": [
        "hero_cycle_0.jpg",
        "hero_cycle_1.jpg",
        "hero_cycle_pass2.jpg",
        "hero_cycle_3.jpg",
    ],
    "rifle_walk": [
        "rifle_cycle_0.jpg",
        "rifle_cycle_swing_sheet.jpg",
        "rifle_cycle_2.jpg",
        "rifle_cycle_1b-2.jpg",
    ],
    "shield_walk": [
        "shield_cycle_0-2.jpg",
        "shield_cycle_swing_sheet.jpg",
        "shield_cycle_2.jpg",
        "shield_cycle_1-2.jpg",
    ],
}

# Top-right panel of each sheet is the low rear-boot step.
SHEET_CROPS = {
    "rifle_cycle_swing_sheet.jpg": "rifle_cycle_sheet.jpg",
    "shield_cycle_swing_sheet.jpg": "shield_cycle_sheet.jpg",
}


def key(path: str) -> Image.Image:
    im = Image.open(path).convert("RGBA")
    px = im.load()
    width, height = im.size
    for y in range(height):
        for x in range(width):
            r, g, b, a = px[x, y]
            if g > 110 and g > r + 32 and g > b + 32:
                px[x, y] = (0, 0, 0, 0)
            elif g > 70 and g > r + 14 and g > b + 14:
                px[x, y] = (r, min(g, max(r, b) + 4), b, a)
    # Dark green fringe sits on the outline after the bright key.
    px = im.load()
    near_clear = [[False] * width for _ in range(height)]
    for y in range(height):
        for x in range(width):
            if px[x, y][3] >= 8:
                continue
            for dy in range(-2, 3):
                for dx in range(-2, 3):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < width and 0 <= ny < height:
                        near_clear[ny][nx] = True
    for y in range(height):
        for x in range(width):
            r, g, b, a = px[x, y]
            if a < 8 or not near_clear[y][x]:
                continue
            if g > r + 4 and g > b + 4:
                if g > r + 12 and g > b + 12:
                    px[x, y] = (0, 0, 0, 0)
                else:
                    px[x, y] = (r, max(r, b), b, a)
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    return im


def opaque_bounds(im: Image.Image) -> tuple[int, int, int, int]:
    px = im.load()
    width, height = im.size
    min_x, min_y, max_x, max_y = width, height, 0, 0
    for y in range(height):
        for x in range(width):
            if px[x, y][3] > 24:
                min_x = min(min_x, x)
                min_y = min(min_y, y)
                max_x = max(max_x, x)
                max_y = max(max_y, y)
    return min_x, min_y, max_x, max_y


def torso_center(im: Image.Image) -> float:
    px = im.load()
    width, height = im.size
    _min_x, min_y, _max_x, max_y = opaque_bounds(im)
    top = min_y + int((max_y - min_y) * 0.28)
    bottom = min_y + int((max_y - min_y) * 0.52)
    total = 0
    count = 0
    for y in range(top, max(top + 1, bottom)):
        for x in range(width):
            if px[x, y][3] > 24:
                total += x
                count += 1
    if count == 0:
        return width * 0.5
    return total / count


def place_set(prefix: str, names: list[str]) -> None:
    keyed = [key(os.path.join(SRC, name)) for name in names]
    # Match body height so a lifted boot does not shrink the figure.
    target_h = 520
    scaled = []
    for im in keyed:
        _min_x, min_y, _max_x, max_y = opaque_bounds(im)
        body_h = max(1, max_y - min_y + 1)
        scale = target_h / body_h
        size = (max(1, int(im.width * scale)), max(1, int(im.height * scale)))
        scaled.append(im.resize(size, Image.Resampling.LANCZOS))

    centers = [torso_center(im) for im in scaled]
    bottoms = [opaque_bounds(im)[3] for im in scaled]
    left_span = max(centers)
    right_span = max(im.width - centers[i] for i, im in enumerate(scaled))
    canvas_w = int(left_span + right_span) + 16
    canvas_h = target_h + 12
    for index, im in enumerate(scaled):
        canvas = Image.new("RGBA", (canvas_w, canvas_h), (0, 0, 0, 0))
        x = int(round(canvas_w * 0.5 - centers[index]))
        y = int(round((canvas_h - 6) - bottoms[index]))
        canvas.alpha_composite(im, (x, y))
        out = os.path.join(DST, "%s_%d.png" % (prefix, index))
        canvas.save(out)
        print(prefix, index, canvas.size)


def crop_sheet_panel(sheet_name: str, out_name: str) -> None:
    sheet = Image.open(os.path.join(SRC, sheet_name)).convert("RGB")
    width, height = sheet.size
    # Top-right figure, inset so the neighboring panel does not leak in.
    panel = sheet.crop((width // 2 + 8, 8, width - 8, height // 2 - 8))
    panel.save(os.path.join(SRC, out_name), quality=95)
    print("cropped", out_name, panel.size)


def main() -> None:
    for out_name, sheet_name in SHEET_CROPS.items():
        crop_sheet_panel(sheet_name, out_name)
    for prefix, names in SETS.items():
        place_set(prefix, names)


if __name__ == "__main__":
    main()
