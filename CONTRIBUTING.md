# Test and report issues

Use [New issue](https://github.com/tonjarosensei/sonic-rush-windows-beta/issues/new/choose) to file a bug, share a compatibility test, or suggest an improvement. Search [existing issues](https://github.com/tonjarosensei/sonic-rush-windows-beta/issues) first. Use one issue per problem or test setup.

## Quick playtest

1. Note the release tag or commit, OS version, and CPU architecture.
2. Follow the [Windows setup guide](WINDOWS.md). Record whether installation or building completes and the game window opens.
3. Start the first level. Check picture, sound, keyboard or controller input, and touch controls if used.
4. Save, restart the game, and confirm the save reloads. Use an expendable test slot or an isolated profile.
5. Record **Pass**, **Fail**, or **Not tested** for each check in a Compatibility test issue. If there is a specific fault, open a Bug report and link the two.

Never attach ROMs, BIOS files, saves, executable builds, account details, or full logs with local paths. Share a short, redacted error excerpt or screenshot instead.

## How reports are handled

- A report is an observation until a maintainer can reproduce it or corroborate it with trustworthy evidence. Unverified behavior stays labeled as such in any release notes.
- A bug fix should use a separate branch, include the smallest relevant test, and link to its issue from a pull request. The pull request states which OS and hardware were actually tested and what remains unverified.
- Suggestions are evaluated for impact, platform reach, and maintenance cost. A suggestion does not become an implementation commitment until selected.
