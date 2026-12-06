{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ../../modules/workstation-base.nix
    ./k3s.nix
  ];

  services.displayManager.gdm.enable = true;
  security.rtkit.enable = true;

  services.k3s = {
    enable = true;
    role = "server";
    disable = ["servicelb"];
    manifests.metallb-native.source = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/metallb/metallb/v0.16.2/config/manifests/metallb-native.yaml";
      sha256 = "0vbwh298bm6pakik7q23fxiiz1mzravp3bdac3f4di0ly5lc5xz5";
    };
    # MetalLB advertises Traefik on the K3s Demo VLAN.
    manifests.metallb-traefik-pool.source = pkgs.writeText "metallb-traefik-pool.yaml" ''
      apiVersion: metallb.io/v1beta1
      kind: IPAddressPool
      metadata:
        name: traefik
        namespace: metallb-system
      spec:
        addresses:
          - 10.77.0.10/32
        autoAssign: false
      ---
      apiVersion: metallb.io/v1beta1
      kind: L2Advertisement
      metadata:
        name: traefik
        namespace: metallb-system
      spec:
        ipAddressPools:
          - traefik
        interfaces:
          - ingress8
    '';
    manifests.traefik-loadbalancer.source = pkgs.writeText "traefik-loadbalancer.yaml" ''
      apiVersion: helm.cattle.io/v1
      kind: HelmChartConfig
      metadata:
        name: traefik
        namespace: kube-system
      spec:
        valuesContent: |-
          service:
            annotations:
              metallb.io/loadBalancerIPs: "10.77.0.10"
    '';
  };
  networking.firewall.trustedInterfaces = ["cni0" "flannel.1"];
  networking.vlans.ingress8 = {
    id = 8;
    interface = "enp6s0";
  };
  networking.interfaces.ingress8 = {
    useDHCP = false;
    ipv4.addresses = [{address = "10.77.0.2"; prefixLength = 24;}];
  };

  users.mutableUsers = false;
  users.users.elliott.openssh.authorizedKeys.keys = [
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDNFZUZg93LySz/1Qdg7WBEBdpnSMjJyJmFwnPikmTHJ/MQWC0Bf5kVyfkLxaU3paeRQnoI4RcG9k8DJGy8hnUdxe2Eg5fWtW0+cJ0zm791WisCTb8bCmTBO9053U59qOA7WTrJAVcTylBsBa7R3CGs6FYlMsu8CXvUWrp4XQ2k83DQlzpgr5r9BNIsfbfswXMSm91i/bRSuxSXu2QpV/9C4wHBUYAGz+hTFw8LJgt/lH6ute2w1ed93/vG4CNI9gv1obecc8rrVGvjZk1Q6sPr8PamBxc7Y4HEYWKPtJPq54UK+b2duUuL2tDYVQmJIvto6how+EZ/oAPxMRK5qHJOn2AJ/z0rcPO6FqyggtKeZATOgFCYSNLLrEwiYvppVNiM/hjFRqpk+BZ+gWE1X+D3xXIDUG1jchMCUQ/2q62CSp/VU/z39IGBxa9eN/k6WsmdlKgeCcx2BtoFKMd0LQqfndduYPcnvn2EzJwLrF0p7LQGIO74jkAQ451IeSoDOvlCe9Y9LAjwH1DG4ve7XwuqpKdJ2LcHirLHxQIONdc906U70TVuQzGOJed5huhKBkbGzDi08VsF8zCO9pMHSJ2ioBWVyNSRUf9wVKtPtUFhmgCHT/l0+xdrCeE8m7sT0Zb8qNjdMDylXQhaPm30f/ievIBe5+81w0Kyoj4kFSzr3Q== zentower-installer-access"
  ];

  programs.hyprland.enable = true;
  services.xserver.videoDrivers = ["nvidia"];
  hardware.graphics.enable = true;
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
  };
  environment.systemPackages = [
    pkgs.ffmpeg-full
    pkgs.grim
    pkgs.wofi
    pkgs.zenity
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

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
