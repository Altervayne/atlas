#!/usr/bin/env python3
"""Builds an animation from recorded frames (a folder with frames.json, as capture.py writes it).

    python3 animate.py <frames-dir> <out.gif|.webp|.mp4|.webm|.apng|.png> [--fps 15] [--width 960]

With ffmpeg on the PATH every format is available, resampled to a steady frame rate and scaled
to --width. Without it, only an APNG (.apng or .png) can be built: the frames are joined as
they are, at their recorded timing and size, so record at the width you want to publish.
"""
import argparse
import json
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def load(frames_dir):
    frames = json.loads((frames_dir / "frames.json").read_text(encoding="utf-8"))
    for i, frame in enumerate(frames):
        if i + 1 < len(frames):
            frame["ms"] = max(10, round((frames[i + 1]["t"] - frame["t"]) * 1000))
        else:
            frame["ms"] = frame.get("hold", 1500)
    return frames


def build(frames_dir, out, fps=15, width=None):
    frames_dir, out = Path(frames_dir), Path(out)
    out.parent.mkdir(parents=True, exist_ok=True)
    frames = load(frames_dir)
    ffmpeg = shutil.which("ffmpeg")
    kind = out.suffix.lower().lstrip(".")
    if not ffmpeg:
        if kind not in ("apng", "png"):
            sys.exit(f"{out.name}: ffmpeg is not installed; without it only .apng or .png can be built")
        return write_apng(frames_dir, frames, out)
    with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False, encoding="utf-8") as listing:
        for frame in frames:
            path = (frames_dir / frame["file"]).resolve().as_posix()
            listing.write(f"file '{path}'\nduration {frame['ms'] / 1000:.3f}\n")
        listing.write(f"file '{(frames_dir / frames[-1]['file']).resolve().as_posix()}'\n")
    scale = f"scale={width}:-2:flags=lanczos," if width else ""
    base = [ffmpeg, "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", listing.name]
    steady = f"fps={fps},{scale}"
    if kind == "gif":
        args = ["-vf", f"{steady}split[a][b];[a]palettegen=stats_mode=diff[p];"
                       "[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle", "-loop", "0"]
    elif kind == "webp":
        args = ["-vf", steady.rstrip(","), "-c:v", "libwebp", "-quality", "80", "-loop", "0", "-an"]
    elif kind == "mp4":
        args = ["-vf", steady.rstrip(","), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20",
                "-movflags", "+faststart", "-an"]
    elif kind == "webm":
        args = ["-vf", steady.rstrip(","), "-c:v", "libvpx-vp9", "-crf", "34", "-b:v", "0", "-an"]
    elif kind in ("apng", "png"):
        args = ["-vf", steady.rstrip(","), "-plays", "0", "-f", "apng"]
    else:
        sys.exit(f"{out.name}: unknown format; use gif, webp, mp4, webm, apng or png")
    try:
        subprocess.run(base + args + [str(out)], check=True)
    finally:
        Path(listing.name).unlink(missing_ok=True)
    return out


def chunks(data):
    pos = len(PNG_SIGNATURE)
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        kind = data[pos + 4:pos + 8]
        yield kind, data[pos + 8:pos + 8 + n]
        pos += 12 + n


def chunk(kind, body):
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)


def write_apng(frames_dir, frames, out):
    """Joins PNG frames of one size and type into an APNG, reusing their compressed data as is."""
    header, extras, parts = None, [], []
    for i, frame in enumerate(frames):
        data = (frames_dir / frame["file"]).read_bytes()
        idat = b""
        for kind, body in chunks(data):
            if kind == b"IHDR":
                if header is None:
                    header = body
                elif body != header:
                    sys.exit(f"{frame['file']}: its size or color type differs from the first frame")
            elif kind == b"IDAT":
                idat += body
            elif i == 0 and kind in (b"sRGB", b"gAMA", b"cHRM", b"iCCP", b"pHYs"):
                extras.append(chunk(kind, body))
        parts.append((idat, frame["ms"]))
    width, height = struct.unpack(">II", header[:8])
    out_data = PNG_SIGNATURE + chunk(b"IHDR", header) + b"".join(extras)
    out_data += chunk(b"acTL", struct.pack(">II", len(parts), 0))
    seq = 0
    for i, (idat, ms) in enumerate(parts):
        control = struct.pack(">IIIIIHHBB", seq, width, height, 0, 0, min(ms, 65535), 1000, 0, 0)
        out_data += chunk(b"fcTL", control)
        seq += 1
        if i == 0:
            out_data += chunk(b"IDAT", idat)
        else:
            out_data += chunk(b"fdAT", struct.pack(">I", seq) + idat)
            seq += 1
    out_data += chunk(b"IEND", b"")
    Path(out).write_bytes(out_data)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("frames", type=Path)
    ap.add_argument("out", type=Path)
    ap.add_argument("--fps", type=int, default=15)
    ap.add_argument("--width", type=int)
    args = ap.parse_args()
    print(build(args.frames, args.out, args.fps, args.width))


if __name__ == "__main__":
    main()
