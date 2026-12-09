# Windows setup

**Requirements:** Windows 10 or 11 x64, a writable project folder, internet during the first build, and your own unmodified **Sonic Rush (USA), revision 0** cartridge dump (64 MiB, game code ASCE). No separate Git, Python, compiler, emulator, or launcher installation is required.

1. Extract the entire project ZIP. Keep `Build Sonic Rush.cmd` and `Build-SonicRush.ps1` together.
2. Double-click `Build Sonic Rush.cmd` and select your own `.nds` file. The script verifies the dump, downloads and checks the pinned tools, and shows the compiler's progress. The first build can take several minutes or longer.
3. Double-click `build\SonicRush\SonicRush.exe` and choose your ROM when prompted. On later runs, launch that executable directly. Do not separate it from `SDL3.dll` or `game.toml`. Keep your ROM at its original path if you want the game to remember it.

## Build from PowerShell

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Build-SonicRush.ps1 -RomPath "C:\path\to\Sonic Rush.nds"
```

Add `-CheckOnly` to validate the selected ROM without downloading or building. Add `-OutputDirectory "C:\path\to\new-folder"` if you want a separate build. The script will not overwrite a previous output. Advanced users can export their own trusted, compatible prior build with `-ExistingBuild "C:\path\to\SonicRush"`; the script copies the three runtime files and checks them against the specified ROM without recompiling. Pass `-ExistingBuild` the folder, not the executable.

## Troubleshooting

- If Windows blocks the scripts because you downloaded them, review the files first. For a trusted project ZIP, use its **Properties → Unblock** before extracting. Do not disable Windows security tools or change the machine-wide PowerShell policy.
- If the game starts in Spanish, see [controls and language settings](CONTROLS.md).
- To report a problem, include the Windows version, release or commit, step that failed, and a short redacted error excerpt. Do not attach ROMs, saves, or builds.
