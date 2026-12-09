# Sonic Rush for Windows | TJS beta

**Windows build workflow, documentation, and playtesting by Tonjaro (TJS), with AI assistance.** Built on [Fantasy003’s rush05-recomp](https://github.com/Fantasy003/rush05-recomp/tree/7719d803715a71ace02a83cddddbb4483956abb1) and the work of its upstream contributors.

This unofficial, source-only beta builds Sonic Rush for **Windows x64** using your own unmodified **Sonic Rush (USA), revision 0** Nintendo DS cartridge dump. The build downloads and verifies pinned tools. It does not include a ROM, generated game code, assets, saves, firmware dumps, or a compiled executable.

1. Extract the entire source ZIP to a writable Windows folder.
2. Run **Build Sonic Rush.cmd** and select your own compatible `.nds` file.
3. Run **build\SonicRush\SonicRush.exe** and select the ROM when prompted. Keep `SDL3.dll` and `game.toml` beside it.

[Windows guide](WINDOWS.md) · [Controls](CONTROLS.md) · [Report a compatibility test](CONTRIBUTING.md)

## Follow the project

[Download Public Beta 2](https://github.com/tonjarosensei/sonic-rush-windows-beta/releases/tag/v0.2.0-beta.2) · [Tonjaro on X](https://x.com/tonjarosensei) · [Tonjaro on Reddit](https://www.reddit.com/user/tonjarosensei/)

## What was tested

A fresh build of the tagged Windows scripts completed on one Windows PC. The newly built executable accepted the ROM, opened when passed that ROM directly, and closed cleanly. The build script’s graphical ROM chooser was checked separately. Tonjaro reported completing the single-player campaign on an earlier build. A fresh setup on a second PC, save/reload on the current beta, multiplayer, and the complete GitHub ZIP-to-first-launch flow are not yet verified.

## How to credit this project

For the Windows setup, link to [Sonic Rush for Windows | TJS beta](https://github.com/tonjarosensei/sonic-rush-windows-beta) and credit **Tonjaro (TJS)**. For the underlying recompilation, credit **Fantasy003’s rush05-recomp and upstream contributors**. [Third-party notices](NOTICE.md) explain what comes from each project. Sonic Rush and its associated marks belong to their respective owners; this is not an official release.
