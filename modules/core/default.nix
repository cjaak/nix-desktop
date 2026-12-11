{ DE ? null, lib, ... }: {
  imports = [
    ./locale
    ./nix
    ./terminal
  ] ++ lib.optionals (DE != null) [
    ./boot/systemd
     ];
}
