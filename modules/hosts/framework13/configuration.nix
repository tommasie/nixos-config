{ self, ... }:
{
  flake.modules.nixos.fw13Configuration =
    {
      pkgs,
      ...
    }:

    {
      imports = [
        self.modules.nixos.fw13Hardware
      ];

      # Use the systemd-boot EFI boot loader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Use latest kernel.
      boot.kernelPackages = pkgs.linuxPackages_latest;

      # NPU configuration (configuration from github.com/noamsto/nix-amd-ai)
      hardware.amd-npu = {
        enable = true;
        enableNPU = true;
        enableFastFlowLM = true;
        enableLemonade = true;
        enableROCm = false;
        # Radeon 840M (gfx1150): llama.cpp on Vulkan is the iGPU path for Lemonade.
        enableVulkan = true;
        enableImageGen = true;

        lemonade.user = "thomas";
      };

      networking.hostName = "fw13";
      networking.networkmanager.enable = true;

      # Set your time zone.
      time.timeZone = "Europe/Paris";

      # Select internationalisation properties.
      i18n.defaultLocale = "en_US.UTF-8";
      console = {
        font = "${pkgs.terminus_font}/share/consolefonts/ter-132n.psf.gz";
        packages = with pkgs; [ terminus_font ];
        useXkbConfig = true; # use xkb.options in tty.
      };

      # Enable the X11 windowing system.
      services.xserver.enable = false;

      users.groups = {
        media = { };
      };

      users.users.thomas = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "networkmanager"
          "video"
          "render"
          "media"
        ];
        shell = pkgs.fish;
        home = "/home/thomas";
      };

      # Configure keymap in X11
      services.xserver.xkb.layout = "us";
      services.xserver.xkb.variant = "intl";

      # Enable CUPS to print documents.
      services.printing.enable = false;

      # Enable sound.
      # services.pulseaudio.enable = true;
      # OR
      services.pipewire = {
        enable = true;
        pulse.enable = true;
      };

      # Enable touchpad support (enabled default in most desktopManager).
      # services.libinput.enable = true;
      # programs.light removed, use `brightnessctl` or `hardware.acpilight`
      # programs.light = {
      #   enable = false;
      #   brightnessKeys = {
      #     enable = true;
      #     step = 10;
      #   };
      # };

      programs.fish.enable = true;

      # List packages installed in system profile.
      # You can use https://search.nixos.org/ to find more packages (and options).
      environment.systemPackages = with pkgs; [
        vim
        wget
        curl
        sudo
        unzip
        unrar
        p7zip
        htop
        git
        vscode
        nixfmt
        proton-vpn
        proton-pass
        nix-prefetch
        calibre
        obsidian
        wineWow64Packages.stable
        retroarch
        containerd
        nerdctl
        podman
        podman-compose
        age
        sops
        ollama-vulkan
        vlc
        peazip
        file-roller
        opencode
        pavucontrol

        # Python
        python3
        uv

        claude-code
        rtk
      ];

      nixpkgs.config.allowUnfree = true;

      programs.hyprland = {
        enable = false;
      };

      # Gnome
      services.displayManager.gdm.enable = true;
      services.desktopManager.gnome.enable = true;
      services.gnome.gnome-keyring.enable = true;
      security.pam.services.login.enableGnomeKeyring = true;

      # Steam
      programs.steam = {
        enable = true;
        extraPackages = with pkgs; [
          nspr
          nss
          atk
          libxcomposite
          libxscrnsaver
          gtk3
        ];
      };

      nix = {
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          # Prebuilt nix-amd-ai packages (FastFlowLM, Lemonade etc)
          substituters = [ "https://nix-amd-ai.cachix.org" ];
          trusted-public-keys = [ "nix-amd-ai.cachix.org-1:F4OU4vw/lV2oiG6SBHZ+nqjl4EFJuqI4X9A7pvaBmhQ=" ];
        };
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 1w";
        };
      };

      # Ollama server on the Radeon 840M via Vulkan. OLLAMA_IGPU_ENABLE is needed
      # because ollama drops integrated GPUs unless it is set.
      services.ollama = {
        enable = true;
        package = pkgs.ollama-vulkan;
        environmentVariables.OLLAMA_IGPU_ENABLE = "1";
      };

      ### Containers config
      virtualisation = {
        containers.enable = true;
        podman = {
          enable = true;

          # Created a 'docker' alias for podman, to use as a drop-in replacement
          dockerCompat = true;

          # Required for containers under podman-compose to be able to talk to each other
          defaultNetwork.settings.dns_enabled = true;
        };

      };

      # Create new directories in / and set permissions
      systemd.tmpfiles.rules = [
        "d /media 0775 thomas media - -"
      ];

      # Some programs need SUID wrappers, can be configured further or are
      # started in user sessions.
      # programs.mtr.enable = true;
      # programs.gnupg.agent = {
      #   enable = true;
      #   enableSSHSupport = true;
      # };

      # List services that you want to enable:

      # Enable the OpenSSH daemon.
      # services.openssh.enable = true;

      # Open ports in the firewall.
      # networking.firewall.allowedTCPPorts = [ ... ];
      # networking.firewall.allowedUDPPorts = [ ... ];
      # Or disable the firewall altogether.
      # networking.firewall.enable = false;

      # Copy the NixOS configuration file and link it from the resulting system
      # (/run/current-system/configuration.nix). This is useful in case you
      # accidentally delete configuration.nix.
      # system.copySystemConfiguration = true;

      # This option defines the first version of NixOS you have installed on this particular machine,
      # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
      #
      # Most users should NEVER change this value after the initial install, for any reason,
      # even if you've upgraded your system to a new NixOS release.
      #
      # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
      # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
      # to actually do that.
      #
      # This value being lower than the current NixOS release does NOT mean your system is
      # out of date, out of support, or vulnerable.
      #
      # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
      # and migrated your data accordingly.
      #
      # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
      system.stateVersion = "25.05"; # Did you read the comment?
    };
}
