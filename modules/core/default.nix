{ DE ? null, lib, ... }: {
  imports = [
    ./cli
    ./locale
    ./nix
    ./ssh
  ] ++ lib.optionals (DE != null) [
    ./boot/systemd
     ];
}
