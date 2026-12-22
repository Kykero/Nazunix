{
  den.hosts.x86_64-linux = {
    dazai.users.nazuna = { };    # laptop, 8GB RAM
    yamori.users.nazuna = { };   # desktop, builder

    # install gateways: same machines, minimal profile.
    # installed first so /etc/nix/nix.conf knows the caches before full pulls the desktop
    dazai-base = {
      hostName = "dazai";
      profile = "base";
      users.nazuna = { };
    };
    yamori-base = {
      hostName = "yamori";
      profile = "base";
      users.nazuna = { };
    };

    hestia.users.nazuna = { };   # desktop, Ryzen 7 9800X3D + RX 9070 XT
    hestia-base = {
      hostName = "hestia";
      profile = "base";
      users.nazuna = { };
    };

    # den-bootstrap inserts new hosts above this line
  };
}
