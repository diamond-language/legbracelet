# terminal_log

Leveled, colorful logs for people reading a terminal. A port of the design of Charm's
[Log](https://github.com/charmbracelet/log) to d6.

```sh
facet add terminal_log
```

```ruby
require_cut "terminal_log"

TerminalLog.info("Starting oven", {"degrees": 190})
TerminalLog.warn("Almost ready", {"batch": 2})
TerminalLog.error("Failed to bake cookies", {"error": "too much sugar"})
```

These share one logger, which writes to standard error with the time, from `:info` up. Make
your own for anything else:

```ruby
require_cut "terminal_log"

file = File.open("oven.log", "w")
log = TerminalLog::Logger.new(file).level(:debug).prefix("Baking")
log.debug("Preparing batch 2", {"recipe": "oat meal"})

batch = log.with({"batch": 2})
batch.info("In the oven", {"steps": "mix\nroll\nbake"})
file.close()
puts(File.read("oven.log"))
```

```output
DEBUG Baking: Preparing batch 2 recipe="oat meal"
INFO  Baking: In the oven batch=2
  steps=
  │ mix
  │ roll
  │ bake

```

| Setter | |
|---|---|
| `level(:debug)` | The lowest level written: a name, a String such as `ENV["LOG_LEVEL"]`, or a number |
| `prefix(text)` | Goes before each message |
| `timestamp(true, format)` | The time, in a `strftime` format |
| `caller()` | The function and line that logged; `helper(name)` skips a function of yours |
| `formatter(:json)` | `:text`, `:json` or `:logfmt` |
| `styles(styles)` | A `TerminalLog::Styles`: each part, level, key and value |
| `profile(:ansi256)` | Colors, whatever the output is; unless set, only a terminal gets them |

`with(fields)` and `with_prefix(text)` make a new logger and leave the old one alone.
`writer()` is an output that logs each line written to it. `fatal` logs and ends the program
with status 1.

Values are escaped, so text from outside can't move the cursor or fake a line. Messages are
written as they are, styles and all, so put such text in a field.

## Which logger?

d6's [logger](https://github.com/diamond-language/d6/tree/main/packages/logger) cut is for
servers: plain text or JSON, to standard output. This one is for command-line tools and
development. `debug`, `info`, `warn` and `error` take the same arguments in both, so code that's
given a logger works with either.
