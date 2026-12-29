return {
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		opts = {},
		dependencies = {
			"MunifTanjim/nui.nvim",
			"rcarriga/nvim-notify",
		},
	},

	{
		"b0o/incline.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local devicons = require("nvim-web-devicons")
			require("incline").setup({
				window = {
					padding = 2,
					placement = { vertical = "top" },
				},
				render = function(props)
					local fpath = vim.api.nvim_buf_get_name(props.buf)
					local filename = vim.fn.fnamemodify(fpath, ":t")
					if filename == "" then
						filename = "*"
					end

					local ft_icon, ft_color = devicons.get_icon_color(filename)

					local cursor = vim.api.nvim_win_get_cursor(props.win)
					local line = cursor[1]

					local function get_git_diff()
						local icons = { removed = " ", changed = " ", added = " " }
						local signs = vim.b[props.buf].gitsigns_status_dict
						local labels = {}
						if signs == nil then
							return labels
						end
						for name, icon in pairs(icons) do
							if tonumber(signs[name]) and signs[name] > 0 then
								table.insert(labels, { icon .. signs[name] .. " ", group = "Diff" .. name })
							end
						end
						if #labels > 0 then
							table.insert(labels, { "┊ " })
						end
						return labels
					end

					local function get_diagnostic_label()
						local icons = { error = " ", warn = " ", info = " ", hint = "？" }
						local label = {}

						for severity, icon in pairs(icons) do
							local n = #vim.diagnostic.get(
								props.buf,
								{ severity = vim.diagnostic.severity[string.upper(severity)] }
							)
							if n > 0 then
								table.insert(label, { icon .. n .. " ", group = "DiagnosticSign" .. severity })
							end
						end
						if #label > 0 then
							table.insert(label, { "┊ " })
						end
						return label
					end

					return {
						{ line .. " ┊ " },
						{ get_diagnostic_label() },
						{ get_git_diff() },
						{ (ft_icon or "") .. "  ", guifg = ft_color, guibg = "none" },
						{
							filename .. " ",
							gui = vim.bo[props.buf].modified and "bold,italic" or "bold",
						},
					}
				end,
			})
		end,
	},

	{
		"folke/which-key.nvim",
		event = "VimEnter", -- Sets the loading event to 'VimEnter'
		config = function() -- This is the function that runs, AFTER loading
			require("which-key").setup({
				icons = {
					separator = ">",
				},
				win = { width = 0.5 },
			})

			-- Document existing key chains
			require("which-key").add({
				{ "<leader>c", group = "[C]ode" },
				{ "<leader>d", group = "[D]iffview" },
				{ "<leader>g", group = "[G]it / Grep" },
				{ "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
				{ "<leader>o", group = "[O]cto (GitHub)" },
				{ "<leader>r", group = "[R]ename" },
				{ "<leader>s", group = "[S]earch" },
				{ "<leader>t", group = "[T]oggle" },
			})
		end,
	},

	{
		"tadaa/vimade",
		event = "VeryLazy",
		opts = {
			recipe = { "default", { animate = false } },
			fadelevel = 0.6,
		},
	},

	{
		"MeanderingProgrammer/render-markdown.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		---@module 'render-markdown'
		---@type render.md.UserConfig
		opts = {
			heading = {
				enabled = false,
				-- 見出しの左側に表示される記号（#）の扱い
				-- 'overlay' は # をアイコンで隠し、'inline' は # をそのまま表示
				position = "overlay",
				-- 見出しの各レベルに使うアイコン（お好みで変更可能）
				icons = { "h1. ", "h2. ", "h3. ", "h4. ", "h5. ", "h6. " },
				width = "block",
				left_pad = 0,
				right_pad = 4,
				-- 背景色は消すが、文字の色（Foreground）を維持するための設定
				foregrounds = {
					"RenderMarkdownH1",
					"RenderMarkdownH2",
					"RenderMarkdownH3",
					"RenderMarkdownH4",
					"RenderMarkdownH5",
					"RenderMarkdownH6",
				},
			},
			bullet = {
				enabled = false,
			},
		},
	},

	{
		"folke/todo-comments.nvim",
		event = "VimEnter",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = { signs = false },
	},
}
