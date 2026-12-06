# graphify: turns a folder (code, docs, PDFs) into a knowledge graph that
# Claude Code and OmO query through the /graphify skill. The skill files are
# what `graphify install` writes for the `claude` and `agents` platforms
# (~/.agents/skills, read by OmO), generated at build time in a scratch HOME
# so they always match the packaged version; the global CLAUDE.md gets the
# same pointer the installer appends.
{ ... }:
{
  den.aspects.home-graphify.provides.to-users.homeManager =
    { pkgs, ... }:
    let
      skills = pkgs.runCommand "graphify-skills" { nativeBuildInputs = [ pkgs.graphify ]; } ''
        export HOME=$TMPDIR
        mkdir $out
        for platform in claude agents; do
          graphify install --platform $platform
          cp -r $HOME/.$platform/skills/graphify $out/$platform
        done
      '';
    in
    {
      home.packages = [ pkgs.graphify ];

      home.file.".claude/skills/graphify".source = "${skills}/claude";
      home.file.".agents/skills/graphify".source = "${skills}/agents";
      home.file.".claude/CLAUDE.md".text = ''
        # graphify
        - **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
        When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
      '';
    };
}
