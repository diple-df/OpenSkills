# OpenSkills

Windows installer that sets up [OpenCode](https://opencode.ai) with a curated
skill pack, instruction policies, and plugins.

Run it once on a fresh machine, and re-run it later to pick up updates. Existing
skills are skipped, so it is safe to run repeatedly - unless you answer the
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
| `vercel-react-best-practices` | koesnuj/vercel-react-best-practices |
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

Appended to the global `AGENTS.md` as managed blocks that are replaced on every
run, leaving your own rules untouched:

- Global OpenCode policy (GitHub and remote-action rules, context usage)
- Non-interactive shell strategy for headless agent sessions

Karpathy guidance used to be merged into `AGENTS.md`; it is now neither merged
nor installed as a skill, because `ponytail` covers the same ground.

### Plugins

Registered through `opencode plugin add`, which writes the global
`opencode.json`:

| Plugin | Purpose |
|--------|---------|
| `superpowers` | planning, TDD, debugging, and review workflow skills (local path) |
| `@tarquinen/opencode-dcp` | dynamic context pruning |
| `opencode-wakatime` | WakaTime activity tracking |
| `opencode-retitle` | `/retitle` renames the current session from the transcript |
| `@slkiser/opencode-quota` | `/quota` panel for Claude, Codex, Copilot, Cursor, Gemini, OpenRouter, Kimi and Go |
| `@atonev/opencode-short-term-memory` | structured session memory that survives compaction |
| `@firecrawl/opencode` | Firecrawl developer index, Alexandria data, CLI skills |
| `opencode-see-image` | routes images to a vision model for non-vision models |
| `context-mode` | keeps tool output in a local SQLite index instead of the context window |

TUI-only sidebar widgets live in `cli.json`, not `opencode.json`:

| Sidebar widget | Purpose |
|----------------|---------|
| `@streetturtle/opencode-current-model` | model name in the status line |
| `@streetturtle/opencode-current-prompt` | prompt token count in the status line |
| `@streetturtle/opencode-session-tokens` | running token count for the session |
| `opencode-plugin-session-token-summary` | token breakdown panel: input, output, reasoning, cache read/write, cache hit ratio, turns, cost per session and subagent |
| `opencode-skills-tui` | skills sidebar with loaded state, `SKILL.md` preview, `@` insert |

Five widgets, on purpose. Every npm package in `cli.json` costs one npm registry
resolution at TUI start, and a full list of eleven pushed `Loading plugins...`
past a minute on a normal machine. If you want more, add the package to the
`$want` list inside `:cs_enable` and re-run the script; drop any you stop
reading by deleting its line there and from `cli.json`.

Order matters too, and it has a trap. The TUI builds one render list: builtins,
then every plugin declared in `opencode.json` that ships a `./tui` entry, then
the `cli.json` entries in file order. Entries are merged by package name, and a
merge keeps the first position, so a package listed in both files renders where
`opencode.json` put it. Consequence: anything in `opencode.json` sits above the
whole `cli.json` block, no matter what order you write.

That is why `opencode-skills-tui` is added and then removed from
`opencode.json` by the script. Its server half is a deliberate no-op, so it does
not need to be there, and moving it to the end of `cli.json` is the only way to
get it at the bottom of the sidebar. `@slkiser/opencode-quota` genuinely needs
its server half, so it stays in `opencode.json` and therefore renders first.
The order you get is quota, then model, prompt, session tokens, token summary,
skills. Reordering within a file is just reordering that array, but the TUI
reads the config at start, so a change lands on the next launch.

Two plugins install differently:

- `superpowers` is an npm package installed into
  `%USERPROFILE%\.config\opencode\node_modules` and registered by path, because
  the CLI only accepts npm and Git specs.
- The `@streetturtle/*` widgets ship only a `./tui` entry, so they go into the
  same `cli.json` `plugins` array. One label, `:cs_enable`, rewrites that array
  into the exact order it lists, keeping any foreign entries in front.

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
ships a V2 definition only needs the prefix removed. To do that, change the
plugin's line from `call :plugin_add_disabled` to `call :plugin_add` and re-run
the script - the package is already on disk, so this costs no download.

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
down to five and why the cost is documented at the `:cs_enable` list.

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
- Remove the `cli.json` plugin entries for the TUI widgets you kept, and drop
  their lines from the `$want` list in `:cs_enable` so a re-run does not put
  them back.
- Delete `%USERPROFILE%\.config\opencode\node_modules\superpowers` and its
  `opencode.json` entry.
- `context-mode` keeps its index in `%USERPROFILE%\.context-mode`. Remove the
  plugin first, then delete that directory if you want the stored output gone.
