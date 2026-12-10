# Register the hosted Runpod MCP server in OmO. OAuth stays with the user;
# switching generations neither signs in nor provisions anything on Runpod.
{ ... }:
{
  den.aspects.home-runpod.provides.to-users.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      register = pkgs.writeShellApplication {
        name = "register-runpod-mcp";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.jq
        ];
        text = builtins.readFile ./runpod-mcp.sh;
      };
    in
    {
      # ReUI also writes mcp.json. Merge into the result, not a store symlink.
      home.activation.runpodMcp = lib.hm.dag.entryAfter [ "linkGeneration" "reui" ] ''
        run ${lib.getExe register} "${config.home.homeDirectory}/.omo/agent"
      '';
    };
}
