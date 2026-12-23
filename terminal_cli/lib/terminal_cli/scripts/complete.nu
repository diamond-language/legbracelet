# nushell completion for PROGRAM

$env.config.completions.external.enable = true
$env.config.completions.external.completer = (do {
  let others = $env.config.completions.external.completer?
  {|words|
    if ($words.0 | path basename) != "PROGRAM" {
      if $others == null { null } else { do $others $words }
    } else {
      let lines = run-external $words.0 "__complete" ...($words | skip 1) | complete | get stdout | lines
      let found = $lines | where {|line| not ($line | str starts-with ":") } | each {|line|
        let parts = $line | split row -n 2 "\t"
        {value: $parts.0, description: ($parts | get -o 1 | default "")}
      }
      # Null leaves file names to nushell.
      if ($found | is-empty) and (":files" in $lines) { null } else { $found }
    }
  }
})
