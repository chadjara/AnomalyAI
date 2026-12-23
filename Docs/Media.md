# Campaign media manifest

The developer approved PULSE revision 2 and delegated review of the succeeding models. Only the original PULSE idle portrait and layout proof were sent as visual references to Gemini. All game media is local. The Gemini consumer interface was used with extra usage off. No cloud credentials, generation service, plugin or library ships in the game.

| Files in App/Media | Source and use |
|---|---|
| pulse-normal, pulse-blink, pulse-happy, pulse-oops PNG | Approved Gemini reference sheet v2, with registered expressions and a fixed transparent silhouette for the animated CRT. |
| trace through anomaly, *-normal.png | Original Gemini sheets commissioned for this project. Two four-up sheets and one pair. Composited on device with tracking, light, tilt and reaction motion. |
| court.png, court2 through court11 JPG | CJaraTech procedural projection, etched grid, changing walls, numerals, rail lights and stage emblems. |
| orb, human, pulse, reflection, shadow PNG | Original ball, paddles, highlights and contact shadows. Only physical paddle coordinates affect collision size. |
| opening, victory, reveal MP4 | Original animated patrol and signed wager surround the Gemini arena approach. Other shots show ARC’s shattered glass and ANOMALY entering round eleven. |
| keepsake, tape, memory, returning MP4 | Gemini shots of PULSE logging the score, PROBE finding the recording, MIRROR studying a paddle and the final sunrise. A live terminal scene follows the shutdown. |
| copy, switcheroo, lesson, honor MP4 | Gemini shots of TRACE losing the trail, FEINT passing the tape, the grandmother’s lesson and ASCEND rejecting a second paddle. |
| seat, promise MP4 | Procedural animations of VECTOR’s reserved seat and ten rivals yielding to their commander. Rendered offline using projected geometry and score4. |
| voice-*.m4a, react-*.m4a | Original script in Art/dialogue.txt, timed captions in Core/Recordings.swift and in-match lines in Core/Reaction.swift. 24 dialogue masters and 66 short responses rendered locally with [Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) via kokoro-onnx. PULSE has a six-bit speaker effect and a two-tone chirp. Only the rendered audio is bundled. |
| score1 through score5 M4A | Original synthesized themes for models 1–2, 3–4, 5–7, 8–10 and the hidden challenger. The earlier Gemini music sample remains a private study outside this build. |
| signal1 through signal11, alarm, start, rail, return, reply, up, down, win, loss WAV | Original generated signals and event cues. No third-party sound samples. |
| AppIcon in Assets.xcassets | Original illustrated PULSE close-up. |

The scripts in Art are optional source tools. The checked-in media is ready to build. Run render.mjs only in a scratch checkout, since it writes the historical PULSE placeholders. chambers.mjs consumes the generated court SVG. pack.mjs expects private source sheets in the developer workspace and restores the Gemini sprites. score.mjs and tones.mjs synthesize sound. The scripts use Node, Inkscape, ImageMagick and FFmpeg during development. DejaVu Sans Mono numerals are rasterized. No tools or font files are distributed.

## Direction

| Model | Visual and behavioral brief |
|---|---|
| 01 PULSE | Short silver CRT, luminous eyes and seven vents. Track without banking. |
| 02 TRACE | Green terminal, grilles and status lights. Observe more often. |
| 03 ARC | Blue faceted orbital lens. Predict short rail rebounds. |
| 04 VECTOR | Turquoise wireframe head. Optimize the intercept. |
| 05 PROBE | Jointed industrial camera. Aim at vacant space. |
| 06 FEINT | Purple articulated mask. Show a false intention before contact. |
| 07 MIRROR | Reflective humanlike face. Learn recurring lanes. |
| 08 ADAPT | Amber multi-sensor faceplate. Alternate direct and banked attacks. |
| 09 FORECAST | Red neural crown. Sample multiple trajectories, occasionally mirror the paddle. |
| 10 ASCEND | Porcelain armor, precision gold halo. Maximum legitimate ratings. |
| 11 ANOMALY | Fractured obsidian, orange core and cyan dislocations. Temporary unauthorized protocols. |

Reference images and video were generated under the developer’s Google account for this project. [Google terms](https://policies.google.com/terms) apply. Generation and internal art review do not establish exclusive rights or trademark clearance. Confirm publication rights, credits and applicable notices before any public release. No third-party SDKs are included.
