"""Build the opposite-boot walk frames from the existing step frames.

Frames 0-3 are one step. Frames 4-7 are the next step, with the legs mirrored
so the other boot leads. The torso stays facing forward.
"""

from PIL import Image
import os

DST = os.path.join(os.path.dirname(__file__), "..", "assets")


def opposite(src_name: str, dst_name: str, cut_ratio: float) -> None:
	src = os.path.join(DST, src_name)
	im = Image.open(src).convert("RGBA")
	width, height = im.size
	cut = int(height * cut_ratio)
	top = im.crop((0, 0, width, cut))
	legs = im.crop((0, cut, width, height)).transpose(Image.FLIP_LEFT_RIGHT)
	out = Image.new("RGBA", (width, height), (0, 0, 0, 0))
	out.paste(top, (0, 0))
	out.paste(legs, (0, cut), legs)
	out.save(os.path.join(DST, dst_name))
	print(dst_name, im.size, "cut", cut)


def main() -> None:
	for prefix, cut in (("hero_walk", 0.48), ("rifle_walk", 0.50)):
		for i in range(4):
			opposite("%s_%d.png" % (prefix, i), "%s_%d.png" % (prefix, i + 4), cut)


if __name__ == "__main__":
	main()
