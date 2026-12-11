"""Package untouched native 3D movement renders into GIFs and pose sheets."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from review_animation import video_frames

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "artifacts/larry-3d-movement"
SOURCE = OUTPUT / "frames"
LABELS = {"idle": "Unsteady idle", "walk": "Drunken walk", "run": "Drunken run", "jump": "Jump", "fall": "Falling", "land": "Landing", "crouch": "Crouch"}


def font(size, bold=False):
    return ImageFont.truetype(str(Path("C:/Windows/Fonts") / ("segoeuib.ttf" if bold else "segoeui.ttf")), size)


def delays(count, fps):
    ticks = [round(i * 100 / fps) for i in range(count + 1)]
    return [(b-a)*10 for a, b in zip(ticks, ticks[1:])]


def main():
    clips = json.loads((SOURCE / "manifest.json").read_text())
    overview = Image.new("RGB", (1080, 1110), "#13292e")
    draw = ImageDraw.Draw(overview)
    draw.text((24, 12), "LARRY / STANDARD 3D MOVEMENT", font=font(25, True), fill="#e7d9bb")
    draw.text((26, 49), "Native pixel renders  /  articulated 3D skeleton  /  30 fps", font=font(15), fill="#9dafaa")
    cards = []
    reel_clips = {}
    for index, clip in enumerate(clips):
        ident = clip["id"]
        frames = []
        for frame in range(clip["frames"]):
            with Image.open(SOURCE / ident / f"{frame:03}.png") as native:
                frames.append(native.convert("RGB").crop((0, 60, 360, 390)))
        reel_clips[ident] = frames
        palette = Image.new("RGB", (1080, 330))
        for slot, frame in enumerate((frames[0], frames[len(frames)//3], frames[len(frames)*2//3])):
            palette.paste(frame, (slot*360, 0))
        palette = palette.quantize(colors=128, method=Image.Quantize.MEDIANCUT)
        animation = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
        animation[0].save(OUTPUT / f"{ident}.gif", save_all=True, append_images=animation[1:], duration=delays(len(frames), clip["fps"]), loop=0, optimize=False)
        poses = Image.new("RGB", (1080, 660), "#13292e")
        for slot, fraction in enumerate((0, .16, .33, .50, .67, .84)):
            poses.paste(frames[min(len(frames)-1, round(len(frames)*fraction))], ((slot%3)*360, (slot//3)*330))
        poses.save(OUTPUT / f"{ident}-poses.png")
        frame = frames[round(len(frames)*.18)]
        frame.save(OUTPUT / f"{ident}.png")
        x, y = (index%3)*360, 90+(index//3)*340
        overview.paste(frame, (x, y))
        draw.text((x+14, y+6), LABELS[ident], font=font(17, True), fill="#e7d9bb")
        cards.append(f'<article><h2>{LABELS[ident]}</h2><img src="{ident}.gif" alt="{LABELS[ident]}"><p><a href="{ident}-poses.png">Six-pose sheet</a> · <a href="before-rework/{ident}.gif">Previous pass</a></p></article>')
    overview.save(OUTPUT / "overview.png")
    reel = []
    for number, ident in enumerate(("walk", "run", "jump", "fall", "land", "crouch", "idle"), 1):
        frames = reel_clips[ident]
        palette = None
        for frame in frames + [frames[-1]] * 8:
            canvas = Image.new("RGB", (640, 420), "#13292e")
            caption = ImageDraw.Draw(canvas)
            caption.text((26, 12), "LARRY / SEVEN MOTIONS REWORKED", font=font(20, True), fill="#e7d9bb")
            caption.text((27, 42), f"{number:02} / 07     {LABELS[ident]}", font=font(16), fill="#a9c6c3")
            canvas.paste(frame, (140, 78))
            if palette is None:
                palette = canvas.quantize(colors=160, method=Image.Quantize.MEDIANCUT)
            reel.append(canvas.quantize(palette=palette, dither=Image.Dither.NONE))
    reel[0].save(OUTPUT / "seven-reworked.gif", save_all=True, append_images=reel[1:], duration=delays(len(reel), 30), loop=0, optimize=False)
    print(f"Seven-motion reel: {len(reel)} frames")
    live = OUTPUT / "in-game.avi"
    if live.exists():
        sampled = []
        count = 0
        for index, frame in enumerate(video_frames(live.read_bytes())):
            count += 1
            if index % 3 == 0:
                sampled.append(frame.resize((640, 360), Image.Resampling.NEAREST))
        if count != 360:
            raise RuntimeError(f"Expected 360 native in-game frames, found {count}")
        palette = sampled[35].quantize(colors=192, method=Image.Quantize.MEDIANCUT)
        animation = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in sampled]
        animation[0].save(OUTPUT / "in-game.gif", save_all=True, append_images=animation[1:], duration=50, loop=0, optimize=False)
        sampled[65].save(OUTPUT / "in-game.png")
        cards.insert(0, '<article><h2>In the city / live controls</h2><img src="in-game.gif" alt="Larry walking, running, jumping and turning in the city"></article>')
        print(f"Live city review: {count} native frames")
    (OUTPUT / "index.html").write_text('''<!doctype html><html><meta charset="utf-8"><title>Larry — Seven motions reworked</title><style>body{background:#13292e;color:#e7d9bb;font:16px system-ui;margin:32px}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(340px,1fr));gap:22px}article{background:#20393d;padding:16px}h2{font-size:19px}img{width:100%;image-rendering:pixelated}a{color:#a9c6c3}.reel{max-width:840px;margin:24px auto 40px}p{line-height:1.5}</style><h1>Larry / All seven motions reworked</h1><p>Sleepier idle, loose weight-shifting walk, hurried run, asymmetric jump, extending fall, sharp landing and a lower crouch with a full return to standing.</p><section class="reel"><h2>All seven / complete reel</h2><img src="seven-reworked.gif" alt="All seven reworked Larry animations"><p><a href="seven-reworked.gif">Open the full reel</a></p></section><main>''' + "".join(cards) + "</main></html>", encoding="utf-8")
    print(f"3D movement gallery: {OUTPUT / 'index.html'}")


if __name__ == "__main__":
    main()
