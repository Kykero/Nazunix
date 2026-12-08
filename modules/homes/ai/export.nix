# homeModules.ai: the aspects of profile-ai-headless as one home-manager
# module, for flakes that do not use den. The llm-agents and Collie packages
# come from this flake's inputs, everything else from the importer's pkgs.
#
# The aspects reach users through provides.to-users, which den delivers only
# inside a host: resolving the profile itself yields an empty module. Each
# provides.to-users is an aspect of its own, so those are resolved instead.
# An aspect listed in the profile must therefore not rely on `includes` of
# its own, they would be left out of the export.
{ den, ... }:
{
  flake.homeModules.ai = {
    _class = "homeManager";
    imports = [
      (den.lib.aspects.resolve "homeManager" {
        name = "ai-export";
        includes = map (aspect: aspect.provides.to-users) den.aspects.profile-ai-headless.includes;
      })
    ];
  };
}
