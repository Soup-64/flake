{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ../core.nix
    ./hardware-configuration.nix
    inputs.lanzaboote-stable.nixosModules.lanzaboote
  ];

  # NIX SETTINGS

  networking.hostName = "Amaranth";
  system.stateVersion = "26.11";

  # SYSTEM SETTINGS

  # Potential funnies with RT card
  hardware.enableAllFirmware = true;

  fileSystems."/" = {
    options = [ "noatime" ];
  };

  # Server auto stop start jobs
  services.cron = {
    enable = true;
    systemCronJobs = [
#      "0 19 * * *      soup    cd /home/soup/Desktop/mc/slopSMP; docker compose start >> /tmp/start.log"
#      "0 1 * * *      soup    cd /home/soup/Desktop/mc/slopSMP; docker compose stop >> /tmp/stop.log"
    ];
  };

   networking.networkmanager.settings = {
    #connection = {
    #  "ipv4.dhcp-client-id" = "mac";
    #  "ipv4.dhcp-vendor-class-identifier" = "MSFT 5.0";
    #};
    connectivity = {
      uri = "http://nmcheck.gnome.org/check_network_status.txt";
      response = "NetworkManager is online";
      interval = 300;
    };
  };

  boot.kernelParams = [
    #"video=HDMI-A-1:2560x1440@60"
    "pcie_aspm=off" # more attempts at stabilizing network
    "pcie_port_pm=off" # hotswap incompat
  ];

  # SERVICES

  services.smartd = {
    autodetect = true;
  };

  services.samba.nsswins = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver # For Broadwell (2014) or newer processors. LIBVA_DRIVER_NAME=iHD
    ];
  };
  
  services.xserver = {
    enable = true;
    desktopManager = {
      xterm.enable = false;
      xfce.enable = true;
    };
  };
  #services.displayManager.enable = false;
  services.displayManager.ly.enable = true;
  services.displayManager.defaultSession = "xfce";

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  services.xrdp.enable = true;
  #services.xrdp.openFirewall = true; #3389
  services.xrdp.defaultWindowManager = "xfce4-session";

  networking.firewall.allowPing = true;

  services.firewalld = {
    zones = {
      techlist = {
        services = [
          "ssh"
          "rdp"
        ];
        ports = [
          {
            port = 3389;
            protocol = "tcp";
          } # rdp
        ];
      };
      public = {
        forward = true;
        services = [
          #"ssh"
        ];
        ports = [
        ];
      };
    };
  };

  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      #features.cdi = true;
      #firewall-backend = "iptables";
      iptables = false;
      ip6tables = false;
    };
  };

}
