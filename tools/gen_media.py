#!/usr/bin/env python3
"""Turn the first-person frames of tools/media_shot.sh (screenshots/media/<id>/<clip>/NNNN.png) into the media of the
weapon pages (docs/media/<id>/): one GIF per action and two stills. Needs ffmpeg and ImageMagick (magick).

  tools/gen_media.py [--clips DIR] [--ids a,b]      then run tools/gen_readme.sh --text and look at every image
"""
import argparse
import glob
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "docs/media")
LIMIT = 200 * 1000
COLOURS = 96
SIZES = ((360, 10), (320, 10), (288, 8), (240, 8), (240, 6))  # (width, fps), tried until the GIF is under LIMIT
# the frame is cut to the part the weapon and arms occupy: width:height:x:y of the 960x540 render
CROP = "896:504:32:36"
# page file name (and clip name of tools/media_shot.gd); a weapon has only the clips its kind supports
CLIPS = ("fire", "reload", "attack", "inspect", "draw")
# the close-up still: seconds into the inspect clip
CLOSE_UP = 0.8
# stills and GIFs that do not look good enough to publish (judged on contact sheets): (weapon, page file name)
SKIP = (
    ("zz_frag", "attack"),  # the hand only nudges the grenade, no throw is visible
    ("zz_bat", "close_up"),  # the head leaves the frame while it is turned
    ("zz_sledge", "close_up"),
)
FPS_IN = 10


def ffmpeg(*args):
    subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-y", *args], check=True)


def gif(src, dst):
    for width, fps in SIZES:
        graph = ("[0:v]crop=" + CROP + ",fps=%d,scale=%d:-2:flags=lanczos,split[a][b];"
                 "[a]palettegen=max_colors=%d:stats_mode=diff[p];"
                 "[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" % (fps, width, COLOURS))
        ffmpeg("-framerate", str(FPS_IN), "-i", os.path.join(src, "%04d.png"), "-filter_complex", graph, "-loop", "0", dst)
        if os.path.getsize(dst) <= LIMIT:
            return
    sys.exit("gen_media: %s stays over %d bytes" % (dst, LIMIT))


def still(src, dst, seconds):
    frames = sorted(glob.glob(os.path.join(src, "*.png")))
    png = frames[min(int(seconds * FPS_IN), len(frames) - 1)]
    subprocess.run(["magick", png, "-crop", "{0}x{1}+{2}+{3}".format(*CROP.split(":")), "+repage", "-strip",
                    "-resize", "640x", "-quality", "82", "-define", "webp:method=6", dst], check=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--clips", default=os.path.join(ROOT, "screenshots/media"))
    ap.add_argument("--ids")
    args = ap.parse_args()
    ids = args.ids.split(",") if args.ids else sorted(
        os.path.basename(f)[:-5] for f in glob.glob(os.path.join(ROOT, "weapons/*.tres")))
    missing, total = [], 0
    # docs/media is for the README pages only: the Godot editor must not import it.
    os.makedirs(OUT, exist_ok=True)
    open(os.path.join(OUT, ".gdignore"), "a").close()
    for wid in ids:
        clips = os.path.join(args.clips, wid)
        idle = os.path.join(clips, "idle")
        if not os.path.exists(idle):
            missing.append(wid)
            continue
        out = os.path.join(OUT, wid)
        os.makedirs(out, exist_ok=True)
        for old in glob.glob(os.path.join(out, "*")):
            os.remove(old)
        for name in CLIPS:
            src = os.path.join(clips, name)
            if os.path.exists(src) and (wid, name) not in SKIP:
                gif(src, os.path.join(out, name + ".gif"))
        if (wid, "idle") not in SKIP:
            still(idle, os.path.join(out, "idle.webp"), 0.4)
        inspect = os.path.join(clips, "inspect")
        if (wid, "close_up") not in SKIP and os.path.exists(inspect):
            still(inspect, os.path.join(out, "close_up.webp"), CLOSE_UP)
        files = sorted(glob.glob(os.path.join(out, "*")))
        total += sum(os.path.getsize(f) for f in files)
        print("gen_media: %s: %s" % (wid, ", ".join(
            "%s %d kB" % (os.path.basename(f), os.path.getsize(f) // 1000) for f in files)))
    print("gen_media: %.1f MB written" % (total / 1e6))
    if missing:
        sys.exit("gen_media: no clips for %s" % ", ".join(missing))


if __name__ == "__main__":
    main()
