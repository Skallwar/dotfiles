{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # CLI
    htop killall tree man-pages ncdu tmux ripgrep fd
    bash mosh
    nix-output-monitor
  ];

  programs.nano.enable = false;
  programs.neovim = {
    enable = true;
    vimAlias = true;
    viAlias = true;
    defaultEditor = true;
  };

  environment.shellAliases = {
    vim="nvim";
    svim="sudo -E nvim";
    ls="ls -h --color=auto";
    tree="tree -C";
  };
}
