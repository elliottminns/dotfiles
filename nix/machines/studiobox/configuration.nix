{pkgs, ...}: {
  imports = [../../configuration.nix ./secrets.nix ./rgb.nix];

  services.fwupd.enable = true;
  security.rtkit.enable = true;

  # Enforce the configured credentials on activation, including account unlock.
  users.mutableUsers = false;
  users.users.elliott.extraGroups = ["networkmanager"];
  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-gnome3;
  environment.systemPackages = [pkgs.usbutils];

  home-manager.users.elliott.home.stateVersion = "26.05";
  system.stateVersion = "26.05";
}
