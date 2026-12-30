# Roblox Headless Starter

Build a Roblox place from a clean checkout on Windows without installing Studio or signing in to Roblox. The sample game, Three Stars, gives each player one point per distinct collectible. The same command runs locally and in GitHub Actions.

## Quick start

Use Windows x64, Git and PowerShell 7.2 or newer. The first build needs internet access to GitHub. Review [the tool pins](scripts/tools.json) before running downloaded executables.

```powershell
git clone https://github.com/spitnik11/roblox-headless-starter.git
cd roblox-headless-starter
pwsh -NoProfile -File scripts/build.ps1
```

The build downloads five tools into the ignored `.tools/` directory. It checks SHA-256 for each archive, extracted executable and the pinned Roblox type definitions. Subsequent builds verify cached executables and definitions. No global PATH changes or Roblox credentials are required.

## What the build checks

1. StyLua checks formatting and Selene lints source and tests.
2. Rojo writes a sourcemap for Luau LSP to analyze the game scripts.
3. Lune tests first contact, duplicate touches, independent players and distinct collectibles.
4. Rojo builds binary and XML places. Lune deserializes both and checks script names, classes and exact source text against the checkout.

Each run has its own directory under `build/`. Only a successful run replaces `build/latest.json`. From the repository root, find the output with:

```powershell
$run = (Get-Content build/latest.json -Raw | ConvertFrom-Json).path
Get-ChildItem $run
```

Open `ThreeStars.rbxl` in Studio and press F5 for a manual playtest. Walk through the three yellow spheres. The Stars counter should reach three and stay there on repeat touches. Headless checks do not simulate physics, player input or replication.

## Adapt the starter

Keep pure rules in modules such as [Score](src/Score.lua), and keep Roblox services in [Game](src/Game.server.lua). Update [the Rojo mapping](default.project.json), [the score tests](tests/score.luau) and [the place assertions](tests/place.luau) together when changing the game. The sample expects exactly two server scripts. Format changes with `.tools/stylua.exe src tests` before rebuilding.

For a hash mismatch, inspect the pinned release and remove only the invalid cached file before retrying. For an interrupted download, rerun the build. For a failed test, inspect the console output and the new run directory. Previous successful output remains available.

## Dependencies and license

The project uses the MIT license. Third-party tools are downloaded separately under their own licenses. See [tools.json](scripts/tools.json) for release tags, filenames and hashes. The type definitions are fetched from the exact Luau LSP revision in [setup.ps1](scripts/setup.ps1). To upgrade a tool, verify the upstream release, update its hashes and run the full build from a fresh checkout.
