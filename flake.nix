{
  description = "Icyd's nixvim configuration";
  nixConfig = {
    extra-substituters = [
      "https://icyd.cachix.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "icyd.cachix.org-1:gndst9U1QOpne+Ib7Dx5W70MNHJy6bezdPhQHIJhy8I="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    allow-import-from-derivation = false;
  };
  outputs = _flakeInputs: let
    inputs = import ./.tack;
  in
    inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}
