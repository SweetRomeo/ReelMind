# Narrated lessons

Each lesson has a Turkish and an English MP4 in `assets/videos`. Each file contains a 25-second portrait animation (1080 × 1920, 24 fps, H.264) and a mono AAC narration track. The app selects the file that matches its language. Each session starts muted. Use the speaker button to change sound for the current lesson and the rest of the session.

Open **Transcript** in the feed header to pause the video and read the narration in the selected language. The transcript scrolls to the current scene and marks it in the list. Select a scene to play from its timestamp with your current sound setting. Dismissing the transcript without selecting a scene restores the previous playback state. You can still read the transcript if the video is unavailable.

| Lesson | Scenes |
| --- | --- |
| Why is the sky blue? | 0–8 s shows the colors in sunlight through a prism. 8–17 s compares scattering of blue and red light by air molecules. 17–25 s follows scattered blue light to the viewer's eye. |
| What is an API? | 0–6 s introduces a weather app. 6–12 s sends a request for Istanbul's temperature. 12–19 s returns and displays an example value of 22 °C. 19–25 s recaps the rules for exchanging data. |
| What is compound interest? | 0–6 s represents a 1,000 TL deposit with 100 squares. 6–14 s adds 100 TL at an illustrative 10% annual rate. 14–25 s shows the second year's 100 TL on the deposit and 10 TL on the first year's interest, bringing the balance to 1,210 TL. |
| How else can you write one half? | 0–8 s shades half a strip. 8–17 s divides the same length into quarters. 17–25 s compares the shaded halves, quarters and sixths on aligned strips. |
| What is tempo? | 0–8 s introduces a metronome to tap along with. 8–16 s marks one beat per second at 60 BPM. 16–25 s doubles the rate to 120 BPM. Each swing is synchronized with an audible click. |
| How do you measure distance on a map? | 0–8 s introduces a 2 km scale bar. 8–17 s fits three equal sections along a straight line from a lake to a village. 17–25 s shows how the sections add up to 6 km. |

## Reproduce the videos

The drawings and scripts are original to ReelMind. The bundled narration was synthesized locally with Microsoft Tolga (Turkish) and Microsoft Zira (US English). Both languages have on-screen explanations. Edit the spoken lines and scene start times in `tools/reel_narration.json`.

From the project root, install Pillow and use FFmpeg with libx264. The renderer also accepts the executable bundled with the Python package `imageio-ffmpeg`. On Windows, install the Turkish and US English speech voices and run these commands in PowerShell.

```powershell
python -m pip install Pillow imageio-ffmpeg
./tools/synthesize_reel_voice.ps1
python tools/render_api_reel.py --lesson all
```

Speech synthesis writes one WAV per scene under `build/reel-voice`. The renderer aligns each clip with its scene, checks that it fits, and normalizes the assembled narration before encoding. Use `--voice-dir PATH` for recorded narration with the same filenames, such as `sky_tr_0.wav` for the first Turkish sky scene. The app bundles the MP4 files and reads the transcript from the same narration JSON used for speech synthesis.

Use `--lesson` with `sky`, `api`, `interest`, `fractions`, `tempo` or `scale` to render a single lesson. The existing `--lesson both` option renders the sky and API pair. Add `--preview-only` to write phone-size storyboard frames under `build/reel-previews`. The default typeface is Arial on Windows and DejaVu Sans on Linux. Use `--font-dir PATH` to select a directory containing `DejaVuSans.ttf` and `DejaVuSans-Bold.ttf`.
