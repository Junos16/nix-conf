# Portable home: works on any NixOS host, a server, or nix-darwin.
# Nothing in here may assume Linux or a graphical session.
{ inputs, lib, pkgs, user, ... }:

let
  aiPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [
    ./git.nix
    ./theme.nix
    ./tmux.nix
    ./nvim.nix
    ./shell.nix
  ];

  home.username = user.name;
  home.homeDirectory = lib.mkDefault (
    if pkgs.stdenv.isDarwin then "/Users/${user.name}" else "/home/${user.name}"
  );

  home.packages =
    (with pkgs; [
      fastfetch
      fzf
      ripgrep
      jq
      yazi
      btop
    ])
    ++ (with aiPkgs; [
      codex
      claude-code
      antigravity-cli
    ]);
}
