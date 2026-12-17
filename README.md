# Survivor

![Survivor](https://raw.githubusercontent.com/blazium-games/template_2d_survivor/master/docs/media/header.png)

![Survivor screenshot](https://raw.githubusercontent.com/blazium-games/template_2d_survivor/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_2d_survivor/blob/master/docs/media/preview.mp4)

Move inside a spawn region. Primary admits one foe, grants XP, and upgrades at the threshold.

Follow-on scene: `scenes/pick.tscn`.

## What you get

A tiny survivor loop you can grow. A blue ninja (the mover) walks around a grassy spawn region and a red skull (the foe) drifts toward it. Pressing primary close to the foe slashes it, admits it, and grants 1 XP: a gem flies into the XP meter at the top. Pressing primary when the foe is out of reach (more than 64 pixels away) grants nothing: that is the reject, and the reach ring flashes red with an "Out of reach" notice. The ring around the ninja turns purple when the foe is in reach. At 5 XP the pick scene opens with an upgrade card. Take it and a fresh run starts in the spawn region.

Art, sounds, music, and the m5x7 font are CC0 (see [Credits](#credits)). The HUD uses the Hub colours: a dark `#231C37` bar with an `#AD41DE` accent.

## How to play

- WASD or the d-pad moves the ninja. It stays inside the spawn region (the purple outline).
- F, left click, or the west gamepad button is primary. Use it when the red skull is inside the ring.
- After 5 in-reach presses the upgrade card appears. Press primary or click it to take the upgrade.
- Escape or Start pauses and resumes. A "Paused / Esc to resume" veil shows while halted.
- Space is mapped to `leap`, but nothing uses it yet. It is a free slot for your first new move.

## Where to start editing

- `scripts/rules.gd` holds the numbers and the reject: `CAP`, `NEED` (XP for an upgrade), and `REACH`.
- `scripts/presenter.gd` reads input in the opener, moves the mover and foe, calls the rules, and plays the feedback (slash, puff, shake, sounds).
- `scripts/hud.gd` builds the HUD in code: XP meter, notice line, pause veil, "Made with Blazium".
- `scripts/follow.gd` runs the pick scene.
- `scenes/opener.tscn` and `scenes/pick.tscn` hold the layout, sprites, sounds, and cameras. `Mover` and `Foe` are still the rule rectangles; their `Look` sprites are only visuals.
- `assets/` holds the CC0 sprites, sounds, music, and font.
- `tests/gdscript/test_loop.gd` is where a new rule gets its Autowork test.
- `tools/capture/capture.tscn` replays the demo above and prints `DEMO RESULT ok` when the loop and the reject still behave. Set `DEMO_NO_CAPTIONS=1` to hide its captions and the HUD.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the d-pad moves. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_survivor, reset_survivor, set_halt, exercise_survivor`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, from the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## Credits

Sprites, effects, sounds, and music: Ninja Adventure by pixel-boy (CC0). Font: m5x7 by Daniel Linssen (CC0). The full list of files is in [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
