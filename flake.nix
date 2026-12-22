{
  description = "Nazunix - NixOs Configuration based on Den Framework";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    import-tree.url = "github:denful/import-tree";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    den.url = "github:denful/den";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # ── coming later, kept here so this file never needs rethinking ──
    # sops-nix = { url = "github:Mic92/sops-nix"; inputs.nixpkgs.follows = "nixpkgs"; };
    disko    = { url = "github:nix-community/disko"; inputs.nixpkgs.follows = "nixpkgs"; };
    # only its home-manager settings module is used; the compositor is pkgs.niri
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Zen Browser: repackaged upstream binaries plus a home-manager module (programs.zen-browser)
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # nvf: Neovim configured through Nix modules; the editor itself lives in
    # modules/neovim/ as den aspects of a `vim` class
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # agent runtimes (claude-code, codex, herdr), refreshed daily by numtide.
    # No follows: their cache only hits with their own pinned nixpkgs, and
    # codex/herdr are large Rust builds.
    llm-agents.url = "github:numtide/llm-agents.nix";
    # Collie: phone UI for herdr's agents; only its release-wrapping package
    # is used, so its nixpkgs pin is followed away
    collie = {
      url = "github:AltanS/collie";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nix-gaming: wine-tkg and friends. No follows: its cache only hits with
    # its own pinned nixpkgs, and Wine is a long build.
    nix-gaming.url = "github:fufexan/nix-gaming";
    # ArtCraft's Crafting Apps (pdfcraft, photocraft...): repackaged upstream
    # release binaries, so following nixpkgs costs no build
    nix-craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # TRCC Linux: driver and app for Thermalright cooler LCDs (hestia's
    # Trofeo Vision); its package and NixOS module, built on our nixpkgs
    trcc-linux = {
      url = "github:Lexonight1/thermalright-trcc-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ (inputs.import-tree ./modules) ];
    };
}
