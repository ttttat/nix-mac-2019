{
  description = "My macOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nix-darwin, nix-homebrew, ... }: {
    darwinConfigurations."mac-2019" = nix-darwin.lib.darwinSystem {
      modules = [
        nix-homebrew.darwinModules.nix-homebrew
        ({pkgs, ... }: {
          nix.enable = false;
          nixpkgs.hostPlatform = "x86_64-darwin";
          nixpkgs.config.allowUnfree = true;
          system.stateVersion = 6;
          environment.systemPackages = [
            pkgs.drawio
            pkgs.uv
            # pkgs.vscode
            pkgs.mas
            pkgs.gh
            (pkgs.python3.withPackages (ps: [ ps.pip ]))
          ];

          system.activationScripts.preActivation.text = ''
            if [ -d /usr/local/bin ]; then
              chown -R tat /usr/local/bin
              chmod u+w /usr/local/bin
            fi
          '';

          nix-homebrew = {
            enable = true;
            user = "tat";
          };

          homebrew = {
            enable = true;
            user = "tat";
            onActivation.cleanup = "none";
            masApps = {
              "LINE" = 539883307;
            };
            casks = [
              "google-chrome"
              "karabiner-elements"
              "chatgpt"
            ];
          };
        })
      ];
    };
  };
}
