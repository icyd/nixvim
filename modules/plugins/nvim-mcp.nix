{inputs, ...}: {
  flake.modules.nixvim.core = {
    lib,
    pkgs,
    ...
  }:
    lib.nixvim.plugins.mkNeovimPlugin rec {
      name = "nvim-mcp";
      moduleName = name;
      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.vimUtils.buildVimPlugin {
          pname = "nvim-mcp";
          version = inputs.nvim-mcp.shortRev or "unstable";
          src = inputs.nvim-mcp;
        };
      };
      maintainers = [];
    };
}
