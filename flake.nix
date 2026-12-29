# jsonresume-connect on the fleet's shared repo shape (github:ismailkattakath/repo-kit).
#
#   nix develop           → Node.js at .nvmrc's major + git; then npm ci / npm test as in CONTRIBUTING.md
#   nix fmt               → treefmt (nixfmt) over this flake; Prettier still owns the JS/JSON
#   nix flake check       → treefmt + toolchain-complete + the generated-file drift checks
#                           + repo-shape (CLAUDE.md, attribution, shared CI jobs, pins)
#   nix run .#write-files → regenerate LICENSE, .envrc, .editorconfig, .gitignore,
#                           .claude/settings.json, .github/dependabot.yml, devcontainer.json
#
# A lean flake on purpose: its only job is the generated files and the dev shell.
{
  description = "jsonresume-connect — a Google Workspace Studio step that renders a JSON Resume into a Google Doc";

  inputs = {
    repo-kit.url = "github:ismailkattakath/repo-kit";
    nixpkgs.follows = "repo-kit/nixpkgs";
    flake-parts.follows = "repo-kit/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, repo-kit, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ repo-kit.flakeModules.default ];

      repoKit = {
        name = "jsonresume-connect";
        license = {
          spdx = "MIT";
          year = "2026";
          holder = "Ismail Kattakath";
        };
        # Verbatim licence texts (MIT from opensource.org, Apache-2.0 from apache.org):
        # never reformat them, which REUSE compliance depends on.
        editorconfig.settings."{LICENSE,LICENSES/*}" = {
          indent_size = "unset";
          trim_trailing_whitespace = "unset";
        };
        # The fleet baseline (Nix result links, direnv, .envrc.local, .env, .DS_Store) plus
        # this repo's own: npm installs and clasp's two files. .clasprc.json holds a refresh
        # token and .clasp.json your own scriptId (copy .clasp.json.example).
        gitignore = {
          enable = true;
          extra = ''
            node_modules/
            .clasp.json
            .clasprc.json
          '';
        };
        # .claude/settings.json: the kit's attribution block only; this repo adds no keys.
        claude.enable = true;
        # The repo-shape check: CLAUDE.md, the attribution block, LICENSE, the shared CI jobs
        # in .github/workflows, and kattakath/.github pins no more than one release behind.
        shape.enable = true;
        # The hand-written file's two prefixes and its npm entry, now kit options.
        dependabot = {
          githubActions.settings.commit-message.prefix = "ci(deps)";
          updates = [
            {
              package-ecosystem = "npm";
              directory = "/";
              schedule.interval = "weekly";
              commit-message.prefix = "chore(deps)";
              groups.npm.patterns = [ "*" ];
            }
          ];
        };
      };

      perSystem =
        { lib, pkgs, ... }:
        {
          repoKit = {
            devPackages = [
              # .nvmrc is the one source of the Node major (CI's setup-node reads it too).
              pkgs."nodejs_${lib.fileContents ./.nvmrc}"
              pkgs.git
            ];
            requiredBins = [
              "node"
              "npm"
              "git"
            ];
          };
        };
    };
}
