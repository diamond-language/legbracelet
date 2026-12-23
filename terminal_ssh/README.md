# terminal_ssh

Terminal programs over SSH: people run `ssh -p 23234 you@example.com` and are in your program,
with nothing to install. A port of the design of Charm's
[Wish](https://github.com/charmbracelet/wish) to d6.

```sh
facet add terminal_ssh
```

It needs OpenSSH's server installed (`openssh-server`), but not running, and touches none of its
settings.

<!-- doc-check: skip -->
```ruby
# app.d6
require_cut "terminal_ssh"

class Counter
  def initialize()
    @count = 0
  end
  def init() = nil
  def update(msg)
    return [self, nil] unless msg.is_a?(TerminalProgram::KeyMsg)
    return [self, TerminalProgram.quit()] if msg.key() == "q"
    @count += 1
    [self, nil]
  end
  def view() = "#{@count} keys so far. q leaves."
end

server = TerminalSsh::Server.new({"keys": :any})
server.use(TerminalSsh.logging())
server.handle(TerminalSsh.program() do |session| Counter.new() end)
server.run()
```

```sh
d6 app.d6
ssh -p 23234 localhost
```

## How it works

`run` writes an `sshd` configuration of its own and starts an `sshd` with it, as the account you
run it with. For each session `sshd` starts your program again, and this time `run` calls your
handler. So:

- Clients log in with the name of the account the server runs under. Give it one of its own,
  named as you'd like people to type it, with `/bin/sh` as its shell. `sshd` turns away accounts
  whose shell is `nologin`.
- A session is a process. It shares no variables with the others, so keep what they share in a
  database. A crash ends one session.
- Everything above `run` runs for each session too. Do what only the server should do when
  `TerminalSsh::Server.session?()` is false.
- Stopping the server leaves sessions under way to end by themselves. systemd ends them too,
  unless its unit says `KillMode=process`.

A session can only reach your program: there's no shell, no forwarding and no other command.

## Who may log in

| `keys` | |
|---|---|
| `:any` | Everyone with a key. `session.key()` says which, so you can know people by it |
| `"authorized_keys"` | The keys in a file, which is read at each login |
| `["ssh-ed25519 AAAA..."]` | These keys |

`ca` is a file of CA keys, whose certificates let clients in. There are no passwords. The server
listens on `127.0.0.1` until you give it `"host": "0.0.0.0"`.

The other options are `port`, `directory` (the host key's place: keep it, since clients remember
the key), `idle` (seconds), `banner`, `env` (names of variables that sessions get), `logger`,
`program` and `sshd`.

## Sessions

`user`, `address`, `key`, `command` (as words), `command_name`, `terminal?`, `term`, `size`, `env`
and `elapsed` tell about one. `say` writes a line, `warn` writes one to standard error,
`refuse(text)` turns the client away, `exit_with(status)` sets the status, `log(level, message,
fields)` writes to the server's log, and `pass_to(argv)` hands the client to another program.

An error in a session goes to the server's log. The client only sees "Something went wrong."

## Middleware

`use` adds a callable that gets the session and one to call to go on. The first is the outermost.

| Middleware | |
|---|---|
| `logging()` | Logs sessions as they begin and end |
| `rate_limit(per_minute, burst)` | Limits each address |
| `terminal_only()` | Refuses clients without a terminal |
| `commands(names...)` | Refuses other commands |
| `git(directory, access)` | Serves Git repositories, made on their first push |
| `scp(directory, options)` | Copies files with `scp -O`, inside one directory |
| `elapsed()`, `comment(text)` | A last line |

```ruby
require_cut "terminal_ssh"

def access(name: String, session) = name == "public" ? :read : :none

server = TerminalSsh::Server.new({"keys": "authorized_keys", "host": "0.0.0.0"})
server.use(TerminalSsh.logging())
server.use(TerminalSsh.rate_limit(10))
server.use(TerminalSsh.git("repositories", access))
server.use() do |session, go_on|
  go_on.call()
  session.say("Come back soon!")
end
```

## With systemd

```ini
[Service]
User=myapp
WorkingDirectory=/srv/myapp
ExecStart=/srv/myapp/app
Restart=on-failure
```
