from PIL import Image
import os

SRC = r"C:\Users\jacki\.cursor\projects\c-Users-jacki-code-YouGotGame\assets"
DST = r"C:\Users\jacki\code\YouGotGame\assets"

SETS = [
    ("crew_0", "crew_a.jpg", "crew_a_walk.jpg"),
    ("crew_1", "crew_b.jpg", "crew_b_walk.jpg"),
    ("crew_2", "crew_c.jpg", "crew_c_walk.jpg"),
]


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
            elif g > 36 and g > r + 10 and g > b + 10:
                px[x, y] = (0, 0, 0, 0)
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


def fit_height(im: Image.Image, height: int) -> Image.Image:
    if im.height == height:
        return im
    width = max(1, round(im.width * height / im.height))
    return im.resize((width, height), Image.Resampling.LANCZOS)


def place(im: Image.Image, canvas_w: int, canvas_h: int) -> Image.Image:
    canvas = Image.new("RGBA", (canvas_w, canvas_h), (0, 0, 0, 0))
    x = (canvas_w - im.width) // 2
    y = canvas_h - im.height
    canvas.paste(im, (x, y), im)
    return canvas


def main() -> None:
    os.makedirs(DST, exist_ok=True)
    for name, stand_name, walk_name in SETS:
        stand = key(os.path.join(SRC, stand_name))
        walk = fit_height(key(os.path.join(SRC, walk_name)), stand.height)
        canvas_w = max(stand.width, walk.width) + 8
        canvas_h = stand.height
        stand_out = place(stand, canvas_w, canvas_h)
        walk_out = place(walk, canvas_w, canvas_h)
        stand_path = os.path.join(DST, name + ".png")
        walk_path = os.path.join(DST, name + "_walk.png")
        stand_out.save(stand_path)
        walk_out.save(walk_path)
        print(name, stand_out.size, walk_out.size)


if __name__ == "__main__":
    main()
