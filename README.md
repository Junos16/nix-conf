# nix-conf

NixOS + home-manager configuration, written so a new machine only needs a
host folder and one line in `flake.nix`.

## Layout

```
flake.nix              inputs, and one mkNixos call per host
lib/                   mkNixos: wires a host + home-manager together
users/hriddhit.nix     name, git identity (shared by all hosts)
hosts/<name>/
  default.nix          system: imports modules, boot, keyboard, host quirks
  home.nix             home-manager: imports home modules, host-only services
  hardware-configuration.nix
modules/
  nixos/default.nix    base system for every NixOS host
  nixos/desktop.nix    niri, tuigreet login, audio
  home/default.nix     portable home (servers, macOS): CLI, git, tmux
  home/tmux.nix        tmux; my.tmux.server = true adds a systemd tmux server
  home/nvim.nix        Neovim via nixvim (config lives in modules/nixvim)
  home/shell.nix       zsh (stock oh-my-zsh + vi-mode), fzf, direnv
  nixvim/              the Neovim config; also built as packages.<system>.nvim
  home/theme.nix       fallback palette + fonts (my.theme)
  home/ghostty.nix     terminal (Linux desktop now, macOS later)
  home/desktop/        Linux graphical session: niri, waybar, fuzzel, mako,
                       swaylock/swayidle, wallpaper + matugen theming, apps
```

`modules/home/default.nix` must stay portable: nothing Linux- or
GUI-specific goes there, so it can be reused on a server or under nix-darwin.

## Adding a host

1. `mkdir hosts/<name>` and copy in `nixos-generate-config`'s
   `hardware-configuration.nix`.
2. Write `hosts/<name>/default.nix` and `home.nix`, importing whichever
   modules the machine needs (see `hosts/iitk-lab/`).
3. Add `<name> = mylib.mkNixos { hostname = "<name>"; };` to `flake.nix`.
4. `sudo nixos-rebuild switch --flake .#<name>`

## Everyday use

```
sudo nixos-rebuild switch --flake .#iitk-lab
nix flake update            # bump inputs
nix run .#nvim              # my Neovim, on any machine with Nix
nix develop                 # nixd + nixfmt for editing this repo
```

## Language tooling

Language servers, formatters and toolchains are not installed globally.
Each project brings its own through a dev shell (`nix develop`, or direnv),
and Neovim starts whichever known language servers it finds on `PATH`.


## Wallpaper and colours

Set the wallpaper per host, e.g. in `hosts/iitk-lab/home.nix`:

```nix
my.wallpaper = "${config.home.homeDirectory}/Pictures/Wallpapers/mima2.jpg";
my.theme.mode = "dark";   # or "light"
```

On every rebuild (and boot) matugen generates colours from it and renders the
templates in `my.matugen.templates`; each themed program (niri, GTK, Ghostty,
tmux, Neovim, ...) registers its own template next to its config. Wallpapers
stay outside this repo.
