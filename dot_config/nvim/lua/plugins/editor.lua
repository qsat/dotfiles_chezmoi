return {
	-- インデント幅をファイルから自動判定
	"tpope/vim-sleuth",

	{
		"kylechui/nvim-surround",
		version = "*",
		event = "ModeChanged",
		config = function()
			require("nvim-surround").setup({})
		end,
	},

	{
		"christoomey/vim-tmux-navigator",
		event = "VimEnter",
		config = function()
			vim.keymap.set("n", "<C-h>", ":TmuxNavigateLeft<CR>", { noremap = true, silent = true })
			vim.keymap.set("n", "<C-j>", ":TmuxNavigateDown<cr>", { noremap = true, silent = true })
			vim.keymap.set("n", "<C-k>", ":TmuxNavigateUp<cr>", { noremap = true, silent = true })
			vim.keymap.set("n", "<C-l>", ":TmuxNavigateRight<cr>", { noremap = true, silent = true })
			vim.keymap.set("n", "<c-\\>", ":TmuxNavigatePrevious<cr>", { noremap = true, silent = true })
		end,
	},

	{
		"akinsho/toggleterm.nvim",
		version = "*",
		config = function()
			require("toggleterm").setup({
				size = 80,
				open_mapping = [[<c-t>]],
				hide_numbers = true,
				shade_filetypes = {},
				shade_terminals = true,
				shading_factor = 2,
				start_in_insert = true,
				insert_mappings = true,
				persist_size = true,
				direction = "vertical",
				close_on_exit = true,
				float_opts = {
					border = "curved",
					winblend = 0,
					width = 80,
					height = 80,
				},
				on_open = function(term)
					-- ターミナルが開いた時に左端へ移動させる
					vim.cmd("wincmd H")
					vim.defer_fn(function()
						local win_id = term.window
						if vim.api.nvim_win_is_valid(win_id) then
							vim.api.nvim_win_set_width(win_id, 80) -- ここで確実に幅を80にする
							vim.wo[win_id].winfixwidth = true
						end
					end, 10) -- 10ミリ秒待つ
				end,
			})
		end,
	},

	{
		"stevearc/aerial.nvim",
		cmd = { "AerialToggle", "AerialOpen", "AerialClose", "AerialInfo" },
		keys = {
			{ "<C-;>", "<cmd>AerialToggle!<CR>", desc = "Toggle outline" },
		},
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-tree/nvim-web-devicons",
		},
		opts = {
			on_attach = function(bufnr)
				-- Jump forwards/backwards with '{' and '}'
				vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
				vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
			end,
			layout = { min_width = 40 },
		},
	},
}
