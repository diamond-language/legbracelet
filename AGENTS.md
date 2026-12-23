# Agent instructions

legbracelet holds d6 cuts that port Charm's terminal libraries (Lip Gloss, Bubbles, Glamour,
Bubble Tea, Huh). The language, the `terminal` cut they depend on, and the registry tooling live in
the d6 repository (`../d6` in the workspace).

- Land changes through a branch and pull request; merge on a green CI run of the rebased head.
  Track work in GitHub issues on this repository.
- Run `make test` with a release build of d6 (`DIAMOND_BIN=../d6/build/d6 FACET_BIN=../d6/build/facet`).
  Check the `##` doc examples and READMEs with d6's `tools/check_doc_examples.d6`.
- Every code change to a cut needs a version bump in its `Cutfile`, a matching entry in
  `registry/cuts.json`, and a regenerated `registry/inventory.json`:
  `../d6/build/d6 ../d6/tools/prepare_registry_seed.d6 DEST --selection registry/cuts.json --packages $PWD --external ../d6/docs/registry-launch-inventory.json --baseline registry/inventory.json`,
  then copy `DEST/inventory.json`. Caret ranges on 0.x don't cross a minor, so widen a
  dependent's range when its dependency's minor moves. README and `##` changes alone need no bump.
- Publish bumped cuts right after merge with the d6 publish procedure, pointed at this
  repository, and record it in d6's `applications/registry/deploy/PRODUCTION.md`. Then
  update the pinned commit in d6's `applications/registry/external-cuts.json`, so the docs
  site shows the published version.
- Test behavior that needs a real terminal (terminal_program's raw mode, signals, exec,
  suspend, images) in a private tmux server: `tmux -L NAME new-session -d`, `send-keys`,
  `capture-pane -p`, then `kill-server`. Never in the owner's own tmux or terminal.
- Keep each cut's LICENSE notice of the Charm library it ports. Port designs, not code.
