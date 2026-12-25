return {
	{
		"github/copilot.vim",
		cmd = "Copilot",
		event = "InsertEnter",
		init = function()
			vim.g.copilot_no_tab_map = true
			vim.g.copilot_filetypes = { markdown = false }
		end,
		config = function()
			vim.keymap.set("i", "<C-l>", 'copilot#Accept("\\<CR>")', {
				expr = true,
				replace_keycodes = false,
				desc = "Copilot accept",
			})
			vim.keymap.set("i", "<M-l>", "<Plug>(copilot-accept-word)", { desc = "Copilot accept word" })

			local function ensure_started()
				if vim.fn.exists("*copilot#Client") == 1 then
					pcall(vim.fn["copilot#Client"])
				elseif vim.fn.exists("*copilot#Init") == 1 then
					pcall(vim.fn["copilot#Init"])
				end
			end

			local function bootstrap()
				ensure_started()

				if vim.fn.exists("*copilot#OnFileType") == 1 then
					pcall(vim.fn["copilot#OnFileType"])
				end
				if vim.fn.exists("*copilot#OnBufEnter") == 1 then
					pcall(vim.fn["copilot#OnBufEnter"])
				end
				if vim.fn.mode():match("^[iR]") then
					if vim.fn.exists("*copilot#OnInsertEnter") == 1 then
						pcall(vim.fn["copilot#OnInsertEnter"])
					elseif vim.fn.exists("*copilot#Schedule") == 1 then
						pcall(vim.fn["copilot#Schedule"])
					end
				end
			end

			vim.schedule(bootstrap)
			vim.defer_fn(bootstrap, 200)
			vim.defer_fn(bootstrap, 1000)

			local group = vim.api.nvim_create_augroup("CopilotBootstrap", { clear = true })
			vim.api.nvim_create_autocmd("InsertEnter", {
				group = group,
				callback = function()
					ensure_started()
					if vim.fn.exists("*copilot#OnFileType") == 1 then
						pcall(vim.fn["copilot#OnFileType"])
					end
					if vim.fn.exists("*copilot#OnInsertEnter") == 1 then
						pcall(vim.fn["copilot#OnInsertEnter"])
					end
				end,
			})
			vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
				group = group,
				callback = function()
					ensure_started()
					if vim.fn.exists("*copilot#OnFileType") == 1 then
						pcall(vim.fn["copilot#OnFileType"])
					end
					if vim.fn.exists("*copilot#OnBufEnter") == 1 then
						pcall(vim.fn["copilot#OnBufEnter"])
					end
				end,
			})
		end,
	},
}
