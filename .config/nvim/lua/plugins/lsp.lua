return {
  -- Mason
  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = {},
  },

  -- Mason LSP integration
  {
    "mason-org/mason-lspconfig.nvim",
    lazy = false,
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "lua_ls",
        "basedpyright",
        "ts_ls",
        "html",
        "cssls",
        "jsonls",
        "clangd",
        -- "gopls",
        "rust_analyzer",
        "bashls",
      },

      -- Only enable servers configured below
      automatic_enable = false,
    },
  },

  -- Mason Tool Installer
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = {
      "mason-org/mason.nvim",
    },
    opts = {
      ensure_installed = {
        "stylua",
        "emmet-language-server",
        "prettier",
        "ruff",
        "clang-format",
        "shfmt",
        "gdtoolkit",
      },

      auto_update = false,
      run_on_start = true,
    },
  },


  -- LSP configuration
  {
    "neovim/nvim-lspconfig",
    event = {
      "BufReadPre",
      "BufNewFile",
    },

    config = function()
      -- GDScript LSP
      vim.lsp.config("gdscript", {
        cmd = vim.lsp.rpc.connect("127.0.0.1", 6005),

        filetypes = {
          "gdscript",
        },

        root_markers = {
          "project.godot",
          ".git",
        },
      })

      -- Lua LSP
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = {
              globals = {
                "vim",
              },
            },

            workspace = {
              checkThirdParty = false,
            },

            telemetry = {
              enable = false,
            },
          },
        },
      })

      -- Python LSP
      vim.lsp.config("basedpyright", {
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "basic",
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
            },
          },
        },
      })

      -- Enabled language servers
      local servers = {
        "lua_ls",
        "gdscript",
        "basedpyright",
        "ts_ls",
        "html",
        "cssls",
        "jsonls",
        "emmet_language_server",
        "clangd",
        "gopls",
        "rust_analyzer",
        "bashls",
      }

      for _, server in ipairs(servers) do
        vim.lsp.enable(server)
      end

      -- LSP keymaps
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, {
              buffer = args.buf,
              desc = desc,
            })
          end

          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gr", vim.lsp.buf.references, "References")
          map("gi", vim.lsp.buf.implementation, "Implementation")
          map("K", vim.lsp.buf.hover, "Hover documentation")

          map("<leader>rn", vim.lsp.buf.rename, "Rename")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
        end,
      })

      -- Diagnostics
      vim.diagnostic.config({
        virtual_text = false,
        severity_sort = true,

        float = {
          border = "rounded",
          source = "if_many",
          focusable = false,
        },
      })

      -- Diagnostic on CursorHold
      local diag_float_group =
          vim.api.nvim_create_augroup(
            "DiagnosticFloat",
            { clear = true }
          )

      vim.api.nvim_create_autocmd("CursorHold", {
        group = diag_float_group,

        callback = function()
          -- Avoid duplicate diagnostic floats
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local cfg = vim.api.nvim_win_get_config(win)

            if cfg.relative ~= ""
                and vim.w[win].diagnostic_float then
              return
            end
          end

          local line =
              vim.api.nvim_win_get_cursor(0)[1] - 1

          -- Check diagnostics on current line
          if vim.tbl_isempty(vim.diagnostic.get(0, {
                lnum = line,
              })) then
            return
          end

          local _, win = vim.diagnostic.open_float(nil, {
            focus = false,
            scope = "cursor",

            close_events = {
              "BufLeave",
              "CursorMoved",
              "InsertEnter",
              "FocusLost",
            },
          })

          if win then
            vim.w[win].diagnostic_float = true
          end
        end,
      })
    end,
  },
}
