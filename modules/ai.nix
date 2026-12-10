{
  nixpkgs.allowedUnfreePackages = [
    "copilot-language-server"
  ];
  flake.modules.nixvim.codecompanion = {config, ...}: let
    cfg = config.plugins.codecompanion;
    inherit (config.utils.mkKey) mkKeyMapIf wKeyObjMapIf keymap2Lazy keymapUnlazy;
    keysCodecompanion = mkKeyMapIf config.plugins.codecompanion.enable [
      {
        action = "<cmd>CodeCompanionChat Toggle<CR>";
        key = "<leader>ait";
        options.desc = "CodeCompanion chat toggle";
      }
      {
        action = "<cmd>CodeCompanionChat<CR>";
        key = "<leader>aic";
        options.desc = "CodeCompanion new chat";
      }
      {
        mode = ["n" "v"];
        action = "<cmd>CodeCompanionActions<CR>";
        key = "<leader>aia";
        options.desc = "CodeCompanion actions";
      }
      {
        mode = ["v"];
        action = "<cmd>CodeCompanionAdd<CR>";
        key = "<leader>ail";
        options.desc = "CodeCompanion add to chat";
      }
      {
        mode = ["v"];
        action = "<cmd>CodeCompanion<CR>";
        key = "<leader>aii";
        options.desc = "CodeCompanion inline";
      }
      {
        mode = ["n" "v"];
        action.__raw = ''function() return require("codecompanion").cli({prompt = true}) end'';
        key = "<leader>aiC";
        options.desc = "CodeCompanion CLI prompt";
      }
      {
        action = "<cmd>CodeCompanion /commit<CR>";
        key = "<leader>aiq";
        options.desc = "CodeCompanion quick commit";
      }
    ];
  in {
    keymaps = keymapUnlazy keysCodecompanion;
    plugins = {
      nvim-mcp.enable = true;
      codecompanion = {
        enable = true;
        lazyLoad.settings = {
          before.__raw = ''
            function()
              require("lz.n").trigger_load("mcp-companion-nvim")
              require("lz.n").trigger_load("codecompanion-history.nvim")
            end
          '';
          cmd = [
            "CodeCompanion"
            "CodeCompanionChat"
            "CodeCompanionCLI"
            "CodeCompanionCmd"
            "CodeCompanionActions"
            "CodeCompanionAdd"
          ];
          keys = keymap2Lazy keysCodecompanion;
        };
        luaConfig.pre = ''
          local function load_opencode_mcp()
            local path = vim.fn.expand("~/.config/opencode/opencode.jsonc")
            local ok, lines = pcall(vim.fn.readfile, path)
            if not ok then return {} end

            -- Strip // comments and trailing commas so vim.json.decode can parse JSONC
            local raw = table.concat(lines, "\n")
            raw = raw:gsub("(%s)//[^\n]*", "%1"):gsub(",(%s*[}%]])", "%1")

            local decoded_ok, cfg = pcall(vim.json.decode, raw)
            if not decoded_ok or not cfg.mcp then return {} end

            -- Support both { "mcp": { "servers": { ... } } } and { "mcp": { "name": { ... } } }
            local entries = cfg.mcp.servers or cfg.mcp
            local cc_servers = {}

            for name, srv in pairs(entries) do
              if type(srv) == "table" and srv.type == "local" and not srv.disabled and srv.command then
                cc_servers[name] = {
                  cmd = srv.command,
                  env = srv.environment,
                }
              end
            end
            _G.dd(cc_servers)
            return cc_servers
          end
        '';
        settings = {
          mcp = {
            servers.__raw = ''load_opencode_mcp()'';
            opts = {
              default_servers = {};
              acp_enabled = false;
            };
          };
          opts = {
            language = "English";
            system_prompt = "";
          };
          extensions = {
            history = {
              enable = true;
              opts = {
                picker = "snacks";
              };
            };
            spinner.opts.style =
              if config.plugins.fidget.enable
              then "fidget"
              else "snacks";
          };
          rules = {
            agents_skills = {
              description = "Skills loaded from .agents/skills directory";
              files = [
                "~/.agents/skills/**/SKILLS.md"
                ".agents/skills/**/SKILLS.md"
              ];
            };
            opts.chat.autoload = ["default" "agents_skills"];
          };
        };
      };
      codecompanion-history = {
        enable = true;
        lazyLoad.settings = {
          lazy = true;
        };
      };
      codecompanion-spinners.enable = true;
    };
    utils.wKeyList = wKeyObjMapIf cfg.enable [
      ["<leader>ai" "" "AI"]
    ];
  };
}
