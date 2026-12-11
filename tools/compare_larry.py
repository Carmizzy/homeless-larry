"""Compose the native before/after Larry renders at one shared 6x pixel scale."""
import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
SCALE = 6
OLD_ROOT = (32, 74)
TALL_ROOT = (32, 102)
BACKGROUND = "#172b33"
PANEL = "#20383e"
BORDER = "#3c5652"
TEXT = "#becbb8"
ACCENT = "#e1c399"


def font(size, bold=False):
    filename = "segoeuib.ttf" if bold else "segoeui.ttf"
    path = Path("C:/Windows/Fonts") / filename
    return ImageFont.truetype(str(path), size) if path.is_file() else ImageFont.load_default(size=size)


def compose(before, after):
    """Align the untouched PNGs by their actor roots; the old image shifts 28px."""
    if before.size != (64, 84) or after.size != (64, 112):
        raise ValueError("Expected old 64x84 and taller 64x112 native renders")
    canvas = Image.new("RGBA", (1120, 968), BACKGROUND)
    draw = ImageDraw.Draw(canvas)
    draw.text((72, 35), "LARRY / PROPORTION REVIEW", font=font(29, bold=True), fill=ACCENT)
    draw.text((72, 82), "Approved clothes and palette retained.", font=font(19), fill=TEXT)
    draw.text((1048, 52), "6\u00d7 NATIVE PIXELS", font=font(15, bold=True), fill="#8da895", anchor="ra")

    baseline = 800
    for left, right, center, label in (
        (72, 544, 308, "Old proportions"),
        (576, 1048, 812, "Taller Larry"),
    ):
        draw.rounded_rectangle((left, 132, right, 870), radius=8, fill=PANEL, outline=BORDER, width=2)
        draw.text((center, 153), label, font=font(25, bold=True), fill=ACCENT, anchor="ma")
        draw.line((left + 26, baseline, right - 26, baseline), fill="#49635e", width=1)

    for sprite, root, center in ((before, OLD_ROOT, 308), (after, TALL_ROOT, 812)):
        enlarged = sprite.convert("RGBA").resize((sprite.width * SCALE, sprite.height * SCALE), Image.Resampling.NEAREST)
        origin = (center - root[0] * SCALE, baseline - root[1] * SCALE)
        canvas.alpha_composite(enlarged, origin)

    draw = ImageDraw.Draw(canvas)
    draw.text((72, 899), "Both figures use the same 6\u00d7 pixel scale and shared ground baseline.", font=font(18), fill=TEXT)
    draw.text((72, 930), "Native game renders \u00b7 nearest-neighbor enlargement", font=font(14), fill="#8da895")
    return canvas.convert("RGB")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--before", type=Path, default=ROOT / "artifacts" / "larry-current-native.png")
    parser.add_argument("--after", type=Path, default=ROOT / "artifacts" / "larry-taller-native.png")
    parser.add_argument("--output", type=Path, default=ROOT / "artifacts" / "larry-height-comparison.png")
    args = parser.parse_args(argv)
    with Image.open(args.before) as before, Image.open(args.after) as after:
        comparison = compose(before, after)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    comparison.save(args.output)
    print(f"LARRY COMPARISON: {args.output} ({comparison.width}x{comparison.height}, {SCALE}x native scale)")


if __name__ == "__main__":
    main()
