# terminal_program

Full-screen and inline terminal programs written as a model, an update and a view. Keys,
clicks, resizes, timers and finished work arrive as messages; `update` changes the model
and returns commands; the program redraws the view, sending only the lines that changed.
It ports the design of Charm's [Bubble Tea](https://github.com/charmbracelet/bubbletea)
(MIT) to d6, on the [terminal](https://github.com/diamond-language/d6/tree/main/packages/terminal)
cut, and draws what
[terminal_paint](https://github.com/diamond-language/legbracelet/tree/main/terminal_paint) and
[terminal_widgets](https://github.com/diamond-language/legbracelet/tree/main/terminal_widgets)
make. Needs d6 2.5.0 or later.

```ruby
require_cut "terminal_program"

class Counter
  attr count: Int

  def initialize()
    @count = 0
  end

  def init() = nil

  def update(msg)
    return nil unless msg.is_a?(TerminalProgram::KeyMsg)
    return TerminalProgram.quit() if msg.key() == "q"
    @count += 1 if msg.key() == "up"
    @count -= 1 if msg.key() == "down"
    nil
  end

  def view() = "Count: #{@count}\n↑/↓ to change it, q to quit"
end

# On a terminal: TerminalProgram::Program.new(Counter.new()).run()
# Here the keys come from a String, and the drawing goes to a Recorder.
options = {"input": "\e[A\e[A\e[Bq", "output": TerminalProgram::Recorder.new()}
TerminalProgram::Program.new(Counter.new(), options).run().count()   # => 1
```

## Installation

A project needs a `Cutfile` first: `facet new` creates one along with the project, and
`facet init` adds one to an existing directory (see the [package guide](https://github.com/diamond-language/d6/blob/main/docs/packages.md)).
Then, from the project directory:

```sh
facet add terminal_program
facet install
```

This installs the cut with terminal and terminal_paint; load it with
`require_cut "terminal_program"`.

## Models

A model is any object with three methods:

- `init()` returns a command to run at the start, or nil.
- `update(msg)` returns a command or nil, changing the model in place, or `[new_model, cmd]`
  to replace the model.
- `view()` returns the screen as a String of lines.

The widgets in terminal_widgets fit inside one: call their `update(key)` with
`msg.key()` and put their `view` in yours.

## Messages

| Message | When | Reader methods |
|---|---|---|
| `KeyMsg` | A key press, named as `Terminal::Keys` names it: `"a"`, `"enter"`, `"ctrl-c"`, `"alt-b"`, `"shift-up"` (Bubble Tea 2 calls it `KeyPressMsg`) | `key`, `base`, `modifiers`, `ctrl?`, `alt?`, `shift?`, `super?` |
| `MouseMsg` | A click, release, drag, move or wheel turn (with the `"mouse"` option) | `button`, `action`, `x`, `y`, `shift`, `alt`, `ctrl`, `wheel?` |
| `WindowSizeMsg` | At the start, after each resize, and for `window_size()` | `width`, `height` |
| `PasteMsg` | A paste, between `PasteStartMsg` and `PasteEndMsg` | `text` |
| `FocusMsg`, `BlurMsg` | The terminal gained or lost focus (with `"focus"`) | |
| `TickMsg` | A `tick` or `every` timer went off | `time` (epoch seconds), `tag` |
| `ExecMsg` | A command from `exec` exited | `status`, `tag` |
| `ResumeMsg` | The program came back after `suspend` | |
| `KeyReleaseMsg` | A key released (Kitty keyboard protocol, with `keyboard(:releases)`) | `key`, and the same helpers as `KeyMsg` |
| `BackgroundColorMsg`, `ForegroundColorMsg`, `CursorColorMsg` | Answers to `request_background_color()` and the others | `color` (`"#rrggbb"`), `dark?` (background and foreground) |
| `CursorPositionMsg` | The answer to `request_cursor_position()` | `x`, `y` (from 0) |
| `TerminalVersionMsg` | The answer to `request_terminal_version()` | `name`, such as `"tmux 3.5"` |
| `DeviceAttributesMsg` | The answer to `request_device_attributes()` | `attributes`, `sixel?` |
| `KeyboardEnhancementsMsg` | The answer to `request_keyboard_enhancements()` | `flags`, `disambiguated?`, `releases?` |
| `ClipboardMsg` | The answer to `read_clipboard()` | `text`, `selection` (`"c"` or `"p"`) |
| `ImagesMsg` | The first `Picture` was loaded, or the answer to `request_images()` | `protocol`, `cell_width`, `cell_height`, `pixels?` |
| `CellSizeMsg` | The answer to `request_cell_size()` | `width`, `height` (pixels) |
| `NotificationClickedMsg` | A Kitty notification sent with an `id` was clicked | `id` |

`QuitMsg`, `InterruptMsg` and `SuspendMsg` go to the program, not to `update`, but the
`"filter"` option sees them first. Anything else is delivered as it is: the result of
`perform`, a value given to `message`, or what another thread `send`s.

Ctrl-C arrives as the key `"ctrl-c"`, since the terminal is in raw mode; quit on it if the
program should. SIGINT (from `kill`) ends the program as interrupted, SIGTERM and SIGHUP
quit it, and SIGWINCH becomes a `WindowSizeMsg`.

## Commands

Module functions make them; return one from `init` or `update`.

- `batch([cmds])` runs commands together, and `sequence([cmds])` runs them in order, each
  once the one before has delivered its message. nils are skipped.
- `tick(seconds, tag)` delivers a `TickMsg` once, after `seconds`. `every(seconds, tag)` waits
  for the wall clock's next multiple of `seconds`, so a clock changes on the second. When
  `tag` is a Callable, it is called with the time and returns the message.
- `perform(callable, [args])` calls `callable` on another thread and delivers what it
  returns: a message, a command or nil. The callable and its arguments are copied, so use a
  method or top-level def that doesn't capture local variables. Up to 32 run at once, and the rest
  wait their turn.
- `exec(argv, tag)` gives the terminal to a command, such as `$EDITOR`, until it exits, then
  delivers an `ExecMsg` (or calls `tag` with the status, when it's a Callable).
- `suspend()` stops the program the way Ctrl-Z does in a shell; `fg` brings it back with a
  `ResumeMsg`.
- `println(text)` and `printf(template, values)` print above an inline view, where the lines
  stay as the view redraws. On the alternate screen they're dropped.
- `quit()`, `interrupt()`, `message(msg)` and `window_size()`.
- `enter_alt_screen()`, `exit_alt_screen()`, `clear_screen()`, `hide_cursor()`,
  `show_cursor()`, `set_window_title(title)`, `mouse(:cells | :all | nil)`,
  `bracketed_paste(on)`, `report_focus(on)`, and `raw(sequence)` for any other escape
  sequence.

```ruby
require_cut "terminal_program"

class Clock
  attr ticks: Int

  def initialize()
    @ticks = 0
  end

  def init() = TerminalProgram.tick(0.01, "clock")

  def update(msg)
    return nil unless msg.is_a?(TerminalProgram::TickMsg)
    @ticks += 1
    @ticks == 3 ? TerminalProgram.quit() : TerminalProgram.tick(0.01, "clock")
  end

  def view() = "#{@ticks} ticks"
end

clock = TerminalProgram::Program.new(Clock.new(), {"input": nil, "output": TerminalProgram::Recorder.new()}).run()
clock.ticks()   # => 3
```

## Asking the terminal

These commands ask the terminal something, and its answer arrives as a message (see the
table above). A terminal that doesn't support a question doesn't answer, so don't wait on
one.

- `request_background_color()`, `request_foreground_color()` and `request_cursor_color()`:
  OSC 11, 10 and 12. `BackgroundColorMsg#dark?` picks a light or dark theme.
- `request_cursor_position()`, `request_terminal_version()` (XTVERSION),
  `request_device_attributes()` and `request_keyboard_enhancements()`.
- `set_clipboard(text, primary = false)` and `read_clipboard(primary = false)`: OSC 52, which
  reaches the local clipboard even over SSH where the terminal allows it.
- `keyboard(flags)` turns on the Kitty keyboard protocol: `:disambiguate` tells apart keys
  legacy terminals send alike (Ctrl-I and Tab, Escape and Alt), `:releases` adds
  `KeyReleaseMsg`s, `:all` reports every key as an escape code, and an Int sets the flags
  directly. The `"keyboard"` option does the same from the start, and the program turns the
  flags off again on the way out. Keys keep the names `Terminal::Keys` gives them.

`TerminalProgram::Replies` is the part that pulls answers out of the input before the keys
are decoded, for a program that reads the terminal itself.

## The cursor

The program hides the cursor. To show it at a place in the view, such as the caret of a
text field, return a `TerminalProgram::View` from `view()`:

```ruby
require_cut "terminal_program"

def field_view(text) = TerminalProgram::View.new("Name: #{text}", TerminalProgram::Cursor.new(6 + text.length(), 0, :bar))

field_view("ada").cursor().x()   # => 9
```

`Cursor.new(x, y, shape = :block, blink = true, color = nil)` takes a column and row from
the view's top left, a shape (`:block`, `:underline` or `:bar`), whether it blinks, and a
color (`"#rrggbb"`). The shape and color go back to the terminal's own when the program
ends.

## Images

`TerminalProgram::Image` holds RGBA pixels. `Image.from_file(path)` and `Image.decode(bytes)`
read PNGs (every color type and bit depth, interlaced or not), JPEGs (baseline and progressive,
turned the way the camera was held) and the first frame of GIFs; `Image.new(width, height,
pixels)` takes the numbers directly, in an Array or packed in a String. `bytes()` gives them back
packed, 4 bytes a pixel; `pixels()` makes an Array, 16 times as big. Both readers take the most
pixels wanted across and down, which makes big photos several times faster: read them in a
`perform`, at the size they'll show.

A `Picture` is an image in the text of a view. `picture.view()` is a block of cells to join,
pad, scroll and cut like other text, and `picture.load()` is the command that gives the program
the image. Wherever the cells end up on screen, that part of the image is drawn.

```ruby
require_cut "terminal_program"

class Poster
  def initialize(image: TerminalProgram::Image)
    @picture = TerminalProgram::Picture.new(1, image, 30, image.rows_for(30))
  end

  def init() = @picture.load()
  def update(msg) = msg.is_a?(TerminalProgram::KeyMsg) ? TerminalProgram.quit() : nil

  def view()
    frame = TerminalPaint::Style.new().border(TerminalPaint::Border.rounded())
    frame.render(@picture.view()) + "\nany key to close"
  end
end

poster = Poster.new(TerminalProgram::Image.new(60, 40))
TerminalPaint.size(poster.view())   # => [32, 13]
```

`unload()` drops it, and loading another with the same `id` replaces it. The view doesn't depend
on the terminal: with the first picture, the program asks how it shows images, and sends an
`ImagesMsg` with the `protocol` and the size of a cell (`request_images()` asks sooner, and
`"images"` in the options decides without asking):

| `protocol` | |
|---|---|
| `:kitty` | Kitty and Ghostty, and in tmux inside them with `set -g allow-passthrough on` |
| `:iterm` | iTerm2 and WezTerm |
| `:sixel` | Terminals that say they draw Sixel, such as foot, in 216 dithered colors |
| `:half_blocks` | Everything else: colored characters, two pixels each. `pixels?()` is false |

`show_image(image, x, y, columns, rows, id, protocol)` draws one over the view instead, at a fixed
place, and `hide_image(id)` takes it off.

```ruby
require_cut "terminal_program"

dot = TerminalProgram::Image.new(1, 2, [255, 0, 0, 255, 0, 0, 255, 255])
TerminalPaint.use_profile(:true_color)
dot.half_blocks(1, 1)   # => ["\x1b[38;2;255;0;0;48;2;0;0;255m▀\x1b[0m"]
```

The encoders stand alone too: `kitty_transmit(id)` with `Image.kitty_place` and
`Image.kitty_delete`, `iterm(columns, rows)`, `sixel(columns, rows, cell_width,
cell_height)`, `half_blocks(columns, rows)` for lines to put in a view, `to_png()`,
`resize(width, height)`, `fit(max_width, max_height)`, `crop(x, y, width, height)` and
`rows_for(columns)` for a height that keeps the image's shape.

## Notifications

`notify(body, title, id, urgency, unfocused_only, protocol)` sends a desktop notification
through the terminal: `:kitty` (OSC 99, with urgency `:low`, `:normal` or `:critical`,
only-when-unfocused, and a `NotificationClickedMsg` with the `id` when it's clicked),
`:osc777` (foot, Ghostty, WezTerm, rxvt) or `:osc9` (iTerm2, Windows Terminal and others).
nil picks by the terminal (`notification_protocol`).

```ruby
require_cut "terminal_program"

TerminalProgram.notification("Tests passed", "CI", nil, nil, false, :osc9)   # => "\x1b]9;CI: Tests passed\x07"
```

## Programs

`TerminalProgram::Program.new(model, options).run()` runs until the program quits and
returns the final model. It puts the terminal back as it found it on the way out, whether
the program quit, raised or got a signal. The options are a Hash:

- `"alt_screen"`: start on the alternate screen, the whole terminal (off: draw inline, below
  the prompt, and leave the last view there).
- `"mouse"`: `:cells` for clicks, the wheel and drags, `:all` for every move as well.
- `"paste"`: bracketed paste (on). `"focus"`: focus reports (off).
- `"fps"`: the most draws a second (60, at most 120). The view is drawn only after a
  message changed something.
- `"filter"`: a Callable given the model and each message, which returns the message to
  deliver, another message, or nil to drop it.
- `"renderer"`: `false` draws nothing; `println` then writes straight to the output.
- `"signals"`: `false` leaves the signal handlers alone.
- `"input"`: `:tty` (the default) reads the terminal, nil nothing, and a String is read as
  if typed.
- `"keyboard"`: Kitty keyboard protocol flags, as for `keyboard(flags)`.
- `"output"`: any object with `write` and `flush` (STDOUT); `TerminalProgram::Recorder`
  collects it. `"size"` gives `[width, height]` when the output isn't a terminal.
- `"images"`: how to show each `Picture`, instead of asking the terminal (see [Images](#images)).

`start()` runs the program on its own thread instead and returns at once. From the thread
that started it, `send(msg)` delivers a message, `quit()` and `kill()` end it (`kill` skips
the last draw), `release_terminal()` and `restore_terminal()` lend the terminal out and take
it back, and `wait()` returns the final model. The model and options are copied to the
thread, so they can't hold open files or capturing closures. After `run`, `interrupted?` and
`killed?` say how the program ended.

`TerminalProgram::Renderer` is the drawing alone: `draw(view, width, height)` rewrites the
lines that changed.

## Differences from Bubble Tea

- Commands are values, made by the module functions, not functions the program calls;
  `perform` runs your code on a thread, and its result comes back copied.
- Signal handlers stay installed after the first program: with no program running they end
  the process as the signal would.
- Ctrl-Z arrives as the key `"ctrl-z"`; return `suspend()` to act on it.
