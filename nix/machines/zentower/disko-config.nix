let
  homeDisk = device: {
    inherit device;
    type = "disk";
    content = {
      type = "gpt";
      partitions.home = {
        size = "100%";
        content = {
          type = "lvm_pv";
          vg = "zentower-home";
        };
      };
    };
  };
in {
  disko.devices = {
    disk = {
      system = {
        type = "disk";
        device = "/dev/disk/by-id/nvme-Force_MP600_2005822900012855401D";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = ["umask=0077"];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
      home860 = homeDisk "/dev/disk/by-id/ata-Samsung_SSD_860_EVO_2TB_S3YVNB0M605057N";
      home870 = homeDisk "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_2TB_S753NS0W959992D";
    };

    lvm_vg.zentower-home = {
      type = "lvm_vg";
      lvs.home = {
        size = "100%FREE";
        content = {
          type = "filesystem";
          format = "ext4";
          mountpoint = "/home";
        };
      };
    };
  };
}
