{ den, ... }:
{
  # the coding agents and everything around them that runs without a
  # graphical session; also exported as homeModules.ai (homes/ai/export.nix)
  den.aspects.profile-ai-headless = {
    includes = [
      # agents
      den.aspects.home-claude-code
      den.aspects.home-codex

      # multiplexers and what hangs off herdr
      den.aspects.home-herdr
      den.aspects.home-herdr-integrations
      den.aspects.home-omo
      den.aspects.home-omo-graph
      den.aspects.home-omo-pi
      den.aspects.home-herdr-projects
      den.aspects.home-zoetrope
      den.aspects.home-collie
      den.aspects.home-clauth

      # standing rules
      den.aspects.home-agent-direnv

      # agent tooling: plugins, SuperClaude, MCP servers, ReUI, rtk, graphify
      den.aspects.home-claude-plugins
      den.aspects.home-superclaude
      den.aspects.home-claude-mcp-context7
      den.aspects.home-claude-mcp-serena
      den.aspects.home-rea
      den.aspects.home-reui
      den.aspects.home-runpod
      den.aspects.home-rtk
      den.aspects.home-graphify
    ];
  };
}
