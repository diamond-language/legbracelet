# legbracelet

Terminal user interfaces for [d6](https://github.com/diamond-language/d6), ported from
the design of [Charm](https://charm.sh)'s Go libraries. Each directory is a cut (a d6
package) published to the [registry](https://cuts.rolld6.codes):

| Cut | Ports | What it does |
|---|---|---|
| [terminal_paint](terminal_paint) | [Lip Gloss](https://github.com/charmbracelet/lipgloss) | Colors, borders, padding, layout, tables, lists and trees |
| [terminal_widgets](terminal_widgets) | [Bubbles](https://github.com/charmbracelet/bubbles) | Text input and area, list, table, viewport, file picker, spinner, progress, timers |
| [terminal_markdown](terminal_markdown) | [Glamour](https://github.com/charmbracelet/glamour) | Markdown drawn for the terminal, with highlighted code |
| [terminal_program](terminal_program) | [Bubble Tea](https://github.com/charmbracelet/bubbletea) | Programs as a model, update and view: messages, commands, timers and a diffing renderer |
| [terminal_forms](terminal_forms) | [Huh](https://github.com/charmbracelet/huh) | Forms and prompts: text, choices, confirmations and files, with validation, themes and an accessible mode |
| [terminal_motion](terminal_motion) | [Harmonica](https://github.com/charmbracelet/harmonica) | Springs and projectiles for animations |
| [terminal_log](terminal_log) | [Log](https://github.com/charmbracelet/log) | Leveled, colorful logs with fields, prefixes and styles, or JSON and logfmt |
| [terminal_cli](terminal_cli) | [Fang](https://github.com/charmbracelet/fang) | Command-line programs: commands, flags, styled help and errors, completions and man pages |
| [terminal_ssh](terminal_ssh) | [Wish](https://github.com/charmbracelet/wish) | Terminal programs over SSH: sessions, keys, middleware, Git and scp |

They build on the [terminal](https://github.com/diamond-language/d6/tree/main/packages/terminal)
cut from the d6 repository, which reads keys and the mouse and redraws the screen. Install
one with facet, from a project that has a `Cutfile`:

```sh
facet add terminal_widgets
facet install
```

Each cut's README describes it, and the [d6 docs site](https://rolld6.codes/docs/cuts/)
has their API references.

## Working on it

`make test` runs every cut's tests with `d6` and `facet` from your `PATH` (or `DIAMOND_BIN` and
`FACET_BIN`). Each `test.sh` packs the cuts into a scratch project with
`tools/install_local_cuts.sh`, so tests load what would be published. CI runs them against the
oldest d6 the cuts accept and the latest release.

`registry/cuts.json` lists the versions to publish and `registry/inventory.json` is the
reviewed inventory for them. Both are checked by the d6 repository's registry tools, which
publish from here (see [AGENTS.md](AGENTS.md)).

## License

MIT. Each cut's LICENSE also carries the notice of the Charm library whose design it ports.
