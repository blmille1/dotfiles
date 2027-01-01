{ pkgs, ... }:
let
  bloodNvim = pkgs.vimUtils.buildVimPlugin {
    pname = "blood-nvim";
    version = "0.0.28";
    src = pkgs.fetchFromGitHub {
      owner = "anomalyco";
      repo = "blood";
      rev = "v0.0.28";
      hash = "sha256-zrrGGLIhVESmj6Yd/4zyQJtJrrpoHn4gO2+DwNsaMEE=";
    };
    installPhase = ''
      mkdir -p "$out"
      cp -r "$src/editors/nvim/." "$out/"
    '';
    meta = {
      homepage = "https://github.com/anomalyco/blood";
      license = pkgs.lib.licenses.mit;
    };
  };
in {
  programs.neovim = {
    enable = true;
    defaultEditor = true; # sets $EDITOR/$VISUAL
    viAlias = true;
    vimAlias = true;

    withRuby = false;
    withPython3 = false;
    extraPackages = [ pkgs.tree-sitter pkgs.stdenv.cc ];

    plugins = with pkgs.vimPlugins; [
      bloodNvim
      {
        plugin = snacks-nvim;
        type = "lua";
        config = ''
          require("snacks").setup({
            picker = { enabled = true },
            notifier = { enabled = true},
            input = { enabled = true }
          })

          vim.keymap.set("n", "<leader>f", function() Snacks.picker.files() end, {desc = "Find Files"})
          vim.keymap.set("n", "<leader>s", function() Snacks.picker.grep() end, {desc = "Search Text"})
          vim.keymap.set("n", "<leader>b", function() Snacks.picker.buffers() end, {desc = "Buffers"})
          vim.keymap.set("n", "gd", function() Snacks.picker.lsp_definitions() end, {desc = "Goto Definition"})
        '';
      }
      {
        plugin = oil-nvim;
        type = "lua";
        config = ''
          require("oil").setup({
            view_options = { show_hidden = true },
          })

          vim.keymap.set("n", "<leader>e", "<cmd>Oil<cr>", { desc = "File Browser" })
        '';
      }
      {
        plugin = nvim-treesitter;
        type = "lua";
        config = ''
          require("nvim-treesitter").setup()

          vim.api.nvim_create_autocmd("User", {
            pattern = "TSUpdate",
            callback = function()
              require("nvim-treesitter.parsers").blood = {
                install_info = {
                  url = "https://github.com/anomalyco/tree-sitter-blood",
                  -- Keep parser downloads pinned for reproducible installs.
                  revision = "53868306130cb4039580b2d12bf9d57684f93ab8",
                },
              }
            end,
          })
        '';
      }
      {
        plugin = neogit;
        type = "lua";
        config = ''
          require("neogit").setup({ })

          vim.keymap.set("n", "<leader>g", function() require("neogit").open() end, { desc = "Neogit" })
        '';
      }
      plenary-nvim  # for neogit
      diffview-nvim # for neogit
      {
        plugin = gitsigns-nvim;
        type = "lua";
        config = ''
          require("gitsigns").setup({
            current_line_blame = true
          })
        '';
      }
      {
        plugin = which-key-nvim;
        type = "lua";
        config = ''
          require("which-key").setup({})
        '';
      }
    ];

    initLua = ''
      local o = vim.opt
      vim.g.mapleader = ' '
      o.number = true
      o.relativenumber = true

      o.expandtab = true
      o.tabstop = 2
      o.shiftwidth = 2
      o.softtabstop = 2
      o.ignorecase = true
      o.smartcase = true      -- case-sensitive if capital is present
      o.scrolloff = 16        -- keep cursor away from screen edges
      o.undofile = true       -- persistant undo across sessions

      vim.cmd("syntax on")
      vim.cmd("filetype plugin indent on")

      vim.lsp.config("blood", {
        cmd = { "blood", "lsp" },
        filetypes = { "blood" },
        root_dir = function(bufnr, on_dir)
          local name = vim.api.nvim_buf_get_name(bufnr)
          local root = vim.fs.root(name, "workspace.blood")
            or vim.fs.root(name, "package.blood")
            or vim.fs.root(name, ".git")
          if root then
            on_dir(root)
          end
        end,
      })
      vim.lsp.enable("blood")

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "blood",
        callback = function()
          vim.treesitter.start()
          vim.wo[0][0].foldmethod = "expr"
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.wo[0][0].foldlevel = 99
        end,
      })

      vim.cmd("colorscheme habamax")

      -- Keybinds
      -- save by Esc
      vim.keymap.set('n', '<Esc>', ':w<CR>', { desc = Save })
      -- select all
      vim.keymap.set('n', '<C-a>', 'ggVG', { desc = 'Select All' })
      -- don't clobber buffer on selection paste
      vim.cmd([[ xnoremap <expr> p 'pgv"'.v:register.'y' ]])
    '';
  };
}
