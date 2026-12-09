{ config, pkgs, options, lib, ... }:
{

  nix = {
    extraOptions = ''
      experimental-features = nix-command flakes
    '';

    # optimise
    optimise = {
      automatic = true;
      dates = [ "22:30" ];
    };
    settings.auto-optimise-store = true;

    # garbage clean up
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 3d";
    };
  };

  environment = {
    # env vars
    variables = {
      VAR_NAME_1234 = "test";
    };

    # dash
    binsh = "${pkgs.dash}/bin/dash";

    pathsToLink = [
      "/share/"
    ];

    # gtk
    etc = {
      "xdg/gtk-2.0/gtkrc".text = ''
        gtk-theme-name=rose-pine-gtk
      '';

      "xdg/gtk-3.0/settings.ini".text = ''
        [Settings]
        gtk-theme-name=rose-pine-gtk
        gtk-icon-theme-name=rose-pine-moon-icons
        gtk-font-name=JetBrainsMono Nerd Font 16
        gtk-cursor-theme-name=BreezeX-RosePine-Linux
        gtk-cursor-theme-size=18
        gtk-toolbar-style=GTK_TOOLBAR_ICONS
        gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
        gtk-button-images=0
        gtk-menu-images=0
        gtk-enable-event-sounds=1
        gtk-enable-input-feedback-sounds=0
        gtk-xft-antialias=1
        gtk-xft-hinting=1
        gtk-xft-hintstyle=hintmedium
        gtk-xft-rgba=rgb
        gtk-application-prefer-dark-theme=true
      '';
    };

  };

  security.rtkit.enable = true; # Realtimekit service (pipewire priority)

  boot = {
    extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];
    kernelModules = [ "v4l2loopback" ];
    extraModprobeConfig = "options v4l2loopback exclusive_caps=1 video_nr=9 card_label=\"obs\"";
  };

  # qt
  qt = {
    enable = true;
    platformTheme = "qt5ct";
    style = "adwaita-dark";
  };

  services = {
    ## thumbnails
    tumbler.enable = true;

    # usb
    gvfs.enable = true; # auto mount usb
    udisks2.enable = true;
    devmon.enable = true;
    udisks2.mountOnMedia = true; # mount device to /media/

    # dbus
    dbus.enable = true;

    # flatpak
    flatpak.enable = true;

    # cronjob
    cron.enable = true;

    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      wireplumber.enable = true;
      # introduces impurities
      # jack.enable = true; 
      socketActivation = true;
    };


    dictd = {
      enable = true;

      DBs = with pkgs.dictdDBs; [
        wordnet
        wiktionary
        jpn2eng
        eng2jpn
      ];
    };

    # text expander (no worky)
    # espanso = {
    #   enable = true;
    #   package = pkgs.unstable.espanso-wayland;
    # };

  };

  # printer
  # https://wiki.nixos.org/wiki/Printing
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };

  users = {
    # zsh
    defaultUserShell = pkgs.zsh;

    # users
    users.nizusan = {
      shell = pkgs.zsh;


      packages = with pkgs; [
        # QT
        libsForQt5.qt5ct
        kdePackages.qt6ct

        # printer
        system-config-printer

        # sounds - freedesktop
        sound-theme-freedesktop
        unstable.lxqt.pavucontrol-qt
        unstable.easyeffects
        unstable.kooha
        unstable.ocenaudio
        unstable.tenacity

        # dprint
        unstable.dprint
        # unstable.dprint-plugins.g-plane-malva # CSS
        # dprint-plugins.dprint-plugin-biome # TS/JS

        # html
        html-tidy # formatter
        emmet-ls

        # xml
        xq-xml # formatter

        # sh
        unstable.dot-language-server
        shfmt
        unstable.bash-language-server
        unstable.ansible
        unstable.ansible-lint
        unstable.ansible-language-server
        ## Removed from unstable - ansible-language-server (https://github.com/ansible/ansible-language-server?tab=readme-ov-file)repo moved to https://github.com/ansible/vscode-ansible 

        # md
        unstable.marksman
        # unstable.ltex-ls ARCHIVED
        unstable.ltex-ls-plus

        # lua
        unstable.lua-language-server

        # sql
        sqls
        python313Packages.sqlparse

        # yaml
        unstable.yaml-language-server

        # toml
        unstable.taplo

        # snippet lsp
        simple-completion-language-server

        ## browsers
        unstable.ungoogled-chromium

        unstable.brave-origin

        unstable.ladybird

        ## rust
        # unstable.rustup

        ## data sync
        unstable.syncthing
        localsend

        ## markdown
        mermaid-cli

        ### notes
        unstable.obsidian

        # graphs
        gnome-graphs

        # email
        unstable.protonmail-desktop

        # sounds
        sound-theme-freedesktop

        # comms
        unstable.signal-desktop

        # API Testing
        # unstable.bruno

        # epub
        foliate

        # typst
        tinymist
        typstyle # 25.11 typstfmt remove 

        # ascii
        unstable.ascii-draw

        ## pdf
        unstable.evince

        #svg
        inkscape-with-extensions

        # 3D
        unstable.blender

        ## voxel
        goxel

        # games
        unstable.tic-80

        # rss
        gnome-feeds

        ## music player
        musicpod

        ## to do
        taskwarrior3
        taskchampion-sync-server

        ## thumbnails
        ffmpegthumbnailer # Video files
        webp-pixbuf-loader # .webp images
        poppler_gi # poppler-glib - Adobe .pdf files
        haskellPackages.freetype2 # freetype2 - Font files
        libgsf # .odf files
        evince # .pdf files
        gnome-epub-thumbnailer # .epub and .mobi ebook files
        mcomix # .cbr comicbook archives
        f3d # 3D files, including glTF, stl, step, ply, obj, fbx.
      ];
    };
  };

  programs = {
    ## nix-direnv
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    ## xfce thunar
    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
        thunar-media-tags-plugin
        thunar-dropbox-plugin
      ];
    };

    # zsh
    zsh = {
      enable = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      enableCompletion = true;
      ohMyZsh = {
        enable = true;
        plugins = [
          "git"
          "sudo"
          "vi-mode"
          "direnv"
        ];
        custom = "$USER/oh-my-zsh";
      };
    };

    # nvim
    # neovim = {
    #   enable = true;
    #   withNodeJs = true;
    # };

    # firefox
    firefox = {
      enable = true;

      languagePacks = [ "en-US" ];

      policies = {
        # Updates & Background Services
        AppAutoUpdate = false;
        BackgroundAppUpdate = false;

        # Feature Disabling
        # DisableBuiltinPDFViewer = true;
        DisableFirefoxStudies = true;
        # DisableFirefoxAccounts = true;
        # DisableFirefoxScreenshots = true;
        DisableForgetButton = true;
        DisableMasterPasswordCreation = true;
        # DisableProfileImport = true;
        # DisableProfileRefresh = true;
        DisableSetDesktopBackground = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DisableFormHistory = true;
        DisablePasswordReveal = true;

        # Access Restrictions
        BlockAboutConfig = false;
        # BlockAboutProfiles = true;
        # BlockAboutSupport = true;

        # UI and Behavior
        DisplayMenuBar = "never";
        DontCheckDefaultBrowser = true;
        HardwareAcceleration = false;
        OfferToSaveLogins = false;
        # DefaultDownloadDirectory = "${home}/Downloads";

        # Extensions
        ExtensionSettings =
          let
            moz = short: "https://addons.mozilla.org/firefox/downloads/latest/${short}/latest.xpi";
          in
          {
            "*".installation_mode = "blocked";

            "uBlock0@raymondhill.net" = {
              install_url = moz "ublock-origin";
              installation_mode = "force_installed";
              updates_disabled = true;
            };

            "{73a6fe31-595d-460b-a920-fcc0f8843232}" = {
              install_url = moz "noscript";
              installation_mode = "force_installed";
              updates_disabled = true;
            };

            "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
              install_url = moz "vimium-ff";
              installation_mode = "force_installed";
              updates_disabled = true;
            };

            "keepassxc-browser@keepassxc.org" = {
              install_url = moz "keepassxc-browser";
              installation_mode = "force_installed";
              updates_disabled = true;
            };
          };

        # Extension configuration 
        "3rdparty".Extensions = {
          "uBlock0@raymondhill.net".adminSettings = {
            userSettings = rec {
              uiTheme = "dark";
              uiAccentCustom = true;
              uiAccentCustom0 = "#8300ff";
              cloudStorageEnabled = lib.mkForce false;

              importedLists = [
                "https:#filters.adtidy.org/extension/ublock/filters/3.txt"
                "https:#github.com/DandelionSprout/adfilt/raw/master/LegitimateURLShortener.txt"
              ];

              externalLists = lib.concatStringsSep "\n" importedLists;
            };

            selectedFilterLists = [
              "CZE-0"
              "adguard-generic"
              "adguard-annoyance"
              "adguard-social"
              "adguard-spyware-url"
              "easylist"
              "easyprivacy"
              "https:#github.com/DandelionSprout/adfilt/raw/master/LegitimateURLShortener.txt"
              "plowe-0"
              "ublock-abuse"
              "ublock-badware"
              "ublock-filters"
              "ublock-privacy"
              "ublock-quick-fixes"
              "ublock-unbreak"
              "urlhaus-1"
            ];
          };
        };
      };

    };

    # chromium policies
    chromium = {
      enable = true;
    };

    brave = {
      enable = true;
      policies = {
        BraveRewardsDisabled = true;
        MetricsReportingEnabled = false;
        SyncDisabled = true;
      };
    };

    vlc = {
      enable = true;
    };

    # partition-manager.enable = true; # missing privileges
    gnome-disks.enable = true;
  };

  # run a non-nixos executable on NixOs
  # https://unix.stackexchange.com/questions/522822/different-methods-to-run-a-non-nixos-executable-on-nixos

  programs.nix-ld = {
    enable = true;
    libraries = options.programs.nix-ld.libraries.default ++ (with pkgs; [
      stdenv.cc.cc
      libGL
      libelf
      libva
      openssl
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxtst
      libxxf86vm
      libxcb
      libxshmfence

      # Required
      glib
      # gtk2
      bzip2

      # Without these it silently fails
      unstable.SDL2
      unstable.SDL2.dev
      alsa-lib
      cups
      dbus-glib
      # gnome2.GConf
      # suggestion along with dconf
      gsettings-desktop-schemas
      libcap
      libusb1
      nspr
      nss
      udev
      libice
      libsm
      libx11
      libxscrnsaver
      libXau
      libxcursor
      libxdmcp
      libxext
      libxfixes
      libxi
      libxinerama
      libxrandr
      libxrender
      libxxf86vm
      libxcb

      # Only libraries are needed from those two
      libudev0-shim

      # Verified games requirements
      unstable.SDL
      unstable.SDL2_image
      glew_1_10
      # glew
      libidn
      libogg
      libvorbis
      tbb
      libxmu
      libxt

      # Other things from runtime
      unstable.SDL2_mixer
      unstable.SDL2_ttf
      unstable.SDL_image
      unstable.SDL_mixer
      unstable.SDL_ttf
      unstable.sdl3
      unstable.sdl3-ttf
      unstable.sdl3-image
      alsa-lib # renamed
      atk
      cairo
      dbus
      expat
      flac
      fontconfig
      freeglut
      freetype
      gdk-pixbuf
      # libappindicator-gtk2
      libcaca
      libcanberra
      # libdbusmenu-gtk2
      libgcrypt
      # libindicator-gtk2
      libjpeg
      libmikmod
      libpng
      # removed
      # libpng12 
      librsvg
      libsamplerate
      libtheora
      libtiff
      libvdpau
      libvpx
      pango
      pixman
      speex
      libxft

      # Needed for electron
      libdrm
      libxkbcommon
      mesa

      wayland
      xwayland

      unstable.raylib
      unstable.sdl3
      unstable.glfw
    ]);
  };


  # pkgs
  environment.systemPackages = with pkgs; [

    # nixos
    # nix-du

    # gpg
    unstable.keepassxc

    # editors
    unstable.helix

    # nix lsp & formatter
    nixpkgs-fmt
    nil

    ## version control
    unstable.lazygit # tui
    unstable.diff-so-fancy
    unstable.difftastic
    unstable.jujutsu
    unstable.jjui

    # programs
    file # MIME
    unstable.starship
    zsh
    oh-my-zsh
    eza
    dunst
    zip
    unzip
    killall
    htop
    bottom # htop
    zoxide # jump
    sd # sed
    tealdeer # tldr
    ripgrep
    fd
    libnotify
    unstable.macchina # neofetch
    bat # cat
    bat-extras.prettybat
    bat-extras.batwatch
    bat-extras.batman
    bat-extras.batpipe
    # clipboard-jh # copy pasta # https://github.com/Slackadays/Clipboard/issues/171
    unstable.glow
    unstable.atuin # shell history

    # multiplexer
    unstable.zellij

    # data
    unstable.dasel

    # csv
    unstable.csvkit
    unstable.csvq
    unstable.csvlens
    unstable.sc-im

    # JSON
    jq
    jql
    jqp

    # YAML
    unstable.yq-go

    # words
    unstable.dict

    # pinentry
    pinentry-qt

    # ascii
    figlet
    lolcat
    fortune-kind
    unstable.chafa

    # unicode
    uni

    # fonts
    font-manager

    # files and drives
    udisks
    udisks2
    udiskie
    ntfs3g
    exfat
    yazi

    # gtk
    # gtk2
    gtk3
    gtk4
    gnome-themes-extra # renamed
    adwaita-icon-theme
    dconf
    unstable.nwg-look
    glib

    # network
    networkmanager
    networkmanagerapplet

    # media
    playerctl

    # sound
    alsa-utils
    pamixer
    sox
    # beep # couldn't find audio device

    # music 
    upiano

    # video
    yt-dlp

    # backlight
    brightnessctl

    # calculator
    bc

    # images
    imagemagick
    exiftool
    jp2a # ASCII
    ascii-image-converter
    imv # image viewer
    # loupe
    eog # eye of gnome

    # ffmpeg
    # yanked from https://github.com/hnjae/nix-config/blob/7a3cbbd6a62c3091a78694efb5000ed0c0fcb830/modules/home-manager/generic-home/programs/80-multimedia/ffmpeg/package.nix#L4

    # (pkgs.ffmpeg-full.override {
    #   withHeadlessDeps = true;
    #   withSmallDeps = true;
    #   withUnfree = pkgs.config.allowUnfree;

    #   withCuda = false;
    #   withCudaLLVM = false;
    #   withNvdec = false;
    #   withNvenc = false;
    #   withVdpau = false;

    #   withAlsa = false;
    #   withPulse = false;
    #   withSdl2 = false;

    #   withFontconfig = false;
    #   withFreetype = false;
    #   withSsh = false;

    #   withOpencl = true;

    #   withAom = true;
    #   withRav1e = true;
    #   withSvtav1 = !pkgs.stdenv.isAarch64;
    #   withTheora = false;
    #   withXvid = false;

    #   withVoAmrwbenc = true;
    #   withOpencoreAmrnb = true;
    #   withGsm = true;
    #   withGme = true;
    #   withFdkAac = true;

    #   withWebp = true;
    #   withSvg = true;
    #   withOpenjpeg = true; # jpeg2000 de/encoder

    #   withXml2 = true;
    #   withBluray = true;

    #   withVmaf = !pkgs.stdenv.isAarch64;

    #   # filter
    #   withVidStab = true;
    #   withGrayscale = true;
    #   withLadspa = true;
    # })
    wireplumber
    clapper
    mpv
    (pkgs.wrapOBS {
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-vaapi
      ];
    })

    # letsencrypt
    certbot

    openssl

    # markup
    pandoc
    # weasyprint
    python313Packages.weasyprint

    texliveSmall # pdflatex
    # asciidoctor # convert adoc files
    # asciidoctor-with-extensions

    # epub
    bk

    # browser
    w3m-nox
    unstable.chawan

    # odin
    unstable.odin
    ols

    # sdl
    unstable.SDL2
    unstable.sdl3
    unstable.sdl3-ttf
    unstable.sdl3-image

    # raylib
    unstable.raylib

    # opengl
    unstable.glfw

    # android
    android-tools

    # rss tui
    unstable.newsboat

    # DNS
    dig

    # boot
    # unetbootin
  ];


  # font
  fonts = {
    fontDir.enable = true;

    packages = with pkgs; [
      noto-fonts
      noto-fonts-color-emoji
      noto-fonts-cjk-sans
      nerd-fonts.jetbrains-mono
      atkinson-hyperlegible
      jetbrains-mono
    ];
  };
}

