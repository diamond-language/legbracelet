# terminal_motion

Motion for terminal animations: a damped spring, and projectiles. A port of Charm's
[Harmonica](https://github.com/charmbracelet/harmonica) to d6. It has no dependencies and
draws nothing, so it can move anything that's a number.

```sh
facet add terminal_motion
```

A spring pulls a value to a target. Keep the position and velocity, and give them back each
frame:

```ruby
require_cut "terminal_motion"

spring = TerminalMotion::Spring.new(TerminalMotion.fps(60), 6.0, 1.0)
column = 0.0
velocity = 0.0
120.times() do
  column, velocity = spring.update(column, velocity, 40)
end
column.round()   # => 40
```

The three numbers are the time step, the frequency (how fast it pulls) and the damping:

| Damping | Motion |
|---|---|
| under 1 | Overshoots and swings back: springy |
| 1 | Arrives as fast as it can without overshooting |
| over 1 | Arrives slower, without overshooting |

A projectile flies on its own, with a position, a velocity and an acceleration:

```ruby
require_cut "terminal_motion"

spark = TerminalMotion::Projectile.new(
  TerminalMotion.fps(60),
  TerminalMotion.vector(10, 20),
  TerminalMotion.vector(3, -15),
  TerminalMotion.terminal_gravity()
)
spark.update().y() < 20   # => true
```

`terminal_gravity()` pulls down the screen, where rows count downward. `gravity()` is for
y going up.

In a [terminal_program](https://github.com/diamond-language/legbracelet/tree/main/terminal_program)
model, do a step for each `TerminalProgram.tick(TerminalMotion.fps(60))`, and stop ticking when
`TerminalMotion::Spring.settled?(position, velocity, target)`.

The spring is Ryan Juckett's
[damped simple harmonic motion](https://www.ryanjuckett.com/damped-springs/).
