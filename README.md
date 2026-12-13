# OpenSkills

Windows installer that sets up [OpenCode](https://opencode.ai) with a curated
skill pack, instruction policies, and plugins.

Run it once on a fresh machine, and re-run it later to pick up updates. Existing
skills are skipped, so it is safe to run repeatedly — unless you answer the
optional cleanup prompt with `Y`, which wipes the previous install first.

## Quick start

```bat
git clone https://github.com/diple-df/OpenSkills.git
cd OpenSkills
install-skills.bat
```

The very first thing the script does is ask:

```
  Remove the previously installed skills, plugins and
  AGENTS.md blocks first? [y/N]
Delete previous install? [y/N]
```

Answer `N` (or press Enter, or wait 30 seconds) to keep everything and only add
what is missing. Answer `Y` for a clean slate: every skill directory, every
registered plugin, every local plugin folder, the TUI entries in `cli.json`, and
the managed `AGENTS.md` blocks are removed first, then the pack installs from
scratch. A backup is a good idea before `Y`.

Restart OpenCode afterward to load the new skills and plugins.

Requirements:

- Windows 10 1803+ (`curl.exe` is used for downloads)
- OpenCode in `PATH` (skills still install if it is missing)
- Node.js and `npm` for the plugin step
- `ffmpeg` on `PATH` and Node.js 22+ for the `brag` skill

## What gets installed

### Skills

Installed into `%USERPROFILE%\.config\opencode\skills\<name>` — 46 skills, one
directory each.

That is not the number the TUI shows. Plugins bring skills of their own, so the
pick-list is larger than this table:

| Source | Skills |
|--------|-------:|
| `~/.config/opencode/skills/` (this script) | 46 |
| `superpowers` plugin | 15 |
| `@firecrawl/opencode` plugin | 12 |

About 76 in total, depending on the OpenCode version.

| Skill | Upstream |
|-------|----------|
| `skill-creator` | anthropics/skills |
| `webapp-testing` | anthropics/skills |
| `cloudflare` | cloudflare/skills |
| `stop-slop` | hardikpandya/stop-slop |
| `vercel-react-best-practices` | koesnuj/vercel-react-best-practices |
| `understand` | Egonex-AI/Understand-Anything |
| `design-taste-frontend` | Leonxlnx/taste-skill |
| `caveman` | JuliusBrussee/caveman |
| `context-compression` | muratcankoylan/Agent-Skills-for-Context-Engineering |
| `prompt-engineering-patterns` | wshobson/agents |
| `frontend-design` | anthropics/skills |
| `docx` | anthropics/skills |
| `pdf` | anthropics/skills |
| `pptx` | anthropics/skills |
| `xlsx` | anthropics/skills |
| `doc-coauthoring` | anthropics/skills |
| `security-audit` | cloudflare/security-audit-skill |
| `unslop` | heydamir/unslop |
| `ppt-design-skill` | sunchaokun/PPT-Design-Skill |
| `typeui-fundamentals` | bergside/typeui |
| `modern-web-guidance` | GoogleChrome/modern-web-guidance |
| `ponytail` | DietrichGebert/ponytail |
| `ascii-art-diagrams` | jasnell/opencode-skill-ascii-art-diagrams |
| `karpathy-guidelines` | multica-ai/andrej-karpathy-skills |
| `reverse-engineer-anything` | morluto/rea |
| `rea-analysis-optimization` | morluto/rea |
| `rea-changelog-update` | morluto/rea |
| `rea-ci-tests-audit` | morluto/rea |
| `rea-tool-design` | morluto/rea |
| `brag` | latent-spaces/brag |
| `stitch-code-to-design` | google-labs-code/stitch-skills |
| `stitch-generate-design` | google-labs-code/stitch-skills |
| `stitch-manage-design-system` | google-labs-code/stitch-skills |
| `stitch-extract-design-md` | google-labs-code/stitch-skills |
| `stitch-extract-static-html` | google-labs-code/stitch-skills |
| `stitch-upload-to-stitch` | google-labs-code/stitch-skills |
| `stitch-react-components` | google-labs-code/stitch-skills |
| `stitch-react-native` | google-labs-code/stitch-skills |
| `stitch-react-vite-dashboard` | google-labs-code/stitch-skills |
| `stitch-remotion` | google-labs-code/stitch-skills |
| `stitch-shadcn-ui` | google-labs-code/stitch-skills |
| `stitch-design-md` | google-labs-code/stitch-skills |
| `stitch-enhance-prompt` | google-labs-code/stitch-skills |
| `stitch-site-md` | google-labs-code/stitch-skills |
| `stitch-loop` | google-labs-code/stitch-skills |
| `stitch-taste-design` | google-labs-code/stitch-skills |

Each skill is fetched from the upstream `main` branch, and the installer verifies
that `SKILL.md` is present before copying it into place.

`modern-web-guidance` runs `npx modern-web-guidance` at query time, so the skill
body is small but the guides are fetched on demand. `ascii-art-diagrams` needs
Python 3 for its `scripts/grid.py` and `scripts/verify.py` helpers.
The `rea-*` skills drive REA's MCP server, so they need REA registered with the
agent and a native analysis provider for anything beyond static inspection.

`brag` turns the current project into a short launch video. It needs Node.js 22+,
`ffmpeg` on `PATH`, and the `hyperframes` CLI (`npx hyperframes doctor`). The
skill directory is large — about 15 MB, mostly bundled music and sound effects —
so it is the slowest download in the pack. `brag-slim` is the same idea with no
bundled assets; add it separately if you want the leaner variant.

The `stitch-*` skills are the 16 Stitch Design Skills, flattened from Google
Labs' three plugin bundles. Every one of them drives the **Stitch MCP server**,
which is not installed by this script — until you register it they load but do
nothing useful. Setup: create an API key at stitch.withgoogle.com and add
`https://stitch.googleapis.com/mcp` to the `mcp` section of
`~/.config/opencode/opencode.json`. They also depend on each other: for example
`stitch-code-to-design` chains `extract-static-html`, `extract-design-md`, and
`upload-to-stitch`, so install the whole set rather than cherry-picking.

### Instruction packs

Appended to the global `AGENTS.md` as managed blocks that are replaced on every
run, leaving your own rules untouched:

- Global OpenCode policy (GitHub and remote-action rules, context usage)
- Non-interactive shell strategy for headless agent sessions

Karpathy guidelines and REA guidance used to be merged into `AGENTS.md`; both
are now proper skills (`karpathy-guidelines` and the `rea-*` set) that load only
when relevant instead of sitting in every session's context.

### Plugins

Registered through `opencode plugin add`, which writes the global
`opencode.json`:

| Plugin | Purpose |
|--------|---------|
| `superpowers` | planning, TDD, debugging, and review workflow skills (local path) |
| `@tarquinen/opencode-dcp` | dynamic context pruning |
| `opencode-wakatime` | WakaTime activity tracking |
| `opencode-skills-tui` | skills sidebar with loaded state, `SKILL.md` preview, `@` insert |
| `opencode-dir-tree-tui` | file tree sidebar with Git status and ignore rules |
| `cache-stats` | cache hit rate, token split, and cost per session and subagent |
| `@atonev/opencode-short-term-memory` | structured session memory that survives compaction |
| `@firecrawl/opencode` | Firecrawl developer index, Alexandria data, CLI skills |
| `opencode-see-image` | routes images to a vision model for non-vision models |

Two more are TUI-only sidebar widgets. They are not in the table above because
they live in `cli.json`, not `opencode.json`:

| Sidebar widget | Purpose |
|----------------|---------|
| `@streetturtle/opencode-current-model` | current model and provider; click to open the model picker |
| `@streetturtle/opencode-current-prompt` | keeps the latest user prompt visible while you read the reply |

Two plugins install differently:

- `superpowers` is an npm package installed into
  `%USERPROFILE%\.config\opencode\node_modules` and registered by path, because
  the CLI only accepts npm and Git specs.
- `cache-stats` (nmdra/opencode-cache-stats) is not published to npm. The
  installer copies its plugin directory to
  `%USERPROFILE%\.config\opencode\plugins\cache-stats` and enables it in
  `cli.json`, which is where TUI-only plugins must live.
- `@streetturtle/opencode-current-model` and
  `@streetturtle/opencode-current-prompt` ship only a `./tui` entry, so they go
  into the same `cli.json` `plugins` array. One label, `:cs_enable`, appends all
  three TUI descriptors and skips any that are already listed.

`opencode-see-image` is a no-op once the active model can already accept image
input.

### Plugins installed but switched off

OpenCode 2 requires a plugin's default export to be an object with an `id` and
an `effect` or a `setup` function. Each of the following publishes a bare async
function at its npm `latest`, so it fails to load with `Plugin must export a
default definition with an id and an effect or setup function`:

- `opencode-pty`
- `opencode-mermaid-renderer`
- `@franlol/opencode-md-table-formatter`
- `@spoons-and-mirrors/subtask2`
- `opencode-zellij-namer`
- `opencode-websearch-cited`

The installer still fetches them, then adds a `-<package>` entry to
`opencode.json`. The `-` prefix excludes the plugin from loading while keeping
its package installed and the descriptor in place, so a future release that
ships a V2 definition only needs the prefix removed. To do that, change the
plugin's line from `call :plugin_add_disabled` to `call :plugin_add` and re-run
the script — the package is already on disk, so this costs no download.

### Config file encoding

OpenCode writes `opencode.json` with a UTF-8 BOM and then refuses to parse a
config that begins with one, reporting `Invalid global configuration`. The
installer strips the BOM from `opencode.json` and `cli.json` before registering
plugins, and every file it writes itself is BOM-free.

## How it works

- `:install_skill` downloads `https://github.com/<repo>/archive/refs/heads/main.zip`,
  expands it into `%TEMP%\opencode-skills-install`, and copies the skill
  subdirectory into the OpenCode skills folder.
- Managed `AGENTS.md` sections are wrapped in
  `<!-- OPENCODE-MANAGED:<name>:START -->` / `:END` markers.
- `:plugin_add` prefers `opencode plugin add` and falls back to editing
  `opencode.json` directly when the CLI is missing or fails.
- `:fix_bom` normalises config encoding before the plugin step.
- `:ask_clean_previous` asks the `[y/N]` question and, on `Y`, runs
  `:clean_previous`, which deletes the skill folders, empties the plugin arrays
  in `opencode.json` and `cli.json`, removes local plugin directories under
  `%USERPROFILE%\.config\opencode\plugins`, and cuts the managed `AGENTS.md`
  blocks. Both write a temporary `.ps1` for the same `cmd` quoting reason.
- `:plugin_add_disabled` installs a package and then records it with a `-`
  prefix, so the descriptor stays in `opencode.json` without the plugin loading.
  Its PowerShell body is written to a temporary script, because a
  `powershell -Command` string loses quotes on the way through `cmd`.
- A summary at the end lists what was installed, skipped, and failed, and the
  script exits with `0` on success or `1` when a step failed.

## Uninstall

- Delete the skill folders under `%USERPROFILE%\.config\opencode\skills`.
- Remove the `OPENCODE-MANAGED` blocks from `%USERPROFILE%\.config\opencode\AGENTS.md`.
- Remove the plugin entries with `opencode plugin remove <package>`.
- Delete `%USERPROFILE%\.config\opencode\plugins\cache-stats` and remove the
  three `cli.json` plugin entries (`cache-stats`, `current-model`,
  `current-prompt`).
- Delete `%USERPROFILE%\.config\opencode\node_modules\superpowers` and its
  `opencode.json` entry.
