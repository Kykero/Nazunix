# ReUI (reui.io): the design system every UI project here builds on. Its
# agent skill goes to ~/.claude/skills (Claude Code) and ~/.agents/skills
# (OmO), its MCP server to Claude Code, OmO and Codex: what
# `curl https://mcp.reui.io/install | node -` does globally, without running it.
#
# The skill is not pinned. Upstream serves only the latest bundle, from a
# URL without a version, so a fixed hash would break every rebuild after an
# upstream edit; and it is meant to match the hosted MCP server. Activation
# downloads it instead and keeps the installed copy when offline.
#
# No credential is in the repo. Claude Code's entry refers to
# REUI_LICENSE_KEY when ~/.claude/settings.json defines it under `env`, and
# signs in through OAuth otherwise; OmO signs in with `/mcp auth reui`. An
# existing Codex entry is left alone.
{ ... }:
{
  den.aspects.home-reui.provides.to-users.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # after every other script that rewrites the same files
      home.activation.reui =
        lib.hm.dag.entryAfter
          [
            "linkGeneration"
            "claudeMcpContext7"
            "claudeMcpSerena"
            "mcpRea"
            "herdrIntegrations"
          ]
          ''
            run ${lib.getExe pkgs.python3} ${./reui-sync.py} "${config.home.homeDirectory}"
          '';
    };
}
