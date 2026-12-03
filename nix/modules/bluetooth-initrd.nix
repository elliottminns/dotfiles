{
  config,
  lib,
  pkgs,
  meta,
  ...
}: let
  bluez = config.hardware.bluetooth.package;
in {
  # The two Framework Desktops; laptops keep their existing boot configuration.
  config = lib.mkIf (builtins.elem meta.hostname ["studiobox" "zenbox"]) {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    # Ensure the source exists even on an installation with no paired devices yet.
    system.activationScripts.bluetooth-initrd-state = {
      deps = ["specialfs"];
      text = ''
        install -d -m 0700 /var/lib/bluetooth
      '';
    };

    boot.initrd = {
      kernelModules = ["btusb" "hidp" "uhid"];
      # MediaTek firmware names are selected dynamically by the Bluetooth driver.
      extraFirmwarePaths = ["mediatek/*"];

      # Appended locally during bootloader installation, never put in the Nix store.
      # Rebuild after pairing/trusting a keyboard to refresh the initrd's copy.
      secrets."/var/lib/bluetooth" = "/var/lib/bluetooth";

      systemd = {
        enable = true;
        dbus.enable = true;
        contents = {
          "/etc/bluetooth/main.conf".source = config.environment.etc."bluetooth/main.conf".source;
          "/etc/bluetooth/input.conf".source = config.environment.etc."bluetooth/input.conf".source;
          # The stock initrd bus only permits systemd; BlueZ needs its own policy.
          "/etc/dbus-1".source = lib.mkForce (pkgs.makeDBusConf.override {
            dbus = config.services.dbus.dbusPackage;
            apparmor = "disabled";
            suidHelper = "/bin/false";
            serviceDirectories = [
              config.services.dbus.dbusPackage
              config.boot.initrd.systemd.package
              bluez
            ];
          });
        };

        services.bluetooth = {
          description = "Bluetooth keyboard support before disk unlock";
          wantedBy = ["cryptsetup-pre.target"];
          before = ["cryptsetup-pre.target"];
          requires = ["dbus.service" "initrd-nixos-copy-secrets.service"];
          wants = ["systemd-modules-load.service"];
          after = [
            "dbus.service"
            "initrd-nixos-copy-secrets.service"
            "systemd-modules-load.service"
          ];
          unitConfig.DefaultDependencies = false;
          serviceConfig = {
            Type = "dbus";
            BusName = "org.bluez";
            ExecStartPre = "${pkgs.util-linux}/bin/rfkill unblock bluetooth";
            ExecStart = "${bluez}/libexec/bluetooth/bluetoothd --configfile=/etc/bluetooth/main.conf";
            # Failure must leave the wired keyboard unlock path available.
            TimeoutStartSec = 15;
            StateDirectory = "bluetooth";
            StateDirectoryMode = "0700";
          };
        };
      };
    };
  };
}
