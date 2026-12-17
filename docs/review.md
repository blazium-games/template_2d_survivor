# Survivor starter review (phase 2: art, sound, flair)

## What was missing or weak

- Readability: the mover, the foe, and the spawn region were flat ColorRects (a white square, a red square, a dark box). Nothing showed the 64 px reach, so the reject (an out-of-reach press) looked like a dropped input.
- Feedback: an in-reach press changed nothing on screen. XP was invisible until the pick scene opened. There was no HUD, no notice for the reject, and no sign of the pause (the tree froze with no veil).
- Art: no sprites, no font, no tiles. The pick scene was one gold rectangle on a grey field with no text.
- Audio: none.
- Docs: README images used relative paths (they break in the release zip, which leaves out docs/media). No credits section, no "Publish on Blazium Games" section.

## What changed

- Art (CC0, Ninja Adventure by pixel-boy): a blue ninja for the mover and a red skull for the foe, both animated from their 4-direction sheets, with drop shadows; a tiled grass patch for the spawn region (bright) and the area outside it (dimmed), with a purple outline on the region edge. `Mover`, `Foe`, and `SpawnRegion` stay the same ColorRects with the same rects (now transparent), so the rules, tests, MCP tools, and the capture driver are unchanged. The visuals are `Look` / `Shadow` children.
- Reach ring: a 64 px circle around the ninja, dim white when the foe is out of reach and purple when it is in reach. A rejected press flashes it red.
- Juice: a slash arc toward the foe on every press (faint on a miss), a smoke puff and a squash-and-flash on the foe for a hit, a gentle screen shake, and a gem that flies from the foe into the XP meter. The foe now stops a 30 px gap short of the ninja so both sprites stay readable (reach is 64 px, so the rule is not affected). Level-up waits 0.35 s with a "Level up!" notice before the pick scene opens.
- HUD (`scripts/hud.gd`, m5x7 font, Hub colours #231C37 / #AD41DE): title, XP meter with "XP n / 5", a notice line for each outcome ("Hit! +1 XP", "Out of reach: get within 64 px of the foe", "Cap reached", "Level up!"), a controls line, a "Paused / Esc to resume" veil, and "Made with Blazium".
- Pick scene: a dark Hub-coloured card with an accent band, the attack-upgrade icon (bobbing), "Sharper strike", "F or click to take", a "LEVEL UP" title, and the ninja beside it. The card pops in and fades out on take. `PickCard` keeps its node name and rect.
- Sound: hit, gem, out-of-reach, level-up jingle, and take sounds (mono Ogg, quiet by default), plus a soft music loop (-22 dB) kept on the root so it continues across scenes.
- Project: nearest filtering for pixel art, the m5x7 theme font (antialiasing off), and the Hub base colour as the clear colour.
- Capture driver: captions moved to the bottom so they do not cover the HUD; `DEMO_NO_CAPTIONS=1` hides captions and HUD for clean header frames.
- README: absolute media URLs, header image, updated "What you get" / "How to play" / "Where to start editing", "Publish on Blazium Games", and "Credits". `assets/CREDITS.md` lists every copied file.

## Still left

- The upgrade is cosmetic: taking "Sharper strike" sets `upgraded` and starts a fresh run. A real game needs an effect (for example a larger `REACH`) and a test for it.
- There is still one foe. The `CAP` of 8 admits is never reached in normal play, so the "Cap reached" notice is only reachable through the MCP `exercise_survivor` tool.
- No hit points or lose condition; the foe never hurts the ninja.
- `leap` (Space) is still unused.
- The world camera zoom is 1.9, so pixel art is scaled by a non-integer factor; a few pixels look slightly uneven.
- The take sound is cut after about 0.3 s when the scene changes back to the opener.
