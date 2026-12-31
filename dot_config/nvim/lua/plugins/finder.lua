local function smart_files()
	local picker = require("snacks").picker
	local root = require("snacks.git").get_root()
	local sources = require("snacks.picker.config.sources")

	local files = root == nil and sources.files
		or vim.tbl_deep_extend("force", sources.git_files, {
			untracked = true,
		})

	picker({
		multi = { "recent", "buffers", files },
		format = "file",
		matcher = { frecency = true, sort_empty = true },
		filter = { cwd = true },
		transform = "unique_file",
	})
end

return {
	{
		"folke/snacks.nvim",
		---@type table<string, any>
		opts = {
			image = {
				enabled = true,
				doc = {
					inline = true,
					render = true,
				},
			},
			picker = {
				enabled = true,
				prompt = "   ",
				formatters = {
					file = { icon_width = 3 },
				},
				layouts = {
					default = {
						layout = {
							box = "horizontal",
							border = "none",
							width = 0.8,
							min_width = 120,
							height = 0.8,
							{
								box = "vertical",
								border = "none",
								{
									win = "input",
									height = 1,
									border = { " ", " ", " ", " ", " ", " ", " ", " " },
									title = "{title} {live} {flags}",
								},
								{
									win = "list",
									border = { " ", " ", " ", " ", " ", " ", " ", " " },
								},
							},
							{
								win = "preview",
								title = "{preview}",
								border = { " ", " ", " ", " ", " ", " ", " ", " " },
								width = 0.5,
								wo = { number = false },
							},
						},
					},
				},
			},
		},
		keys = {
			{ "<leader><leader>", mode = "n", noremap = true, desc = "Files: Open files", smart_files },
			{
				"<leader>m",
				mode = "n",
				noremap = true,
				desc = "Files: Open files (recent)",
				function()
					require("snacks").picker.recent()
				end,
			},
			{
				"<leader>gs",
				mode = "n",
				noremap = true,
				desc = "Git: Status",
				function()
					require("snacks").picker.git_status()
				end,
			},
			{
				"<leader>gg",
				mode = "n",
				noremap = true,
				desc = "Files: Grep",
				function()
					require("snacks").picker.grep({ hidden = true })
				end,
			},
			{
				"<leader>sd",
				mode = "n",
				noremap = true,
				desc = "Search: Diagnostics",
				function()
					require("snacks").picker.diagnostics()
				end,
			},
			{
				"<leader>sD",
				desc = "Search: Buffer Diagnostics",
				noremap = true,
				function()
					require("snacks").picker.diagnostics_buffer()
				end,
			},
		},
	},

	{
		"stevearc/oil.nvim",
		dependencies = { { "echasnovski/mini.icons", opts = {} } },
		config = function()
			require("oil").setup({
				default_file_explorer = true,
				delete_to_trash = true,
				lsp_file_methods = { enabled = true },

				columns = {
					"icon",
					"permissions",
					"size",
					"filename",
				},

				keymaps = {
					["<C-l>"] = false,
					["<C-h>"] = false,
					["<C-v>"] = { "actions.select", mode = "n", opts = { vertical = true } },
				},
				view_options = {
					show_hidden = true,
				},
				win_options = {
					winbar = "%#@attribute.builtin#%{substitute(v:lua.require('oil').get_current_dir(), '^' . $HOME, '~', '')}",
				},
			})

			vim.api.nvim_create_augroup("OilRelPathFix", {})
			vim.api.nvim_create_autocmd("BufLeave", {
				group = "OilRelPathFix",
				pattern = "oil:///*",
				callback = function()
					vim.cmd("cd .")
				end,
			})
		end,
	},

	{
		"mileszs/ack.vim",
		cmd = "Ack",
		init = function()
			-- 検索の実体は rg。1 行に複数回ヒットしても 1 件にまとめる（--vimgrep だと
			-- 同じ行が重複し、Qfreplace での一括置換がやりにくい）
			vim.g.ackprg = "rg --with-filename --line-number --column --no-heading --color=never --no-messages"
		end,
	},

	{
		"thinca/vim-qfreplace",
		lazy = true,
		cmd = "Qfreplace",
	},
}
