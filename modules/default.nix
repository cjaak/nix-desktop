{ DE ? null, lib, ... }:
let
  deList = if DE == null then []
           else if builtins.isList DE then DE
           else [ DE ];
in {
  imports = [
    ./core
    ./virt   # every host; each part is a my.virt.* option, on by default where DE != null
  ] ++ lib.optionals (deList != []) [
    ./apps
    ./hardware
  ] ++ map (de: ./. + "/${de}") deList;
}