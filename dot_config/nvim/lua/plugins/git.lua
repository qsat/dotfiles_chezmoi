return {
	{
		"lewis6991/gitsigns.nvim",
		lazy = true,
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("gitsigns").setup({
				signcolumn = true,
				numhl = true,
				linehl = false,
				current_line_blame = true,
				on_attach = function(bufnr)
					local gitsigns = require("gitsigns")

					local function map(mode, l, r, opts)
						opts = opts or {}
						opts.buffer = bufnr
						vim.keymap.set(mode, l, r, opts)
					end

					-- Navigation
					map("n", "]c", function()
						if vim.wo.diff then
							vim.cmd.normal({ "]c", bang = true })
						else
							gitsigns.nav_hunk("next")
						end
					end)

					map("n", "[c", function()
						if vim.wo.diff then
							vim.cmd.normal({ "[c", bang = true })
						else
							gitsigns.nav_hunk("prev")
						end
					end)

					-- Actions
					map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "stage_hunk" })
					map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "reset_hunk" })
					map("n", "<leader>hj", function()
						gitsigns.nav_hunk("next")
					end, { desc = "next_hunk" })
					map("n", "<leader>hk", function()
						gitsigns.nav_hunk("prev")
					end, { desc = "prev_hunk" })
					map("v", "<leader>hs", function()
						gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
					end, { desc = "stage_line" })
					map("v", "<leader>hr", function()
						gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
					end, { desc = "reset_stage_line" })
					map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "stage buffer" })
					map("n", "<leader>hu", gitsigns.undo_stage_hunk, { desc = "undo stage hunk" })
					map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "reset buffer" })
					map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "preview hunk" })
					map("n", "<leader>hb", function()
						gitsigns.blame_line({ full = true })
					end, { desc = "blame line" })
					map("n", "<leader>tb", gitsigns.toggle_current_line_blame, { desc = "toggle_current_line_blame" })
					map("n", "<leader>hd", gitsigns.diffthis, { desc = "diff this" })
					map("n", "<leader>hD", function()
						gitsigns.diffthis("~")
					end, { desc = "diff this" })
					map("n", "<leader>td", gitsigns.toggle_deleted, { desc = "toggle_deleted" })

					-- Text object
					map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "select_hunk" })
				end,
			})
		end,
	},

	{
		"sindrets/diffview.nvim",
		config = function()
			require("diffview").setup({})

			-- Diffview のタブで :q（ZZ・:wq・<C-w>q も同じ）を実行したら、残りの差分とファイル一覧も含めて Diffview ごと閉じる
			vim.api.nvim_create_autocmd("QuitPre", {
				group = vim.api.nvim_create_augroup("diffview-close-whole-view", { clear = true }),
				callback = function()
					local tab = vim.api.nvim_get_current_tabpage()
					if not require("diffview.lib").tabpage_to_view(tab) then
						return
					end
					vim.schedule(function()
						if
							not vim.api.nvim_tabpage_is_valid(tab) or not require("diffview.lib").tabpage_to_view(tab)
						then
							return
						end
						vim.api.nvim_set_current_tabpage(tab)
						vim.cmd("DiffviewClose")
					end)
				end,
			})
		end,
	},

	{
		"tpope/vim-fugitive",
		-- cmd で遅延させると、初回の `:Gcd | Ack! ...`（<leader>a）で `|` 以降まで引数扱いになり失敗する
		event = "VeryLazy",
	},

	{
		"linrongbin16/gitlinker.nvim",
		cmd = "GitLink",
		keys = {
			{ "<leader>gy", "<cmd>GitLink<cr>", mode = { "n", "v" }, desc = "Yank git link" },
			{ "<leader>gY", "<cmd>GitLink!<cr>", mode = { "n", "v" }, desc = "Open git link" },
		},
		opts = function()
			-- GitHub Enterprise 用。github.com などの既定はプラグイン側が持っている。
			local function ghe(kind)
				return "https://ghe.misosiru.io/{_A.ORG}/{_A.REPO}/"
					.. kind
					.. "/{_A.REV}/{_A.FILE}?plain=1#L{_A.LSTART}"
					.. "{(_A.LEND > _A.LSTART and ('-L' .. _A.LEND) or '')}"
			end
			return {
				router = {
					browse = { ["^ghe%.misosiru%.io"] = ghe("blob") },
					blame = { ["^ghe%.misosiru%.io"] = ghe("blame") },
				},
			}
		end,
	},

	{
		"pwntester/octo.nvim",
		lazy = true,
		cmd = "Octo",
		opts = {
			picker = "snacks",
			-- bare Octo command opens picker of commands
			enable_builtin = true,
		},
		keys = {
			{
				"<leader>oi",
				"<CMD>Octo issue list<CR>",
				desc = "List GitHub Issues",
			},
			{
				"<leader>op",
				"<CMD>Octo pr list<CR>",
				desc = "List GitHub PullRequests",
			},
			{
				"<leader>od",
				"<CMD>Octo discussion list<CR>",
				desc = "List GitHub Discussions",
			},
			{
				"<leader>on",
				"<CMD>Octo notification list<CR>",
				desc = "List GitHub Notifications",
			},
			{
				"<leader>os",
				function()
					require("octo.utils").create_base_search_command({ include_current_repo = true })
				end,
				desc = "Search GitHub",
			},
		},
		dependencies = {
			"nvim-lua/plenary.nvim",
			"folke/snacks.nvim",
			"nvim-tree/nvim-web-devicons",
		},
	},
}
