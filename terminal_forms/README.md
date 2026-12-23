# terminal_forms

Forms and prompts for the terminal, a port of the design of Charm's
[Huh](https://github.com/charmbracelet/huh) to d6.

```sh
facet add terminal_forms
```

A form is one or more groups, shown a page at a time. A group is one or more fields.

```ruby
require_cut "terminal_forms"

form = TerminalForms::Form.new([
  TerminalForms::Group.new([
    TerminalForms::Select.new("burger").title("Choose your burger").options([
      TerminalForms.option("Charmburger Classic", "classic"),
      TerminalForms.option("Chickwich", "chickwich")
    ]),
    TerminalForms::MultiSelect.new("toppings").title("Toppings").options(["Lettuce", "Tomato", "Cheese"]).limit(2)
  ]),
  TerminalForms::Group.new([
    TerminalForms::Input.new("name").title("What's your name?").validate(TerminalForms.not_empty()),
    TerminalForms::Text.new("notes").title("Special instructions").limit(400),
    TerminalForms::Confirm.new("discount").title("Would you like 15% off?")
  ])
])

if form.run()
  puts("One #{form.get("burger")} for #{form.get("name")}.")
end
```

`run` returns true when the form was completed. `form.state()` is then `:completed`; otherwise
it's `:aborted` (Ctrl-C) or `:timed_out` (with `form.timeout(seconds)`). `form.values()` has
every answer by key.

## Fields

| Field | Answer | |
|---|---|---|
| `Input` | String | One line, with a placeholder, a length limit, suggestions, and `echo(:password)` |
| `Text` | String | Several lines, with `ctrl-e` to open them in your editor |
| `Select` | any value | One choice from a list, with `/` to filter it |
| `MultiSelect` | Array | Any number of choices, or up to `limit` |
| `Confirm` | Bool | Two buttons |
| `Note` | none | A title and text with `*bold*`, `_italic_` and `` `code` `` |
| `FileField` | String | A path, picked by browsing the disk |

One field on its own is a prompt:

```ruby
require_cut "terminal_forms"

name = TerminalForms::Input.new().title("What's your name?")
puts("Hey, #{name.value()}!") if name.run()
```

Every field has `title`, `description`, `validate`, `height`, `theme` and `key_map`. A
validator is a callable or block that takes the answer and returns an error message, or nil
when it's fine. `not_empty`, `min_length`, `max_length`, `length_between` and `one_of` in
`TerminalForms` make common ones.

```ruby
require_cut "terminal_forms"

port = TerminalForms::Input.new("port").title("Port").validate() do |text|
  text.match?(Regexp.new("^[0-9]+$")) ? nil : "must be a number"
end
port.set_value("http")
port.valid?()   # => false
port.error()    # => "must be a number"
```

## Answers that shape the form

`title_from`, `description_from`, `placeholder_from`, `suggestions_from` and `options_from`
work a part of a field out from other fields' answers, again whenever one changes. Results
are kept, so going back to an earlier answer is instant.

```ruby
require_cut "terminal_forms"

REGIONS = {"Canada" => ["Ontario", "Yukon"], "Mexico" => ["Jalisco", "Oaxaca"]}

country = TerminalForms::Select.new("country").title("Country").options(REGIONS.keys())
region = TerminalForms::Select.new("region")
region.title_from([country]) do |name| name == "Canada" ? "Province" : "State" end
region.options_from([country]) do |name| REGIONS[name] end

form = TerminalForms::Form.new([TerminalForms::Group.new([country, region])])
form.run({"input": "j\rj\r", "output": TerminalProgram::Recorder.new()})   # => true
form.values()   # => {"country": "Mexico", "region": "Oaxaca"}
```

For something slow, such as a request, pass `background: true` in third place
(`options_from([country], fetch_regions, true)`): the callable runs on another thread, and
the list shows a spinner until it's done. It's copied to the thread, so use a top-level `def`
that captures nothing.

`group.hide_if` leaves a whole group out while its block returns true.

## Looks and keys

`form.theme` takes `TerminalForms::Theme.charm()` (the default), `dracula()`, `catppuccin()`,
`base16()`, `base()`, or one you changed with `with`. `form.layout` takes
`TerminalForms.pages()` (the default), `stack()`, `columns(n)` or `grid(rows, columns)`.
`form.key_map` takes a `TerminalForms::KeyMap` with your own bindings.

## Screen readers

`form.accessible()` asks a line at a time instead of drawing. It's on by itself when `TERM` is
`dumb`. Let people turn it on, for example with an environment variable:

```ruby
require_cut "terminal_forms"

screen = TerminalProgram::Recorder.new()
sure = TerminalForms::Confirm.new("sure").title("Delete it?")
form = TerminalForms::Form.new([TerminalForms::Group.new([sure])]).accessible()
form.run({"input": "yes\n", "output": screen})   # => true
sure.value()     # => true
```

## Something slow

```ruby
require_cut "terminal_forms"

def bake(count: Int) = "#{count} pies"

TerminalForms::Spinner.new("Baking...", bake, [3]).run()
```

`Spinner` runs an action on another thread and returns its result, or raises what it raised.

## Inside a program

A form is a [terminal_program](https://github.com/diamond-language/legbracelet/tree/main/terminal_program) model. A program that holds one calls its
`init`, passes every message to its `update`, runs the commands that come back, draws its
`view`, and watches `state()`. The `Form` reference has an example.

A form draws on standard error when standard output isn't a terminal, so
`name=$(d6 ask.d6)` captures only what the script prints.
