-- nvim-treesitter は main ブランチ。旧 master の `ensure_installed` / `highlight` /
-- `auto_install` を opts に渡しても黙って無視されるため、main の作法で書く。
--   - パーサは require("nvim-treesitter").install(...) で入れる
--   - ハイライトは FileType で vim.treesitter.start() を自分で呼ぶ
--   - インデントは indentexpr を自分で設定する
return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		ts.setup({})

		local ensure_installed = {
			"bash",
			"c",
			"css",
			"diff",
			"embedded_template", -- ERB
			"go",
			"gomod",
			"gosum",
			"gowork",
			"html",
			"java",
			"javascript",
			"json",
			"lua",
			"luadoc",
			"markdown",
			"markdown_inline",
			"pug",
			"query",
			"ruby",
			"scss",
			"sql",
			"typescript",
			"vim",
			"vimdoc",
			"yaml",
		}
		-- 未インストールのものだけ入れる（起動のたびに走らせない）
		local missing = vim.tbl_filter(function(lang)
			return not vim.tbl_contains(ts.get_installed(), lang)
		end, ensure_installed)
		if #missing > 0 then
			ts.install(missing)
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("custom-treesitter", { clear = true }),
			callback = function(ev)
				local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
				if not lang then
					return
				end
				-- パーサ未インストールなら何もしない（従来の syntax にそのまま任せる）
				if not pcall(vim.treesitter.start, ev.buf, lang) then
					return
				end
				if lang == "ruby" then
					-- Ruby は treesitter のインデントが崩れやすいので、標準の indent（syntax に依存）を使う
					vim.bo[ev.buf].syntax = "on"
					return
				end
				vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})
	end,
}
