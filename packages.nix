{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;
  # sublime4 declares two meta.problems and each needs its own handler:
  #   broken  - plugin host needs insecure OpenSSL (only for versions < 4205)
  #   removal - Python 3.3 plugin support dropped ahead of upstream
  # Neither affects normal editing, so silence both.
  nixpkgs.config.problems.handlers.sublimetext4 = {
    broken = "ignore";
    removal = "ignore";
  };
  nixpkgs.config.permittedInsecurePackages = [
    "openssl-1.1.1w"
    "electron-39.8.10"
    "librewolf-151.0.2-1"
    "librewolf-unwrapped-151.0.2-1"
  ];

  environment.systemPackages = with pkgs; [
    # CLI
    alacritty
    btop
    fastfetch
    fish
    git
    glances
    htop
    onefetch
    powertop
    vim
    xclip

    # Audio: run JACK apps via `pw-jack <app>` (replaces deprecated
    # services.pipewire.jack.enable, which set LD_LIBRARY_PATH globally).
    pipewire.jack

    # Development
    claude-code
    claude-monitor
    # TEMP (2026-11-10): nixpkgs f4a03c0 sets RUSTONIG_SYSTEM_LIBONIG but omits
    # oniguruma from buildInputs, so onig_sys fails. Drop once fixed upstream.
    (code.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ oniguruma ];
    }))
    docker
    gcc
    gnumake
    jetbrains.idea
    jetbrains.pycharm
    nodejs
    python3
    zed-editor
    sublime-merge
    sublime4

    # Networking
    # NOTE: tailscale (the daemon + `tailscale` CLI) is installed by
    # `services.tailscale.enable` in configuration.nix. Do NOT add `tailscale`
    # here - the module-provided one is what tailscaled actually runs against.
    curl
    macchanger
    nmap
    proton-vpn
    qbittorrent
    rsync
    tail-tray
    tailscale-systray
    tor
    traceroute
    wget

    # Browsers & Internet
    discord
    firefox
    librewolf
    protonmail-desktop
    thunderbird
    tor-browser

    # Media & Graphics
    blender
    darktable
    ffmpeg-full
    gimp
    prusa-slicer
    spotify
    video-trimmer
    vlc

    # Office & Productivity
    libreoffice
    onlyoffice-desktopeditors
    # Electron 45.4.1 can pass `frame = null` to webRequest handlers; Obsidian
    # 1.15.1's app:// origin check reads `frame.origin` and crashes the main
    # process. Treat a missing frame as "not our origin" (request denied).
    # --replace-quiet: becomes a no-op once Obsidian changes this code.
    ((obsidian.override { commandLineArgs = "--no-sandbox --disable-gpu"; }).overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        asar extract $out/share/obsidian/obsidian.asar obsidian-src
        substituteInPlace obsidian-src/main.js --replace-quiet 'C=d.origin,' 'C=d?.origin,'
        chmod u+w $out/share/obsidian/obsidian.asar
        asar pack obsidian-src $out/share/obsidian/obsidian.asar
        chmod 444 $out/share/obsidian/obsidian.asar
      '';
    }))

    # System Utilities
    # NOTE: fwupd (the `fwupdmgr` CLI) is installed by `services.fwupd.enable`
    # in configuration.nix. Do NOT add `fwupd` here.
    bitwarden-desktop
    gnome-disk-utility
    gparted
    kdePackages.filelight
    pdftricks
    rofi
    rpi-imager
    unzip
    xarchiver

    # Games
    bastet
    steam

    # Virtualization
    # NOTE: VirtualBox (GUI + CLI + kernel modules + extension pack) is installed
    # by `virtualisation.virtualbox.host.enable` in configuration.nix. Do NOT add
    # `virtualbox` here - it would collide with the module-provided package.

  ];
}
