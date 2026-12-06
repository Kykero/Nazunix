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
# No credential is in the repo or the store. The license key lives in
# ~/.claude/settings.json, as `env.REUI_LICENSE_KEY`: Claude Code exports it
# itself, and the omo and codex launchers (omo.nix, codex.nix) source
# `reui.loadKey`, which reads it at each start. The MCP entries refer to the
# variable only when the key is there; without it each agent signs in
# through OAuth. A Codex entry changed by hand is left alone.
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
      options.reui.loadKey = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = "Shell snippet exporting REUI_LICENSE_KEY when Claude Code's settings define it.";
        default = pkgs.writeText "reui-load-key.sh" ''
          if [ -z "''${REUI_LICENSE_KEY:-}" ]; then
            REUI_LICENSE_KEY=$(${lib.getExe pkgs.jq} -r '.env.REUI_LICENSE_KEY // empty' \
              "${config.home.homeDirectory}/.claude/settings.json" 2>/dev/null)
            if [ -n "$REUI_LICENSE_KEY" ]; then
              export REUI_LICENSE_KEY
            else
              unset REUI_LICENSE_KEY
            fi
          fi
        '';
      };

      # after every other script that rewrites the same files
      config.home.activation.reui =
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
