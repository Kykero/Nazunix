{ den, ... }:
{
  # coding agents from llm-agents (numtide cache) and everything around them;
  # full-only, so the -base gateways never pull them during bootstrap
  den.aspects.profile-ai = {
    includes = [
      den.aspects.profile-ai-headless

      # the agents' desktop apps
      den.aspects.desktop-claude-app
      den.aspects.desktop-codex-app
    ];
  };
}
