{ config, lib, pkgs, ... }:

let
  cfg = config.swad.timetagger;
in
{
  options.swad.timetagger = {
    server.enable = lib.mkEnableOption "the TimeTagger server on this host";

    host = lib.mkOption {
      type = lib.types.str;
      default = "swad-lab-pc";
      description = "Tailscale (MagicDNS) name of the machine running the server.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8082;
    };
  };

  config.systemd.services.timetagger = lib.mkIf cfg.server.enable {
    description = "TimeTagger time tracker";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];

    environment = {
      # Every interface with the port left closed in the firewall, as in
      # modules/paseo.nix: loopback and tailscale0 only, not the LAN.
      TIMETAGGER_BIND = "0.0.0.0:${toString cfg.port}";
      TIMETAGGER_DATADIR = "/var/lib/timetagger";
      TIMETAGGER_APP_REDIRECT = "true";
    };

    serviceConfig = {
      # Not pkgs.timetagger: its wrapper hardcodes TIMETAGGER_BIND, which
      # outranks the environment above.
      ExecStart = "${pkgs.python3.withPackages (p: [ p.timetagger ])}/bin/python -m timetagger";
      DynamicUser = true;
      StateDirectory = "timetagger";
      Restart = "on-failure";
      # TIMETAGGER_CREDENTIALS='swad:<bcrypt hash>', untracked and 0600.
      EnvironmentFile = "/home/swad/.config/timetagger/secrets.env";
    };
  };
}
