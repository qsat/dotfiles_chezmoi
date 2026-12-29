-- 整形は conform、診断は nvim-lint。JS / TS の診断だけは LSP の eslint（lsp.lua）が担当する。
return {
	{
		"stevearc/conform.nvim",
		lazy = true,
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = "",
				desc = "[F]ormat buffer",
			},
		},
		opts = {
			notify_on_error = false,
			format_on_save = function(bufnr)
				local disable_filetypes = { c = true, cpp = true }
				return {
					timeout_ms = 3000,
					lsp_format = disable_filetypes[vim.bo[bufnr].filetype] and "never" or "fallback",
				}
			end,
			formatters_by_ft = {
				lua = { "stylua" },
				yaml = { "yamlfmt" },
				xml = { "xmlformatter" },
				html = { "prettierd" },
				json = { "prettierd" },
				javascript = { "eslint_d", "prettierd", stop_after_first = false },
				typescript = { "eslint_d", "prettierd", stop_after_first = false },
				javascriptreact = { "eslint_d", "prettierd", stop_after_first = false },
				typescriptreact = { "eslint_d", "prettierd", stop_after_first = false },
			},
		},
	},

	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = {
				json = { "jsonlint" },
				dockerfile = { "hadolint" },
				sh = { "shellcheck" },
				sql = { "sqlfluff" },
				yaml = { "yamllint" },
			}

			-- 未インストールの linter は黙って飛ばす（開くたびに ENOENT を出さない）
			local function is_installed(linter)
				local cmd = type(linter.cmd) == "function" and linter.cmd() or linter.cmd
				return vim.fn.executable(cmd) == 1
			end

			vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("lint", { clear = true }),
				callback = function()
					lint.try_lint(nil, { filter = is_installed })
				end,
			})
		end,
	},
}
