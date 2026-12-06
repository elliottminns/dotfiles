{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../../configuration.nix
    ./k3s.nix
  ];

  # Keep the existing kernel and login manager for the recording setup.
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
  services.displayManager.gdm.enable = lib.mkForce true;
  services.displayManager.cosmic-greeter.enable = lib.mkForce false;
  security.rtkit.enable = true;

  # The shared profile's ROCm models and laptop keyboard mapping are host-specific.
  services.ollama.enable = lib.mkForce false;
  services.kanata.enable = lib.mkForce false;
  networking.firewall.enable = lib.mkForce true;

  users.mutableUsers = false;
  users.users.elliott.openssh.authorizedKeys.keys = [
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDNFZUZg93LySz/1Qdg7WBEBdpnSMjJyJmFwnPikmTHJ/MQWC0Bf5kVyfkLxaU3paeRQnoI4RcG9k8DJGy8hnUdxe2Eg5fWtW0+cJ0zm791WisCTb8bCmTBO9053U59qOA7WTrJAVcTylBsBa7R3CGs6FYlMsu8CXvUWrp4XQ2k83DQlzpgr5r9BNIsfbfswXMSm91i/bRSuxSXu2QpV/9C4wHBUYAGz+hTFw8LJgt/lH6ute2w1ed93/vG4CNI9gv1obecc8rrVGvjZk1Q6sPr8PamBxc7Y4HEYWKPtJPq54UK+b2duUuL2tDYVQmJIvto6how+EZ/oAPxMRK5qHJOn2AJ/z0rcPO6FqyggtKeZATOgFCYSNLLrEwiYvppVNiM/hjFRqpk+BZ+gWE1X+D3xXIDUG1jchMCUQ/2q62CSp/VU/z39IGBxa9eN/k6WsmdlKgeCcx2BtoFKMd0LQqfndduYPcnvn2EzJwLrF0p7LQGIO74jkAQ451IeSoDOvlCe9Y9LAjwH1DG4ve7XwuqpKdJ2LcHirLHxQIONdc906U70TVuQzGOJed5huhKBkbGzDi08VsF8zCO9pMHSJ2ioBWVyNSRUf9wVKtPtUFhmgCHT/l0+xdrCeE8m7sT0Zb8qNjdMDylXQhaPm30f/ievIBe5+81w0Kyoj4kFSzr3Q== zentower-installer-access"
  ];

  services.xserver.videoDrivers = ["nvidia"];
  hardware.graphics.enable = true;
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
  };

  home-manager.backupFileExtension = "before-zentower-style";
  home-manager.users.elliott = {lib, ...}: {
    disabledModules = [../../home/ags/default.nix];
    home.stateVersion = lib.mkForce "26.05";
    wayland.windowManager.hyprland = {
      configType = lib.mkForce "lua";
      settings = lib.mkForce {};
      extraConfig = builtins.readFile ./hyprland.lua;
    };
    services.hyprpaper.settings = lib.mkForce {
      splash = false;
      wallpaper = [
        {
          monitor = "";
          path = "${../../../wallpapers/earthset.jpg}";
        }
      ];
    };
  };

  system.stateVersion = "26.05";
}
