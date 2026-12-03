# Bluetooth keyboards at disk unlock

`studiobox` and `zenbox` start Bluetooth in the systemd initrd before the
LUKS unlock services. The initrd includes USB Bluetooth/HID drivers, MediaTek
firmware, D-Bus, BlueZ, and a local snapshot of `/var/lib/bluetooth`.

Pair and trust the keyboard on each desktop while normally booted, then rebuild
that host's boot configuration. For example, on studiobox, from this directory:

```sh
bluetoothctl
# In bluetoothctl: power on, scan on, pair <address>, trust <address>, connect <address>
# Then: quit
sudo nixos-rebuild boot --flake path:.#studiobox
```

Use `#zenbox` on zenbox. Rebuild after changing pairings so the initrd receives
the updated keys. On a fresh installation with no Bluetooth state directory,
create it first with `sudo install -d -m 0700 /var/lib/bluetooth` (under `/mnt`
when installing there). An empty directory allows installation but cannot
reconnect a keyboard until it has been paired and another rebuild performed.

Pairing keys are appended on the target machine during bootloader installation;
they are not committed or copied into the Nix store. They are present in the
unencrypted initrd on the boot partition, including keys for other paired devices.
Keep a wired keyboard available for the first reboot to verify Bluetooth input
at the password prompt. These changes do not configure automatic disk unlock.

# Installing

First copy the disko config over

```
scp disko-config.nix nixos@nixos:/tmp/disko-config.nix
```

Then create a file containing your password at /tmp/secret.key

```
echo 'my-password' > /tmp/secret.key
```

Next, create the partition table using disko.

```
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- --mode disko /tmp/disko-config.nix
```

Once complete, generate the config on the machine, telling nix to not generate filesystems.

```
nixos-generate-config --no-filesystems --root /mnt
```

Afterwards, copy both the config over, and the disko config

```
scp configuration.nix root@nixos:/mnt/etc/nixos/configuration.nix
scp disko-config.nix root@nixos:/mnt/etc/nixos/disko-config.nix
```

Finally, you can install nixos and then reboot

```
nixos-install
reboot
```
