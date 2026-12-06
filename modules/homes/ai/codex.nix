# Codex CLI from llm-agents (numtide), signed in with the ChatGPT
# subscription (`codex login`, state in ~/.codex/auth.json, never in the
# repo). A plain package, not programs.codex: herdr's integration writes
# ~/.codex/{config.toml,hooks.json}. Built from source upstream, so it
# must come from cache.numtide.com (nix/caches.nix).
#
# `codex` is a launcher that loads the ReUI license key for its MCP client
# (reui.nix). It execs the real binary instead of going through wrapProgram,
# which would rename the process `.codex-wrapped`: herdr detects agents by
# process name.
{ inputs, ... }:
{
  den.aspects.home-codex.provides.to-users.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}) codex;
      launcher = pkgs.writeShellScriptBin "codex" ''
        . ${config.reui.loadKey}
        exec ${codex}/bin/codex "$@"
      '';
    in
    {
      # the package stays for its completions; the launcher wins on bin/codex
      home.packages = [
        (lib.hiPrio launcher)
        codex
      ];
    };
}
