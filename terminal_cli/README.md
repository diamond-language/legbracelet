# terminal_cli

Command-line programs with commands, flags, good-looking help and errors, shell completions
and man pages. A port of the design of Charm's [Fang](https://github.com/charmbracelet/fang)
to d6, with a command tree of its own.

```sh
facet add terminal_cli
```

```ruby
require_cut "terminal_cli"

app = TerminalCli::Command.new("oven").summary("Bakes things").version("1.2.0")
app.examples("
  # A loaf of rye:
  oven bake bread --kind rye --degrees 220
")

bake = TerminalCli::Command.new("bake <what>...").summary("Bake something")
bake.flag("degrees", 190, "how hot", {"short": "d"})
bake.flag("kind", "plain", "what sort", {"short": "k", "choices": ["plain", "rye"]})
bake.run() do |call|
  call.say("Baking #{call["kind"]} #{call.args().join(" and ")} at #{call["degrees"]}")
end

app.add(bake)
status = app.execute(ARGV)
```

End your program with `exit(status)`.

## Commands

A command's usage line says what it takes. `<what>` must be given, `[where]` may be, and `...`
means any number more; anything else is refused before your block runs.

| Setter | |
|---|---|
| `run() do \|call\|` | What it does. Without one, a command shows its help |
| `add(commands...)` | Commands under it, as deep as you like |
| `flag(name, default, description, options)` | A flag; the default decides what it takes |
| `summary`, `details`, `examples`, `section` | Its help |
| `aliases`, `hide`, `deprecate` | Other names, and leaving it out of help |
| `add_group(id, title)`, `in_group(id)` | Headings for the commands under it |
| `before`, `after` | Blocks to run around it and every command under it |
| `complete() do \|typed, before\|` | Completions for its arguments |

A Bool flag is on or off, an Int or Float takes a number, a String takes text, `nil` is text
that may be missing, and an Array collects every use. Options are `short`, `choices`,
`required`, `inherited` (the commands under it have it too), `count` (`-vvv`), `complete` and
`hidden`.

The block gets a `TerminalCli::Call`: `call.args()`, `call["degrees"]`,
`call.given?("degrees")`, `call.say(text)`. Whatever it raises is shown as an error, and the
status is 1. Raise `TerminalCli::UsageError` to point at `--help` too.

## What every program gets

- `--help` (`-h`) on every command, and `--version` (`-v`) with `version`.
- `help`, `completion bash|zsh|fish|nushell` and a hidden `man`, for a program with commands.
  For one without, whose words are all arguments, call `completion_script(shell)` and
  `man_page()`.
- A suggestion for a mistyped command or flag.
- Colors on a terminal, for its dark or light background, and plain text anywhere else.

```sh
oven completion bash > ~/.local/share/bash-completion/completions/oven
oven man | man -l -
```

## Colors

`TerminalCli::Theme.standard` has Charm's colors and `TerminalCli::Theme.ansi` the terminal's
own 16. Give `theme` a function that picks one:

```ruby
require_cut "terminal_cli"

def theme(dark: Bool) = TerminalCli::Theme.standard(dark).with({"title": "#ff8000"})
app = TerminalCli::Command.new("oven").theme(theme)
```
