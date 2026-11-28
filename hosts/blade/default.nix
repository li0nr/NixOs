{ ... }: {
  imports = [
    ./hardware-configuration.nix  # Specific to your PC hardware
    ./configuration.nix           # General PC settings (hostname, etc.)

    ../../modules/services/netbird.nix
  ];

  security.sudo.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.docker.daemon.settings = {
    data-root = "/SSD_SANDISK/docker";
  };

  # Pi-hole binds 192.168.1.148:53; allow it before DHCP assigns the address at boot,
  # otherwise Docker fails the bind and never retries the container.
  boot.kernel.sysctl."net.ipv4.ip_nonlocal_bind" = 1;

  # to help us export paperless in clean way.
  services.cron = {
    enable = true;
    systemCronJobs = [
      "0 3 * * 0 root cd /home/li0nr/dockers/paperless && /run/current-system/sw/bin/docker compose exec -T paperless document_exporter ../export --delete --compare-checksums --no-progress-bar >> /var/log/paperless-backup.log 2>&1"
      # Nightly internet blackout: block every domain 23:30-04:30 (Asia/Jerusalem).
      # Allow local.api.ftl first: the pihole CLI looks it up to find its API, and '.*' would block it.
      "30 23 * * * root /run/current-system/sw/bin/docker exec pihole pihole allow local.api.ftl --comment 'keep pihole CLI working during blackout' >> /var/log/pihole-blackout.log 2>&1; /run/current-system/sw/bin/docker exec pihole pihole --regex '.*' --comment 'nightly blackout' >> /var/log/pihole-blackout.log 2>&1"
      "30 4 * * * root /run/current-system/sw/bin/docker exec pihole pihole --regex remove '.*' >> /var/log/pihole-blackout.log 2>&1"
    ];
  };


}
