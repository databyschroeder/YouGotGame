from PIL import Image
import os

SRC = r"C:\Users\jacki\.cursor\projects\c-Users-jacki-code-YouGotGame\assets"
DST = r"C:\Users\jacki\code\YouGotGame\assets"


def chroma(name: str) -> None:
    im = Image.open(os.path.join(SRC, name)).convert("RGBA")
    px = im.load()
    width, height = im.size
    for y in range(height):
        for x in range(width):
            r, g, b, a = px[x, y]
            if g > 40 and g > r + 22 and g > b + 22:
                px[x, y] = (r, g, b, 0)
            elif g > 30 and g > r + 12 and g > b + 12:
                fade = max(0, 255 - int((g - max(r, b)) * 4))
                px[x, y] = (r, min(g, max(r, b) + 8), b, fade)
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    out = os.path.join(DST, name.replace(".jpg", ".png"))
    im.save(out)
    print(name, im.size)


def copy_bg(name: str) -> None:
    im = Image.open(os.path.join(SRC, name)).convert("RGB")
    out = os.path.join(DST, name.replace(".jpg", ".png"))
    im.save(out)
    print(name, im.size)


def _row_stats(im: Image.Image, y: int) -> tuple[float, float, float]:
    px = im.load()
    width, _height = im.size
    total = 0.0
    total_sq = 0.0
    grayish = 0
    for x in range(width):
        r, g, b = px[x, y][:3]
        value = (r + g + b) / 3.0
        total += value
        total_sq += value * value
        if abs(r - g) < 12 and abs(g - b) < 12:
            grayish += 1
    mean = total / width
    variance = max(0.0, total_sq / width - mean * mean)
    return mean, variance ** 0.5, grayish / width


def crop_content_band(name: str, min_std: float, max_gray: float) -> None:
    im = Image.open(os.path.join(SRC, name)).convert("RGB")
    _width, height = im.size
    keep = []
    for y in range(height):
        _mean, std, gray_ratio = _row_stats(im, y)
        if std >= min_std and gray_ratio <= max_gray:
            keep.append(y)
    if keep:
        top = max(0, keep[0] - 2)
        bottom = min(height, keep[-1] + 3)
        im = im.crop((0, top, im.size[0], bottom))
    out = os.path.join(DST, name.replace(".jpg", ".png"))
    im.save(out)
    print(name, "cropped", im.size)


def crop_box(name: str, box: tuple[int, int, int, int]) -> None:
    im = Image.open(os.path.join(SRC, name)).convert("RGB")
    im = im.crop(box)
    out = os.path.join(DST, name.replace(".jpg", ".png"))
    im.save(out)
    print(name, "box-cropped", im.size)


def copy_tile(name: str) -> None:
    im = Image.open(os.path.join(SRC, name)).convert("RGB")
    out = os.path.join(DST, name.replace(".jpg", ".png"))
    im.save(out)
    print(name, im.size)


def key_black(name: str, thresh: int = 18) -> None:
    im = Image.open(os.path.join(SRC, name)).convert("RGBA")
    px = im.load()
    width, height = im.size
    for y in range(height):
        for x in range(width):
            r, g, b, a = px[x, y]
            peak = max(r, g, b)
            if peak <= thresh:
                px[x, y] = (r, g, b, 0)
            elif peak <= thresh + 22:
                fade = int((peak - thresh) / 22.0 * 255)
                px[x, y] = (r, g, b, fade)
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    out = os.path.join(DST, name.replace(".jpg", ".png"))
    im.save(out)
    print(name, im.size)


def main() -> None:
    os.makedirs(DST, exist_ok=True)
    for name in [
        "hero_commando.jpg",
        "enemy_rifleman.jpg",
        "enemy_shield.jpg",
        "door_blast.jpg",
        "pickup_smg.jpg",
        "pickup_scatter.jpg",
    ]:
        chroma(name)
    for name in [
        "bg_cave_mouth.jpg",
        "bg_waterfall_cavern.jpg",
        "bg_cave_tunnel.jpg",
        "bg_command_room.jpg",
    ]:
        copy_bg(name)
    crop_content_band("tile_cave_ledge.jpg", min_std=18.0, max_gray=0.72)
    crop_box("tile_metal_platform.jpg", (0, 188, 1280, 575))
    crop_content_band("tile_cave_ground.jpg", min_std=12.0, max_gray=0.95)
    for name in [
        "tile_metal_floor.jpg",
        "tile_rock_wall.jpg",
        "tile_metal_wall.jpg",
        "tile_woods_ground.jpg",
        "ledge_wood.jpg",
        "tile_city_ground.jpg",
        "tile_city_walk.jpg",
        "tile_building_floor.jpg",
    ]:
        copy_tile(name)
    for name in [
        "bg_woods.jpg",
        "bg_creek.jpg",
        "bg_creek_bank.jpg",
        "bg_road.jpg",
        "bg_exit.jpg",
        "bg_cabin.jpg",
        "bg_outskirts.jpg",
        "bg_city.jpg",
        "bg_alley.jpg",
        "bg_lobby.jpg",
        "bg_office.jpg",
    ]:
        copy_bg(name)
    for name in [
        "cover_log.jpg",
        "tree_pine.jpg",
        "pickup_key.jpg",
    ]:
        key_black(name)


if __name__ == "__main__":
    main()
