{
  services.k3s = {
    enable = true;
    role = "server";
    disable = ["servicelb"];
    manifests.cert-manager.source = ./k3s/cert-manager-helmchart.yaml;
    manifests.porkbun-webhook.source = ./k3s/porkbun-webhook-helmchart.yaml;
    manifests.metallb.source = ./k3s/metallb-helmchart.yaml;
    manifests.tailscale-operator.source = ./k3s/tailscale-operator-helmchart.yaml;
    manifests.traefik-loadbalancer.source = ./k3s/traefik-helmchartconfig.yaml;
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
}
