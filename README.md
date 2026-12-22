# OpenSkills

Windows installer that sets up [OpenCode](https://opencode.ai) with a curated
skill pack, instruction policies, and plugins.

Run it once on a fresh machine, and re-run it later to pick up updates. The
script opens with a checklist of every skill and plugin, so you choose what to
install; tick "Delete previous skills and plugins" to wipe the previous install
first.

## Quick start

```bat
git clone https://github.com/diple-df/OpenSkills.git
cd OpenSkills
install-skills.bat
```

The very first thing the script does is show a checklist:

```
  Select what to install

  [skill]
 * [x] skill-creator
   [x] webapp-testing
   ...

  [plugin]
   [x] superpowers
   ...

  [tui]
   [x] @streetturtle/opencode-current-model
   ...

  [disabled]
   [x] @bastiangx/opencode-unmoji
   ...

   [ ] Select all
   [ ] Deselect all
   [ ] Delete previous skills and plugins
     [ Install ]

  Up/Down move  Space toggle  A all  N none  C clean  Enter install
```

Everything starts ticked. Move with the arrow keys, toggle with Space, or use
the shortcuts: `A` selects all, `N` clears all, `C` toggles the clean option,
`Enter` starts the install. Only the ticked items are installed; an item you
untick is left alone, so an already-installed skill stays on disk. Ticking
"Delete previous skills and plugins" wipes every skill directory, every
registered plugin, every local plugin folder, the TUI entries in `cli.json`,
and the managed `AGENTS.md` blocks before the selected items are installed. A
backup is a good idea before ticking it.

When there is no console (input redirected), the checklist is skipped and
everything is installed without cleaning.

Restart OpenCode afterward to load the new skills and plugins.

Requirements:

- Windows 10 1803+ (`curl.exe` is used for downloads)
- OpenCode in `PATH` (skills still install if it is missing)
- Node.js and `npm` for the plugin step
- `ffmpeg` on `PATH` and Node.js 22+ for the `brag` skill

## What gets installed

### Skills

Installed into `%USERPROFILE%\.config\opencode\skills\<name>` - 24 skills, one
directory each.

That is not the number the TUI shows. Plugins bring skills of their own, so the
pick-list is larger than this table:

| Source | Skills |
|--------|-------:|
| `~/.config/opencode/skills/` (this script) | 24 |
| `superpowers` plugin | 15 |
| `@firecrawl/opencode` plugin | 12 |

About 51 in total, depending on the OpenCode version.

| Skill | Upstream |
|-------|----------|
| `skill-creator` | anthropics/skills |
| `webapp-testing` | anthropics/skills |
| `cloudflare` | cloudflare/skills |
| `stop-slop` | hardikpandya/stop-slop |
| `human-writing` | codemistake/human-writing |
| `humanizer` | blader/humanizer |
| `vercel-react-best-practices` | vercel-labs/agent-skills (`skills/react-best-practices`) |
| `understand` | Egonex-AI/Understand-Anything |
| `design-taste-frontend` | Leonxlnx/taste-skill |
| `context-compression` | muratcankoylan/Agent-Skills-for-Context-Engineering |
| `prompt-engineering-patterns` | wshobson/agents |
| `docx` | anthropics/skills |
| `pdf` | anthropics/skills |
| `xlsx` | anthropics/skills |
| `doc-coauthoring` | anthropics/skills |
| `security-audit` | cloudflare/security-audit-skill |
| `unslop` | heydamir/unslop |
| `ppt-design-skill` | sunchaokun/PPT-Design-Skill |
| `typeui-fundamentals` | bergside/typeui |
| `modern-web-guidance` | GoogleChrome/modern-web-guidance |
| `ponytail` | DietrichGebert/ponytail |
| `ascii-art-diagrams` | jasnell/opencode-skill-ascii-art-diagrams |
| `reverse-engineer-anything` | morluto/rea |
| `brag` | latent-spaces/brag |

Each skill is fetched from the upstream `main` branch, and the installer verifies
that `SKILL.md` is present before copying it into place.

`modern-web-guidance` runs `npx modern-web-guidance` at query time, so the skill
body is small but the guides are fetched on demand. `ascii-art-diagrams` needs
Python 3 for its `scripts/grid.py` and `scripts/verify.py` helpers.
`reverse-engineer-anything` drives REA's MCP server, so it needs REA registered
with the agent and a native analysis provider for anything beyond static
inspection. The other four `rea-*` skills cover maintaining REA itself
(changelog writing, CI audits, provider tuning, tool contracts) and are not part
of the pack - pull them from `morluto/rea` if you contribute upstream.

The three prose skills split by job. `stop-slop` removes generic AI phrasing,
`human-writing` is Russian-first and rewrites reader-facing text,
`humanizer` does the same for English against the 26 documented AI tells. Load
one of them per task instead of stacking all three.

`brag` turns the current project into a short launch video. It needs Node.js 22+,
`ffmpeg` on `PATH`, and the `hyperframes` CLI (`npx hyperframes doctor`). The
skill directory is large - about 15 MB, mostly bundled music and sound effects -
so it is the slowest download in the pack. `brag-slim` is the same idea with no
bundled assets; add it separately if you want the leaner variant.

The pack keeps one skill per job. `ponytail` covers "smallest change that works",
so the overlapping `karpathy-guidelines` and `caveman` are not installed.
`ppt-design-skill` owns presentations, so the generic `pptx` reader is not
installed. `design-taste-frontend` and `unslop` cover frontend design, so the
thinner `frontend-design` is not installed.

The 16 Stitch Design Skills are not part of the pack. They only work through the
Stitch MCP server, which this script does not register; add them yourself from
`google-labs-code/stitch-skills` if you configure that server.

### Instruction packs

Appended to the global `AGENTS.md` as a managed block that is replaced on every
run, leaving your own rules untouched:

- Global OpenCode policy (GitHub and remote-action rules)

The non-interactive shell strategy that used to be merged into `AGENTS.md` is no
longer installed. Karpathy guidance used to be merged into `AGENTS.md`; it is now
neither merged nor installed as a skill, because `ponytail` covers the same ground.

### Plugins

Written into the global `opencode.json` in one pass, after the packages are
pre-warmed into the OpenCode npm cache:

| Plugin | Purpose |
|--------|---------|
| `superpowers` | planning, TDD, debugging, and review workflow skills (local path) |
| `@tarquinen/opencode-dcp` | dynamic context pruning |
| `opencode-wakatime` | WakaTime activity tracking |
| `opencode-retitle` | `/retitle` renames the current session from the transcript |
| `@atonev/opencode-short-term-memory` | structured session memory that survives compaction |
| `@firecrawl/opencode` | Firecrawl developer index, Alexandria data, CLI skills |
| `opencode-see-image` | routes images to a vision model for non-vision models |
| `context-mode` | keeps tool output in a local SQLite index instead of the context window |

TUI-only sidebar widgets live in `cli.json`, not `opencode.json`:

| Sidebar widget | Purpose |
|----------------|---------|
| `@streetturtle/opencode-current-model` | model name in the status line |
| `@streetturtle/opencode-current-prompt` | prompt token count in the status line |
| `opencode-dir-tree-tui` | file tree sidebar with git status |
| `@streetturtle/opencode-session-tokens` | running token count for the session |
| `opencode-plugin-session-token-summary` | token breakdown panel: input, output, reasoning, cache read/write, cache hit ratio, turns, cost per session and subagent |
| `opencode-skills-tui` | skills sidebar with loaded state, `SKILL.md` preview, `@` insert |

Six widgets. Every npm package in `cli.json` costs one npm registry
resolution at TUI start, and a full list of eleven pushed `Loading plugins...`
past a minute on a normal machine. If you want more, add the package to the
`:pick_items` list and `:cs_enable`, then re-run the script; drop any you stop
reading by unticking them in the checklist.

Order matters too, and it has a trap. The TUI builds one render list: builtins,
then every plugin declared in `opencode.json` that ships a `./tui` entry, then
the `cli.json` entries in file order. Entries are merged by package name, and a
merge keeps the first position, so a package listed in both files renders where
`opencode.json` put it. Consequence: anything in `opencode.json` sits above the
whole `cli.json` block, no matter what order you write.

All six widgets now live only in `cli.json`, because none of them needs a
server half (`opencode-skills-tui` and `opencode-dir-tree-tui` have a no-op
server entry, and the `@streetturtle/*` packages are TUI-only). The order you
get is current model, current prompt, dir-tree, session tokens, token summary,
skills. Reordering within a file is just reordering that array, but the TUI
reads the config at start, so a change lands on the next launch.

Two plugins install differently:

- `superpowers` is an npm package installed into
  `%USERPROFILE%\.config\opencode\node_modules` and registered by path, because
  the CLI only accepts npm and Git specs.
- The TUI widgets ship only a `./tui` entry, so they go into the same `cli.json`
  `plugins` array. One label, `:cs_enable`, rewrites that array into the exact
  order listed in `tui-want.txt`, keeping any foreign entries in front.

`opencode-see-image` is a no-op once the active model can already accept image
input. `context-mode` needs Node.js 24.15+ and Git for Windows, because it runs
sandboxed commands through Git Bash; it is free and local, and its paid hosted
Gateway is a separate product the installer never touches.

### Plugins installed but switched off

OpenCode 2 requires a plugin's default export to be an object with an `id` and
an `effect` or a `setup` function. Each of the following publishes a bare async
function at its npm `latest`, so it fails to load with `Plugin must export a
default definition with an id and an effect or setup function`:

- `@bastiangx/opencode-unmoji`
- `opencode-mermaid-renderer`
- `@franlol/opencode-md-table-formatter`
- `@spoons-and-mirrors/subtask2`
- `opencode-zellij-namer`

`@bastiangx/opencode-unmoji` is the surprising one: its bundle ends
`export { G0 as default }` with `var P7 = async (arg, opts) => ...` and
`G0 = P7`, so the default is a plain async function, not an object.

The installer still fetches them, then adds a `-<package>` entry to
`opencode.json`. The `-` prefix excludes the plugin from loading while keeping
its package installed and the descriptor in place, so a future release that
ships a V2 definition only needs the prefix removed. To do that, move the
package from the `disabled:` group to the `plugin:` group in `:pick_items` and
re-run the script - the package is already on disk, so this costs no download.

`opencode-pty` and `opencode-websearch-cited` used to sit in this list. They are
dropped: the first moved into the OpenCode monorepo as a `@opencode/pty`
daemon with no agent-facing plugin, and the second duplicates the native
`websearch` tool that OpenCode 2 ships.

### Deliberately not included

- **QualityLayer** (`maxritter/qualitylayer`) is commercial source-available
  with a seven-day trial, installs through an interactive activation of a
  licence, and duplicates the Superpowers workflow plus `security-audit`.
- **opencode-swarm** replaces the main agent, disables the built-in `explore`
  and `general` agents, and contradicts `ponytail`. Its gates are bypassed
  whenever another agent is active.
- **Lazy-loading MCP proxies** (`opencode-lazy-load`, `mcp-dispatch`) exist only
  as a single untyped `.ts` file or a zero-star helper, with no V2 entrypoint.
- **Opencode-Context-Analysis-Plugin** ships one V1 `export const` and no
  default export, and its `/context` breakdown duplicates what
  `opencode-plugin-session-token-summary` already reports in the sidebar.
- **The 16 Stitch skills** need the Stitch MCP server, which this script does
  not register.

`context-mode`, `opencode-dcp`, and `@atonev/opencode-short-term-memory` stack
without fighting: the first keeps tool output out of the window, the second
prunes what is already inside it, the third keeps decisions across compaction.

### Filmcraft MCP and startup time

A local MCP server declared in the global `opencode.json` is started once per
working directory OpenCode knows about, so a single `filmcraft` entry cost four
`node` processes and 6-12 seconds of connect time per launch on this machine.
Set `"enabled": false` there and enable it in the project that needs it, or keep
it off until you use it.

The same applies to TUI widgets. Each npm package listed in `cli.json` is
resolved against the npm registry before the terminal UI finishes starting, and
`npm view` costs 2-6 seconds per package on this machine even though the
registry itself answers in under a second. Eleven widgets meant roughly forty
seconds of `Loading plugins...` on every launch. That is why the widget list is
down to six and why the cost is documented at the `:cs_enable` list.

The installer also used to call `opencode plugin add` once per plugin against
the real `opencode.json`. Each call rewrote the config, and the running service
answered every rewrite by reloading all server plugins and making the TUI
reconcile again - that is what made the TUI sit on `Loading plugins...` after a
reinstall. The script now writes `opencode.json` in a single pass and warms the
package cache through `opencode plugin add` with `OPENCODE_CONFIG_DIR` pointed
at a throwaway directory, so the real config is never touched while the cache
is filled.

`opencode.db` also grows with every session. At 365 MB the server spends seconds
reading it before the first prompt appears. `VACUUM` compacts it without losing
history.

`opencode.db` also grows with every session. At 365 MB the server spends seconds
reading it before the first prompt appears. `VACUUM` compacts it without losing
history.

### Config file encoding

OpenCode writes `opencode.json` with a UTF-8 BOM and then refuses to parse a
config that begins with one, reporting `Invalid global configuration`. The
installer strips the BOM from `opencode.json` and `cli.json` before registering
plugins, and every file it writes itself is BOM-free.

## How it works

- `:pick` shows the checklist (generated PowerShell UI, `[Console]::ReadKey`
  without a beep), writes the ticked ids to `%TEMP%\opencode-skills-install\selection.txt`,
  and runs `:clean_previous` when "Delete previous skills and plugins" is ticked.
- `:want` is the gate: every `:install_skill` and plugin step runs only when its
  id is in the selection file. A missing file means "everything selected".
- `:install_skill` downloads `https://github.com/<repo>/archive/refs/heads/main.zip`,
  expands it into `%TEMP%\opencode-skills-install`, and copies the skill
  subdirectory into the OpenCode skills folder.
- Managed `AGENTS.md` sections are wrapped in
  `<!-- OPENCODE-MANAGED:<name>:START -->` / `:END` markers.
- `:warm_cache` fills the OpenCode npm cache by running `opencode plugin add`
  against a throwaway `OPENCODE_CONFIG_DIR`, so the real config is not touched.
- `:write_opencode` rewrites the `plugins` array of `opencode.json` in one pass:
  selected server plugins stay enabled, selected disabled plugins become `-spec`,
  other entries from this pack are dropped, foreign entries are kept in front.
- `:build_tui_want` writes the selected sidebar widgets in canonical order to
  `tui-want.txt`; `:cs_enable` applies that order to `cli.json`.
- `:fix_bom` normalises config encoding before the plugin step.
- `:clean_previous` deletes the skill folders, empties the plugin arrays in
  `opencode.json` and `cli.json`, removes local plugin directories under
  `%USERPROFILE%\.config\opencode\plugins`, and cuts the managed `AGENTS.md`
  blocks. It writes a temporary `.ps1` for the same `cmd` quoting reason.
- `:verify_config` reads `opencode.json`, `cli.json` and the skills folder back
  at the end and prints how many plugins are enabled and disabled. A run that
  dies part way through can leave both arrays empty while every package is
  already in the cache, and the summary alone would not show it.
- A summary at the end lists what was installed, skipped, and failed, and the
  script exits with `0` on success or `1` when a step failed.

## Uninstall

- Delete the skill folders under `%USERPROFILE%\.config\opencode\skills`.
- Remove the `OPENCODE-MANAGED` blocks from `%USERPROFILE%\.config\opencode\AGENTS.md`.
- Remove the plugin entries with `opencode plugin remove <package>`.
- Remove the `cli.json` plugin entries for the TUI widgets you kept, and untick
  them in the checklist (or drop their lines from `:pick_items`) so a re-run
  does not put them back.
- Delete `%USERPROFILE%\.config\opencode\node_modules\superpowers` and its
  `opencode.json` entry.
- `context-mode` keeps its index in `%USERPROFILE%\.context-mode`. Remove the
  plugin first, then delete that directory if you want the stored output gone.
