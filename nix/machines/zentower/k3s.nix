{pkgs, ...}: {
  services.k3s = {
    enable = true;
    role = "server";
    disable = ["servicelb"];
    # Give pods the uplink resolvers instead of the host's Tailscale stub.
    extraFlags = ["--resolv-conf=/run/systemd/resolve/resolv.conf"];
    manifests.cert-manager.source = ./k3s/cert-manager-helmchart.yaml;
    manifests.porkbun-webhook.source = ./k3s/porkbun-webhook-helmchart.yaml;
    # Keep ownership of the existing native installation on Zentower.
    manifests.metallb-native.source = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/metallb/metallb/v0.16.2/config/manifests/metallb-native.yaml";
      sha256 = "0vbwh298bm6pakik7q23fxiiz1mzravp3bdac3f4di0ly5lc5xz5";
    };
    manifests.tailscale-operator.source = ./k3s/tailscale-operator-helmchart.yaml;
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
    manifests.traefik-loadbalancer.source = ./k3s/traefik-helmchartconfig.yaml;
  };

  networking.firewall.trustedInterfaces = ["cni0" "flannel.1"];
  networking.vlans.ingress8 = {
    id = 8;
    interface = "enp6s0";
  };
  networking.interfaces.ingress8 = {
    useDHCP = false;
    ipv4.addresses = [
      {
        address = "10.77.0.2";
        prefixLength = 24;
      }
    ];
  };
}
