# MOD to MP4

A static web page that converts Canon camcorder `.MOD` files (MPEG-2 program
stream, 720x480 interlaced) into deinterlaced H.264/AAC MP4 files that play on a
phone. The conversion runs in the browser with ffmpeg.wasm. Nothing is uploaded.

## Files

```
index.html               the page
coi-serviceworker.js     optional: enables the multi-threaded engine on GitHub Pages
ffmpeg/                  @ffmpeg/ffmpeg 0.12.15 (dist/esm): classes.js const.js errors.js index.js types.js utils.js worker.js
core/                    @ffmpeg/core 0.12.10 (dist/esm): ffmpeg-core.js ffmpeg-core.wasm       (single-threaded, always used as fallback)
core-mt/                 @ffmpeg/core-mt 0.12.10 (dist/esm): ffmpeg-core.js ffmpeg-core.wasm ffmpeg-core.worker.js   (optional)
fetch-files.sh           re-downloads all of the above from jsDelivr
```

All of these must sit at these paths relative to `index.html`. The two `.wasm`
files are about 32 MB each, under GitHub's 100 MB file limit.

## Deploy to GitHub Pages

1. Copy the whole folder into the repository, for example as the repository root
   or as a subfolder such as `mod-to-mp4/`.
2. If the converter files are missing, run `sh fetch-files.sh` from that folder.
3. Commit and push.
4. In the repository on GitHub, open Settings > Pages and serve from the branch
   and folder that contain `index.html`.
5. Open the page, for example `https://<user>.github.io/<repo>/` or
   `https://<user>.github.io/<repo>/mod-to-mp4/`. On the first visit, the page
   reloads itself once while `coi-serviceworker.js` installs.
6. Check that the footer shows the expected build (`Build 2026-12-09.2`). If it
   shows an older build, the browser has a cached copy. GitHub Pages caches
   files for up to 10 minutes. Reload, or wait and reload again.

The page does not work when opened as a local `file://`. To try it on a
computer first, run `python3 -m http.server 8000` in the folder and open
`http://localhost:8000/`.

## Single-threaded only

To skip the multi-threaded engine, delete `coi-serviceworker.js`, the
`<script src="coi-serviceworker.js">` line in `index.html`, and `core-mt/`.

With the multi-threaded engine deployed, the page uses it by default. A checkbox
turns it off, and the choice is remembered. If it fails to load or crashes, the
page switches to the single-threaded engine for that visit and retries the clip.

## What the page runs

```
-i in.mpg -map 0:v:0 -map 0:a:0?
-vf bwdif=0 | bwdif=1 | (none), scale=trunc(iw*sar/2)*2:ih:flags=lanczos, setsar=1
    (720p option: scale=trunc(720*dar/2)*2:720:flags=lanczos:in_color_matrix=bt601:out_color_matrix=bt709, setsar=1)
-c:v libx264 -preset veryfast -crf 20|23|27 -pix_fmt yuv420p
-colorspace/-color_primaries/-color_trc smpte170m (720p: bt709) -color_range tv
-c:a aac -b:a 128k -ac 2 -movflags +faststart out.mp4
```

The 720p option is unavailable when deinterlacing is off, because scaling the
height of an interlaced frame blends its two fields.

The input `File` is mounted with WORKERFS under the name `in.mpg`, so FFmpeg
reads it in place instead of copying it into memory. Only the output MP4 is
held in memory.

## Licence

The ffmpeg.wasm core includes x264, so it is distributed under the GPL. Hosting
it publicly counts as distribution. Keep a link to the source,
https://github.com/ffmpegwasm/ffmpeg.wasm, for example in the page footer or
this README.
