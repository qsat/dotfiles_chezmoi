-- JS / TS の診断は LSP の eslint が担当するので、ここには書かない。
return {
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
}
