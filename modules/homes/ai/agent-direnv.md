# Project environments (direnv)

Projects declare their tools in an `.envrc` (`use flake`, `use devenv`).
direnv loads it at an interactive prompt only: your shell commands have the
environment of the directory you were started in, and a `cd` to another
repo or worktree does not load that one's.

- In a directory covered by an `.envrc` that is not already loaded, run the
  project's commands through direnv: `cd <repo> && direnv exec . <command>`.
  `direnv exec` picks the environment, not the working directory, hence the
  `cd`. For pipes or several commands:
  `direnv exec . bash -c '<commands>'`.
- Prefer it to `nix develop`, `nix shell` or installing a tool: the
  environment is cached, so only the first run, or the first after a change
  to the project's Nix files, is slow. Give that one a long timeout.
- If a repo has no `.envrc`, do not add one unless asked; use what the repo
  documents.
- Every `.envrc` under the home directory is allowed automatically. If
  direnv says one is blocked, show the user what it runs and let them
  decide; do not run `direnv allow` yourself.
