{ config, pkgs, ... }:
let
  herdrConfig = builtins.replaceStrings
    [ ''default_shell = "zsh"'' ]
    [ ''default_shell = "${pkgs.zsh}/bin/zsh"'' ]
    (builtins.readFile ../files/herdr/config.toml);
in {
  home.file.".config/herdr/config.toml".text = herdrConfig;
}
