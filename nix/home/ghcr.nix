{config, lib, pkgs, ...}: let
  ghcrCredentialHelper = pkgs.writeScriptBin "docker-credential-sops-ghcr" ''
    #!${pkgs.python3}/bin/python3
    import json
    import subprocess
    import sys

    if len(sys.argv) == 2 and sys.argv[1] == "get":
        registry = sys.stdin.read().strip().rstrip("/")
        if registry not in ("ghcr.io", "https://ghcr.io"):
            sys.exit("credential not found in native keychain")
        try:
            decrypted = subprocess.run(
                ["${pkgs.sops}/bin/sops", "--decrypt", "--output-type", "json", "${config.home.homeDirectory}/.dotfiles/nix/secrets/ghcr.yaml"],
                check=True, stdout=subprocess.PIPE, text=True,
            )
            secret = json.loads(decrypted.stdout)
            print(json.dumps({"Username": secret["ghcr_username"], "Secret": secret["ghcr_token"]}))
        except (OSError, subprocess.CalledProcessError, ValueError, KeyError):
            sys.exit("Unable to decrypt the GHCR SOPS secret")
    elif len(sys.argv) == 2 and sys.argv[1] == "list":
        print("{}")
    else:
        sys.exit("GHCR credentials are managed by SOPS; edit secrets/ghcr.yaml instead")
  '';
  registryCredentialHelper = pkgs.writeScriptBin "docker-credential-sops-registry" ''
    #!${pkgs.python3}/bin/python3
    import json
    import subprocess
    import sys

    if len(sys.argv) == 2 and sys.argv[1] == "get":
        registry = sys.stdin.read().strip().rstrip("/")
        if registry not in ("registry.tail519a00.ts.net", "https://registry.tail519a00.ts.net"):
            sys.exit("credential not found in native keychain")
        try:
            decrypted = subprocess.run(
                ["${pkgs.sops}/bin/sops", "--decrypt", "--output-type", "json", "${config.home.homeDirectory}/.dotfiles/nix/secrets/registry.yaml"],
                check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
            )
            secret = json.loads(decrypted.stdout)
            username, password = secret["registry_username"], secret["registry_password"]
            if not isinstance(username, str) or not isinstance(password, str) or not username or not password:
                raise ValueError("Invalid registry credential")
            print(json.dumps({"Username": username, "Secret": password}))
        except (OSError, subprocess.CalledProcessError, ValueError, KeyError):
            sys.exit("Unable to decrypt the registry SOPS secret")
    elif len(sys.argv) == 2 and sys.argv[1] == "list":
        print("{}")
    else:
        sys.exit("Registry credentials are managed by SOPS; edit secrets/registry.yaml instead")
  '';
  dockerSettings = {
    credsStore = if pkgs.stdenv.hostPlatform.isDarwin then "desktop" else "secretservice";
    credHelpers."ghcr.io" = "sops-ghcr";
    credHelpers."registry.tail519a00.ts.net" = "sops-registry";
  };
in {
  home.packages = [ghcrCredentialHelper registryCredentialHelper];
  home.file = lib.mkIf (!pkgs.stdenv.hostPlatform.isDarwin) {
    ".docker/config.json".text = builtins.toJSON dockerSettings;
  };
  # Docker Desktop writes its own settings to this file.
  home.activation.mergeDockerConfig = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.hm.dag.entryAfter ["linkGeneration"] ''
      run ${pkgs.python3}/bin/python3 - ${lib.escapeShellArg (builtins.toJSON dockerSettings)} <<'PY'
      import json
      import os
      from pathlib import Path
      import sys
      import tempfile

      path = (Path.home() / ".docker" / "config.json").resolve()
      settings = json.loads(sys.argv[1])
      try:
          config = json.loads(path.read_text())
      except FileNotFoundError:
          config = {}
      previous = json.dumps(config, sort_keys=True)
      config.setdefault("credsStore", settings["credsStore"])
      config.setdefault("credHelpers", {}).update(settings["credHelpers"])
      if json.dumps(config, sort_keys=True) != previous:
          path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
          with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as output:
              temporary = Path(output.name)
              try:
                  json.dump(config, output, indent=2)
                  output.write("\n")
                  output.close()
                  os.replace(temporary, path)
              finally:
                  temporary.unlink(missing_ok=True)
      PY
    ''
  );
}
