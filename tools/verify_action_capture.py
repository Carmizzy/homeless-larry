"""Check native entry and prone captures for pixels protruding below the street."""
from pathlib import Path
import argparse
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "artifacts" / "action-frames"
CHECKS = [
    ("dodge_roll", 4, (0, 446, 872, 477), "below the rolling actor"),
    ("dodge_roll", 16, (0, 446, 872, 477), "below the roll recovery"),
    ("shop_enter", 50, (360, 458, 600, 477), "below the dumpster"),
    ("shop_enter", 50, (455, 435, 535, 441), "in the dumpster wheel gap"),
    ("knockdown", 25, (35, 451, 305, 477), "below the prone actor"),
]


def actor_pixel_count(patch):
    # Dark ground shadows are allowed; skin, shirt and denim brighten street.
    return sum(any(channel > base + 5 for channel, base in zip(pixel, (49, 66, 69)))
               for pixel in patch.convert("RGB").get_flattened_data())


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=ROOT, help="Native capture directory")
    args = parser.parse_args(argv)
    # Native studio crop: street y=442; actor/props scale 2, camera scale 2.
    # Dumpster body spans x=356..604; wheels finish above y=456.
    # These patches must be empty street. Soft ground shadows may darken it;
    # the skin, white shirt and denim must never brighten it below the surface.
    failures = []
    for clip, frame, region, description in CHECKS:
        with Image.open(args.source / clip / f"{frame:03}.png") as image:
            patch = image.convert("RGB").crop(region)
        bad = actor_pixel_count(patch)
        print(f"CAPTURE CHECK {clip}: {bad} actor pixels {description}")
        if bad:
            failures.append(f"{clip} ({description})")
    if failures:
        raise SystemExit("Below-street rendering: " + ", ".join(failures))
    print(f"CAPTURE CHECKS: {len(CHECKS)} passed")

if __name__ == "__main__":
    main()
