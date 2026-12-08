# direnv loads a directory's environment on cd (.envrc: `use devenv`,
# `use flake`). nix-direnv caches the evaluated environment and keeps it
# from being garbage-collected. home-manager hooks it into fish by itself.
#
# Every .envrc under the home directory is trusted without `direnv allow`,
# so a repo's environment is there as soon as a shell, or the agent started
# from it, enters the repo. An .envrc is a script: clone a repo you do not
# trust outside the home directory, where direnv still asks.
{ ... }:
{
  den.aspects.direnv.provides.to-users.homeManager =
    { config, ... }:
    {
      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
        silent = true;
        config.whitelist.prefix = [ config.home.homeDirectory ];
      };
    };
}
