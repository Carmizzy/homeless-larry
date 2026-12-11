"""Create review media from Godot's own MJPEG AVI capture, without an encoder install."""
from io import BytesIO
from pathlib import Path
import struct

from PIL import Image, ImageOps


ROOT = Path(__file__).resolve().parents[1]
ARTIFACTS = ROOT / "artifacts"


def video_frames(data: bytes, start: int = 0, end: int | None = None):
    end = len(data) if end is None else min(end, len(data))
    offset = start
    while offset + 8 <= end:
        kind = data[offset:offset + 4]
        size = struct.unpack_from("<I", data, offset + 4)[0]
        payload = offset + 8
        stop = min(payload + size, end)
        if kind in (b"RIFF", b"LIST") and payload + 4 <= stop:
            yield from video_frames(data, payload + 4, stop)
        elif kind in (b"00dc", b"00db"):
            with Image.open(BytesIO(data[payload:stop])) as frame:
                yield frame.convert("RGB")
        offset = payload + size + (size & 1)


def main():
    frames = list(video_frames((ARTIFACTS / "rustwater-animation.avi").read_bytes()))
    if len(frames) != 180:
        raise RuntimeError(f"Expected 180 native-rendered frames, found {len(frames)}")
    sampled = [frame.resize((640, 360), Image.Resampling.LANCZOS) for frame in frames[::2]]
    palette = sampled[0].quantize(colors=192, method=Image.Quantize.MEDIANCUT)
    animation = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in sampled]
    animation[0].save(
        ARTIFACTS / "rustwater-animation.gif", save_all=True,
        append_images=animation[1:], duration=67, loop=0, optimize=False,
    )
    sheet = Image.new("RGB", (1280, 1080), "#172129")
    for slot, index in enumerate((15, 50, 90, 115, 140, 170)):
        frame = ImageOps.fit(frames[index], (640, 360), method=Image.Resampling.LANCZOS)
        sheet.paste(frame, (slot % 2 * 640, slot // 2 * 360))
    sheet.save(ARTIFACTS / "rustwater-animation-frames.png")
    print(f"REVIEW ANIMATION: {len(frames)} native frames; GIF and six-frame sheet saved")


if __name__ == "__main__":
    main()
