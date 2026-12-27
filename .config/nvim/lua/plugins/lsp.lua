return {
	{
		"mason-org/mason.nvim",
		lazy = false,
		opts = {},
	},

	{
  	"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			-- GDScript LSP
			vim.lsp.config("gdscript", {
				cmd = vim.lsp.rpc.connect("127.0.0.1", 6005),
				filetypes = { "gdscript" },
				root_markers = {
					"project.godot",
					".git",
				},
			})

			vim.lsp.enable("gdscript")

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

			-- Show diagnostic on CursorHold
			local diag_float_group =
				vim.api.nvim_create_augroup("DiagnosticFloat", { clear = true })

			vim.api.nvim_create_autocmd("CursorHold", {
				group = diag_float_group,
				callback = function()
					for _, win in ipairs(vim.api.nvim_list_wins()) do
						local cfg = vim.api.nvim_win_get_config(win)

						if cfg.relative ~= "" and vim.w[win].diagnostic_float then
							return
						end
					end

					local line = vim.api.nvim_win_get_cursor(0)[1] - 1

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
