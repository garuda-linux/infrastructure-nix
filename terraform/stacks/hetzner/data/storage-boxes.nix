{
  hetzner.storageBoxes.backups = {
    name = "Backups";
    storage_box_type = "bx21";
    location = "fsn1";

    access_settings = {
      ssh_enabled = true;
      reachable_externally = true;
      samba_enabled = false;
      webdav_enabled = false;
      zfs_enabled = false;
    };

    snapshot_plan = {
      hour = 3;
      minute = 0;
      max_snapshots = 7;
    };

    # The borgmatic repository of each host, as hosts/<host>/<host>.
    subaccounts = {
      aerialis = { };
      hope = { };
      stormwing = { };
    };
  };
}
