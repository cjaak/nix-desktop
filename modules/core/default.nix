{ DE ? null, lib, ... }: {
  imports = [
    ./locale
    ./nix
    ./ssh
    ./terminal
  ] ++ lib.optionals (DE != null) [
    ./boot/systemd
     ];
}
