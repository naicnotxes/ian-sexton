#!/usr/bin/env python3
"""Generate non-destructive WebP derivatives for the Jekyll portfolio."""
import argparse
import hashlib
import io
import json
from pathlib import Path
from PIL import Image, ImageOps, ImageCms

ROOT = Path(__file__).resolve().parent.parent
if not (ROOT / '_config.yml').exists():
    ROOT = Path.cwd()
SOURCE = ROOT / 'img'
DEST = ROOT / 'assets/images'
MANIFEST = ROOT / '_data/image-manifest.json'
PROFILES = {'small': (480,82), 'thumbnail': (800,85), 'cover': (1200,85), 'display': (2560,90)}
EXTENSIONS = {'.jpg','.jpeg','.png','.webp','.tif','.tiff'}
VERSION = 1

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def prepare(im):
    im = ImageOps.exif_transpose(im)
    alpha = im.convert('RGBA').getchannel('A') if 'A' in im.getbands() or 'transparency' in im.info else None
    profile = im.info.get('icc_profile')
    srgb = ImageCms.ImageCmsProfile(ImageCms.createProfile('sRGB'))
    if profile:
        base = im if im.mode in ('RGB','CMYK','LAB','L') else im.convert('RGB')
        im = ImageCms.profileToProfile(base, ImageCms.ImageCmsProfile(io.BytesIO(profile)), srgb, outputMode='RGB')
    else:
        im = im.convert('RGB')
    if alpha is not None:
        im.putalpha(alpha)
    return im, srgb.tobytes()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--audit', action='store_true', help='Inspect originals without writing files')
    parser.add_argument('--force', action='store_true', help='Regenerate all derivatives')
    args = parser.parse_args()
    if not SOURCE.is_dir():
        parser.error('Run from the portfolio repository or install in _scripts/')
    old = json.loads(MANIFEST.read_text()) if MANIFEST.exists() and not args.audit else {}
    result = {}
    total = generated = reused = errors = 0
    for path in sorted(SOURCE.rglob('*')):
        if not path.is_file() or path.suffix.lower() not in EXTENSIONS or 'misc' in path.relative_to(SOURCE).parts or 'optimized' in path.relative_to(SOURCE).parts:
            continue
        rel = path.relative_to(SOURCE)
        key = '/img/' + rel.as_posix()
        total += path.stat().st_size
        try:
            with Image.open(path) as raw:
                im = ImageOps.exif_transpose(raw)
                print(f'{key}: {im.width} x {im.height}, {path.stat().st_size/1024:.0f} KiB')
                if args.audit:
                    continue
                profiles = dict(PROFILES)
                if im.width / im.height >= 2.5:
                    profiles['display'] = (3840,92)
                if rel.as_posix() == 'plovers.jpg':
                    profiles['display'] = (2560,88)
                fingerprint = digest(path)
                entry = {'sha256':fingerprint,'version':VERSION,'variants':{}}
                prepared = None
                for name,(limit,quality) in profiles.items():
                    out = DEST / name / rel.parent / (rel.name + '.webp')
                    previous = old.get(key,{})
                    variant = previous.get('variants',{}).get(name,{})
                    if not args.force and previous.get('sha256') == fingerprint and previous.get('version') == VERSION and variant.get('limit') == limit and variant.get('quality') == quality and out.is_file():
                        entry['variants'][name] = variant
                        reused += 1
                        continue
                    if prepared is None:
                        prepared, icc = prepare(raw)
                    resized = prepared.copy()
                    # Bound both dimensions, retaining extra width for panoramas.
                    resized.thumbnail((limit,limit), Image.Resampling.LANCZOS)
                    out.parent.mkdir(parents=True,exist_ok=True)
                    tmp = out.with_suffix('.tmp')
                    resized.save(tmp,format='WEBP',quality=quality,method=6,icc_profile=icc)
                    tmp.replace(out)
                    entry['variants'][name] = {'url':'/'+out.relative_to(ROOT).as_posix(),'width':resized.width,'height':resized.height,'bytes':out.stat().st_size,'limit':limit,'quality':quality}
                    generated += 1
                result[key] = entry
        except Exception as exc:
            print(f'ERROR {key}: {exc}')
            errors += 1
    print(f'Originals scanned: {total/1048576:.2f} MiB')
    if not args.audit:
        if errors:
            print('Manifest not replaced because processing failed. Correct errors and rerun.')
        else:
            MANIFEST.parent.mkdir(parents=True,exist_ok=True)
            tmp = MANIFEST.with_suffix('.tmp')
            tmp.write_text(json.dumps(result,indent=2)+'\n')
            tmp.replace(MANIFEST)
            size = sum(v['bytes'] for e in result.values() for v in e['variants'].values())
            print(f'{len(result)} images; {generated} generated; {reused} reused; {size/1048576:.2f} MiB derivatives')
    return bool(errors)

if __name__ == '__main__':
    raise SystemExit(main())
