"""Compose untouched native 3D captures into a static design review sheet."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "artifacts" / "larry-scruffy-charm"


def font(size, bold=False):
    return ImageFont.truetype(str(Path("C:/Windows/Fonts") / ("segoeuib.ttf" if bold else "segoeui.ttf")), size)


def main():
    sheet = Image.new("RGB", (1520, 776), "#13292e")
    draw = ImageDraw.Draw(sheet)
    draw.text((30, 19), "LARRY / SCRUFFY CHARM", font=font(30, True), fill="#e7d9bb")
    draw.text((32, 62), "Pixel arcade revision  /  crisp low-resolution rendering  /  real 3D character", font=font(17), fill="#a5b7ac")
    for index, (name, label) in enumerate((("front", "01  FRONT"), ("three-quarter", "02  THREE-QUARTER"), ("side", "03  SIDE"), ("back", "04  BACK"))):
        x = 30 + index * 375
        draw.text((x, 105), label, font=font(15, True), fill="#d0ceb4")
        with Image.open(OUTPUT / f"{name}.png") as capture:
            sheet.paste(capture.convert("RGB").crop((465, 85, 815, 662)), (x, 136))
        draw.rectangle((x - 1, 135, x + 350, 713), outline="#395153", width=1)
    draw.text((32, 738), "Rounded face  ·  heavy eyelids  ·  sculpted black hair and beard  ·  torn cream tee  ·  cuffed denim  ·  bare feet  ·  olive pack", font=font(16), fill="#b7c5b6")
    destination = OUTPUT / "design-review.png"
    sheet.save(destination)
    print(f"Larry 3D review: {destination}")


if __name__ == "__main__":
    main()
