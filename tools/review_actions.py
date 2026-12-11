"""Package native Godot action captures as review GIFs and pose sheets."""
from pathlib import Path
import argparse
import html
import json

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "artifacts" / "action-frames"
OUTPUT = ROOT / "artifacts" / "larry-actions"
TILE = (436, 239)


def parse_args(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=SOURCE, help="Native capture directory containing manifest.json")
    parser.add_argument("--output", type=Path, default=OUTPUT, help="Gallery output directory")
    parser.add_argument("--label", default="Larry in motion", help="Gallery title, such as a review pass label")
    return parser.parse_args(argv)


def grid_size(count, columns=3, tile=TILE):
    if count < 1 or columns < 1:
        raise ValueError("A pose grid requires at least one clip and column")
    return columns * tile[0], ((count + columns - 1) // columns) * tile[1]


def frame_delays(count, fps, start_ms=0.0):
    """Keep every native frame; GIF centiseconds approximate cumulative time."""
    if fps <= 0 or fps > 100:
        raise ValueError("GIF capture fps must be greater than zero and at most 100")
    ticks = [round((start_ms + frame * 1000 / fps) / 10) for frame in range(count + 1)]
    return [(end - start) * 10 for start, end in zip(ticks, ticks[1:])]


def focus_bounds(ident, size):
    # Retain the entire vertical stage, including a tall jump. Wide travel,
    # prone poses, props and unknown clips keep the full stage to avoid cuts.
    compact = {"idle", "walk", "run", "run_stumble", "run_stagger", "jab_combo", "kick", "crouch", "jump", "land", "take_hit", "rummage", "sewer_enter", "hydrant"}
    width, height = size
    if ident in compact and size == (872, 478):
        return 96, 0, 652, height
    return 0, 0, width, height


def main(argv=None):
    args = parse_args(argv)
    source, output = args.source, args.output
    clips = json.loads((source / "manifest.json").read_text(encoding="utf-8"))
    if not clips:
        raise ValueError("The capture manifest contains no clips")
    output.mkdir(parents=True, exist_ok=True)
    cards = []
    reel = []
    reel_delays = []
    reel_elapsed_ms = 0.0
    sheet = Image.new("RGB", grid_size(len(clips)), "#172b33")
    for index, clip in enumerate(clips):
        paths = [source / clip["id"] / f"{frame:03}.png" for frame in range(clip["frames"])]
        if not paths or not all(path.is_file() for path in paths):
            raise RuntimeError(f"Incomplete capture: {clip['id']}")
        frames = []
        for path in paths:
            with Image.open(path) as original:
                frames.append(original.convert("RGB").resize((654, 359), Image.Resampling.NEAREST))
        # One shared palette per clip keeps pale skin and thin outlines stable.
        montage = Image.new("RGB", (654 * 3, 359))
        for slot, source_index in enumerate((0, len(frames)//3, len(frames)*2//3)):
            montage.paste(frames[source_index], (slot * 654, 0))
        palette = montage.quantize(colors=160, method=Image.Quantize.MEDIANCUT)
        animation = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
        delays = frame_delays(len(animation), clip["fps"])
        animation[0].save(output / f"{clip['id']}.gif", save_all=True,
                          append_images=animation[1:], duration=delays, loop=0, optimize=False)
        poster_times = {"idle":1.2,"walk":clip["duration"] * .2 / 6,"run":clip["duration"] * .25 / 6,"run_stumble":.85,
                        "run_stagger":1.95,"run_fall":2.6,
                        "victory":1.1,
                        "bike_ride":.35,"bike_hit":.22,"bike_wipeout":1.8,"bike_win":1.68,
                        "jab_combo":.125,"kick":.26,"dodge_roll":.42,"crouch":.55,
                        "jump":.50,"land":.11,"take_hit":.12,"knockdown":.95,"rummage":1.4,
                        "shop_enter":1.1,"sewer_enter":1.6,"arrest":2.5,"hydrant":1.8,
                        "box_enter":1.1,"box_exit":2.58}
        poster_index = min(len(frames)-1, round(poster_times.get(clip["id"], clip["duration"] * .5) * clip["fps"]))
        frames[poster_index].save(output / f"{clip['id']}.png")
        # Six poses per clip make contacts and recoveries inspectable without playback.
        # Preserve the full stage aspect ratio in a 3 by 2 sheet.
        poses = Image.new("RGB", (1308, 478), "#172b33")
        fractions = (0.0, .18, .36, .52, .72, .93)
        # Gait reviews contain six footfall cycles. Sampling one pose per
        # cycle would repeat the same stride phase and hide the footwork.
        # Include the next cycle as well to reveal the drunken correction.
        if clip["id"] == "walk":
            fractions = tuple(phase / 6 for phase in (0.0, .2, .4, .6, .8, 1.2))
        elif clip["id"] == "run":
            fractions = tuple(phase / 6 for phase in (0.0, .25, .4375, .6875, .9375, 1.25))
        elif clip["id"] == "run_stumble":
            fractions = tuple(seconds / clip["duration"] for seconds in (.5, .7, .85, 1.12, 1.38, 1.64))
        elif clip["id"] == "run_stagger":
            fractions = tuple(seconds / clip["duration"] for seconds in (.85, 1.95, 2.4, 2.75, 3.3, clip["duration"]-.25))
        elif clip["id"] == "run_fall":
            fractions = tuple(seconds / clip["duration"] for seconds in (.85, 1.7, 2.6, 3.3, 3.9, clip["duration"]-.25))
        elif clip["id"] == "victory":
            fractions = tuple(seconds / clip["duration"] for seconds in (0, .5, 1.05, 1.5, 2.1, 3.1))
        elif clip["id"] == "bike_ride":
            fractions = tuple(seconds / clip["duration"] for seconds in (0, .17, .33, .5, .67, .83))
        elif clip["id"] == "bike_hit":
            fractions = tuple(seconds / clip["duration"] for seconds in (0, .12, .22, .45, .75, 1.2))
        elif clip["id"] == "bike_wipeout":
            fractions = tuple(seconds / clip["duration"] for seconds in (0, .28, .65, 1.1, 1.8, 3.2))
        elif clip["id"] == "bike_win":
            fractions = tuple(seconds / clip["duration"] for seconds in (0, .95, 1.68, 2.28, 3.85, 4.8))
        elif clip["id"] == "jab_combo":
            fractions = (0.0, .125/.64, .3/.64, .445/.64, .52/.64, .98)
        elif clip["id"] == "box_exit":
            fractions = (0.0, .20, .46, .64, .72, .92)
        samples = []
        for slot, fraction in enumerate(fractions):
            sample = min(len(frames)-1, round(clip["duration"] * clip["fps"] * fraction))
            samples.append(sample)
            poses.paste(frames[sample].resize((436,239), Image.Resampling.NEAREST), (slot % 3 * 436, slot // 3 * 239))
        poses.save(output / f"{clip['id']}-poses.png")
        # Native pixels make the elbow and knee bends inspectable. Crop only
        # known compact actions; the six full-stage poses remain available.
        with Image.open(paths[0]) as first:
            bounds = focus_bounds(clip["id"], first.size)
        focus_tile = (bounds[2] - bounds[0], bounds[3] - bounds[1])
        focus = Image.new("RGB", grid_size(6, tile=focus_tile), "#172b33")
        for slot, sample in enumerate(samples):
            with Image.open(paths[sample]) as original:
                focus.paste(original.convert("RGB").crop(bounds), (slot % 3 * focus_tile[0], slot // 3 * focus_tile[1]))
        focus.save(output / f"{clip['id']}-focus.png")
        card = frames[poster_index].resize((436, 239), Image.Resampling.NEAREST)
        sheet.paste(card, (index % 3 * 436, index // 3 * 239))
        # Preserve brief jab contacts in the reel as well as the individual clips.
        reel.extend(frame.resize((436, 239), Image.Resampling.NEAREST) for frame in frames)
        reel_delays.extend(frame_delays(len(frames), clip["fps"], reel_elapsed_ms))
        reel_elapsed_ms += len(frames) * 1000 / clip["fps"]
        title, note, ident = (html.escape(str(clip[key])) for key in ("title", "note", "id"))
        cards.append(f'<article><h2>{title}</h2><img src="{ident}.gif" alt="{title}"><p>{note}</p>'
                     f'<a href="{ident}-poses.png">View six poses</a> · <a href="{ident}-focus.png">Inspect limb bends</a>'
                     f'<span>{clip["duration"]:.2f} seconds</span></article>')
        print(f"PACKAGED: {clip['id']} ({len(frames)} frames)")
    sheet.save(output / "all-animations.png")
    reel[0].save(output / "larry-animation-reel.gif", save_all=True, append_images=reel[1:],
                 duration=reel_delays, loop=0, optimize=False)
    label = html.escape(args.label)
    (output / "index.html").write_text('''<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">''' + f'<title>{label} — animation review</title>' + '''
<style>*{box-sizing:border-box}body{margin:0;background:#14282f;color:#becbb8;font:16px system-ui,sans-serif}
header{padding:36px 5vw 24px;border-bottom:1px solid #39534d}h1{margin:8px 0;color:#e1c399;font-size:36px}
header p{max-width:800px;line-height:1.6}small{letter-spacing:.16em;color:#8da895}
main{padding:28px 5vw;display:grid;grid-template-columns:repeat(auto-fit,minmax(320px,1fr));gap:24px}
article{background:#20383e;border:1px solid #3c5652;padding:16px;border-radius:5px}h2{font-size:19px;color:#dec49c}
img{display:block;width:100%;height:auto;image-rendering:pixelated}p{line-height:1.5;font-size:14px;min-height:42px}
a{color:#dcc194}span{float:right;font-size:13px;color:#8da895}footer{padding:24px 5vw;color:#91a998}
</style><header><small>HOMELESS LARRY / RUSTWATER</small>''' + f'<h1>{label}</h1><p>{len(clips)} animations captured from the actual game renderer. ' + '''Each loops independently. Open
<strong>Animation Studio.cmd</strong> in the project for slow motion, frame stepping, facing flip, and live two-jab input.</p>
<p><a href="larry-animation-reel.gif">Watch the complete reel</a> · <a href="all-animations.png">All poses at a glance</a>.
Each clip includes six full-stage poses and a native-resolution sheet for inspecting limb bends.</p>
</header><main>''' + "\n".join(cards) + '''</main><footer>Animation review build. Damage, loot, shop inventories,
arrest penalties, and checkpoint saving will be connected in a later gameplay pass.</footer></html>''', encoding="utf-8")
    print(f"REVIEW COMPLETE: {len(clips)} clips; gallery, reel and pose sheets in {output}")


if __name__ == "__main__":
    main()
