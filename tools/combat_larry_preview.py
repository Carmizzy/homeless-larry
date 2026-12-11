"""Compose a close combat review from untouched native Godot capture frames."""
import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
CROP = (185, 205, 440, 468)
SCALE = 2
FPS = 24


def font(size, bold=False):
    path = Path("C:/Windows/Fonts") / ("segoeuib.ttf" if bold else "segoeui.ttf")
    return ImageFont.truetype(str(path), size) if path.is_file() else ImageFont.load_default(size=size)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=ROOT / "artifacts/action-frames")
    parser.add_argument("--output", type=Path, default=ROOT / "artifacts/larry-combat-preview.gif")
    args = parser.parse_args()
    catalog = {clip["id"]: clip for clip in json.loads((args.source / "manifest.json").read_text())}
    clips = [("jab_combo", "Two quick jabs"), ("kick", "Kick")]
    tile = ((CROP[2] - CROP[0]) * SCALE, (CROP[3] - CROP[1]) * SCALE)
    native = {}
    for ident, _ in clips:
        if catalog[ident]["fps"] != FPS:
            raise ValueError("Preview expects the native 24fps captures")
        native[ident] = []
        for index in range(catalog[ident]["frames"]):
            with Image.open(args.source / ident / f"{index:03}.png") as image:
                native[ident].append(image.convert("RGB").crop(CROP).resize(tile, Image.Resampling.NEAREST))
    frames = []
    for index in range(FPS * 3):
        frame = Image.new("RGB", (tile[0] * 2 + 72, tile[1] + 124), "#172b33")
        draw = ImageDraw.Draw(frame)
        for column, (ident, label) in enumerate(clips):
            x = 24 + column * (tile[0] + 24)
            draw.text((x, 18), label, fill="#e1c399", font=font(26, True))
            count = len(native[ident])
            # Two full cycles include every contact and recovery frame; then
            # hold the recovered pose so the three-second loop closes at rest.
            source_index = index % count if index < count * 2 else count - 1
            frame.paste(native[ident][source_index], (x, 64))
        draw.text((24, tile[1] + 83), "TALLER LARRY  /  NATIVE GAME CAPTURE  /  NORMAL SPEED", font=font(17), fill="#9bb19e")
        frames.append(frame)
    palette = Image.new("RGB", (frames[0].width * 3, frames[0].height))
    for slot, index in enumerate((0, 3, 7)):
        palette.paste(frames[index], (slot * frames[0].width, 0))
    palette = palette.quantize(colors=192, method=Image.Quantize.MEDIANCUT)
    animation = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
    ticks = [round(index * 100 / FPS) for index in range(len(frames) + 1)]
    delays = [(ticks[index + 1] - ticks[index]) * 10 for index in range(len(frames))]
    args.output.parent.mkdir(parents=True, exist_ok=True)
    animation[0].save(args.output, save_all=True, append_images=animation[1:], duration=delays, loop=0, optimize=False)
    frames[3].save(args.output.with_suffix(".png"))
    print(f"COMBAT PREVIEW: {args.output}; {len(frames)} native-timed frames; {sum(delays)}ms")


if __name__ == "__main__":
    main()
