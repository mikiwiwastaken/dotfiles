return {
	{ "towolf/vim-helm", ft = "helm" },
	{ "b0o/SchemaStore.nvim", lazy = true },

	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = { "b0o/SchemaStore.nvim" },
		config = function()
			-- Requires Neovim 0.11+
			vim.filetype.add({
				pattern = {
					[".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
					[".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
					[".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
				},
			})

			vim.lsp.config("yamlls", {
				settings = {
					yaml = {
						schemaStore = { enable = false, url = "" },
						schemas = vim.tbl_extend("force", require("schemastore").yaml.schemas(), {
							kubernetes = { "k8s/**/*.yaml", "manifests/**/*.yaml" },
						}),
					},
				},
			})

			vim.lsp.config("helm_ls", {
				settings = {
					["helm-ls"] = { yamlls = { path = "yaml-language-server" } },
				},
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = { diagnostics = { globals = { "vim" } } },
				},
			})

			vim.lsp.config("gopls", {
				settings = {
					gopls = {
						gofumpt = true,
						analyses = {
							unusedparams = true,
						},
						staticcheck = true,
					},
				},
			})

			vim.lsp.enable({
				"bashls",
				"dockerls",
				"docker_compose_language_service",
				"yamlls",
				"helm_ls",
				"terraformls",
				"ansiblels",
				"pyright",
				"lua_ls",
				"gopls",
			})

			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local map = function(lhs, rhs, desc)
						vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
					end
					map("gd", vim.lsp.buf.definition, "Go to definition")
					map("gr", vim.lsp.buf.references, "References")
					map("<leader>rn", vim.lsp.buf.rename, "Rename")
					map("<leader>ca", vim.lsp.buf.code_action, "Code action")
				end,
			})

			vim.opt.updatetime = 250

			vim.diagnostic.config({
				virtual_text = false,
				severity_sort = true,
				float = {
					border = "rounded",
					source = "always",
				},
			})

			vim.api.nvim_create_autocmd("CursorHold", {
				callback = function()
					vim.diagnostic.open_float(nil, {
						focusable = false,
						close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
						border = "rounded",
						source = "always",
						prefix = " ",
						scope = "cursor",
					})
				end,
			})
		end,
	},
}
