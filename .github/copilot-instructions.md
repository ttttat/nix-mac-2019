# Copilot instructions

## Repository

- This repository manages one Intel Mac with nix-darwin.
- The flake configuration is `darwinConfigurations.mac-2019` and targets `x86_64-darwin`.
- Nix inputs are pinned in `flake.lock`; release branches are declared in `flake.nix`.

## Updating Nix inputs

When asked to update Nix or its packages:

1. Inspect `git status` and preserve all existing user changes. Do not reset, discard, or overwrite unrelated work.
2. Update the flake inputs with `nix flake update` from the repository root, as the normal user (not with `sudo`).
3. Review the `flake.lock` diff and confirm the locked inputs remain on the release branches declared in `flake.nix`. Do not change release branches or `system.stateVersion` unless explicitly requested.
4. Evaluate the Darwin configuration with:

   ```sh
   nix eval .#darwinConfigurations.mac-2019.system.drvPath
   ```

   If the current host can build the target, also run:

   ```sh
   nix build .#darwinConfigurations.mac-2019.system --no-link
   ```

5. Before applying the system configuration, show the user a concise update report containing:
   - Each changed flake input and its old and new revision (and dates when available).
   - Configured package version changes when they can be determined reliably; otherwise state that package-level changes were not verified.
   - Evaluation/build results and any warnings, including compatibility concerns.
6. After showing the report, ask the user for an explicit Yes/No confirmation to apply the update. Use a structured confirmation when available. Do not run the activation command before the user answers Yes.
7. If the user answers No, do not activate the configuration and do not revert the updated lock file automatically; report that the update remains as an unactivated working-tree change.
8. If the user answers Yes, run:

   ```sh
   sudo darwin-rebuild switch --flake "$HOME/.config/nix-darwin#mac-2019"
   ```

   Report whether activation succeeded. Do not commit or push unless separately requested.

If `flake.lock` is not writable by the current user, stop and explain the ownership issue. Do not change file ownership or use elevated privileges without the user's approval.

Nixpkgs 26.05 is the final release supporting `x86_64-darwin`. Do not move this Intel configuration to a later Nixpkgs release without explicit user approval and a compatibility review.

`nix flake update` only updates flake inputs. It does not update Mac App Store apps, VS Code extensions, project virtual environments, or Homebrew packages independently of the configured flake inputs.
