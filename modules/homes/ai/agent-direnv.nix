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
#
# Codex has no rules folder for instructions, only ~/.codex/AGENTS.md, a
# file people also edit by hand. Activation keeps the rule there as one
# block between markers and leaves the rest of the file alone.
{ ... }:
{
  den.aspects.home-agent-direnv.provides.to-users.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      block = pkgs.writeText "codex-direnv-rule.md" ''
        <!-- nazunix direnv: begin -->
        ${builtins.readFile ./agent-direnv.md}<!-- nazunix direnv: end -->
      '';
    in
    {
      home.file.".claude/rules/direnv.md" = {
        force = true;
        source = ./agent-direnv.md;
      };

      home.activation.codexDirenvRule = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        f="${config.home.homeDirectory}/.codex/AGENTS.md"
        tmp=$(mktemp)
        if [ -s "$f" ]; then
          ${lib.getExe pkgs.perl} -0pe \
            's/\n*<!-- nazunix direnv: begin -->(?:(?!<!-- nazunix direnv: begin).)*?<!-- nazunix direnv: end -->\n?/\n/s; s/\A\n+//; s/\n*\z/\n\n/ if /\S/' \
            "$f" > "$tmp"
        fi
        cat ${block} >> "$tmp"
        if ! ${pkgs.diffutils}/bin/cmp -s "$tmp" "$f"; then
          run install -D -m 644 "$tmp" "$f"
        fi
        rm -f "$tmp"
      '';
    };
}
