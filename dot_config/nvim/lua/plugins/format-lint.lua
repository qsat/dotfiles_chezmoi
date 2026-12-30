-- 整形は conform、診断は nvim-lint。JS / TS の診断だけは LSP の eslint / biome（lsp.lua）が担当する。

-- biome.json があるプロジェクトでは Biome だけ、なければ指定の formatter を使う
local function biome_or(...)
	local formatters = { ... }
	return function(bufnr)
		if vim.fs.root(bufnr, { "biome.json", "biome.jsonc", ".biome.json", ".biome.jsonc" }) then
			return { "biome-check" }
		end
		return formatters
	end
end

-- archspec: ArchUnit のように、レイヤー間の依存ルールを検査する Ruby 用ツール
local archspec = {
	cmd = "bundle",
	args = { "exec", "archspec", "check", "--format", "json" },
	stdin = false,
	stream = "both",
	ignore_exitcode = true,
	parser = function(output, bufnr)
		local ok, result = pcall(vim.json.decode, output:match("\n?({.*})") or "")
		if not ok then
			-- Archspec.rb の書き間違いや gem の未導入に気づけるよう、先頭行に出す
			return { { lnum = 0, col = 0, source = "archspec", message = vim.trim(output) } }
		end
		local file = vim.api.nvim_buf_get_name(bufnr)
		local diagnostics = {}
		for _, v in ipairs(result.violations) do
			if vim.endswith(file, "/" .. v.path) then
				table.insert(diagnostics, {
					lnum = v.line - 1,
					col = v.column - 1,
					end_lnum = v.end_line - 1,
					end_col = v.end_column - 1,
					severity = vim.diagnostic.severity.WARN,
					source = "archspec",
					code = v.rule,
					message = v.message .. " (" .. v.evidence .. ")",
				})
			end
		end
		return diagnostics
	end,
}

return {
	-- conform と nvim-lint が使うツールを mason で入れる（未導入だと何もせずに飛ばすため）。
	-- jsonlint / prettierd / eslint_d は Node、sqlfluff / yamllint / xmlformatter は Python、
	-- goimports / yamlfmt は Go が必要
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "williamboman/mason.nvim" },
		opts = {
			ensure_installed = {
				-- formatter
				"eslint_d",
				"goimports",
				"prettierd",
				"stylua",
				"xmlformatter",
				"yamlfmt",
				-- linter
				"hadolint",
				"jsonlint",
				"shellcheck",
				"sqlfluff",
				"yamllint",
			},
		},
	},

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
				-- java は jdtls（Eclipse 形式）でファイル全体が書き換わるので、保存時は整形しない
				local disable_filetypes = { c = true, cpp = true, java = true }
				return {
					timeout_ms = 3000,
					lsp_format = disable_filetypes[vim.bo[bufnr].filetype] and "never" or "fallback",
				}
			end,
			formatters_by_ft = {
				go = { "goimports" }, -- import の追加・削除と gofmt 相当の整形
				lua = { "stylua" },
				yaml = { "yamlfmt" },
				xml = { "xmlformatter" },
				html = { "prettierd" },
				json = biome_or("prettierd"),
				javascript = biome_or("eslint_d", "prettierd"),
				typescript = biome_or("eslint_d", "prettierd"),
				javascriptreact = biome_or("eslint_d", "prettierd"),
				typescriptreact = biome_or("eslint_d", "prettierd"),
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

			-- Archspec.rb があるプロジェクトだけ。保存済みのファイルを読むので、開いたときと保存時に限る
			lint.linters.archspec = archspec
			vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
				group = "lint",
				pattern = "*.rb",
				callback = function(ev)
					local root = vim.fs.root(ev.buf, "Archspec.rb")
					if root then
						lint.try_lint("archspec", { cwd = root })
					end
				end,
			})
		end,
	},
}
