# A standing rule for the agents: run a project's commands through
# `direnv exec`. direnv (homes/shell/direnv.nix) hooks the interactive
# prompt only, so an agent has the environment of the directory it was
# started in, and nothing more when its commands move to another repo.
# Without the rule it falls back on `nix develop` or `nix shell`, which
# evaluate again instead of using nix-direnv's cache.
#
# Global, like the coordinator rule (omo-pi.nix): Claude Code and OmO both
# read ~/.claude/rules/. `force` lets the link replace a copy written by
# hand.
{ ... }:
{
  den.aspects.home-agent-direnv.provides.to-users.homeManager = {
    home.file.".claude/rules/direnv.md" = {
      force = true;
      source = ./agent-direnv.md;
    };
  };
}
