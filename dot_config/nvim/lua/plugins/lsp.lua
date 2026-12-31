-- 有効にするサーバー。既定の cmd / filetypes / root 判定は nvim-lspconfig が持つ。
--   tsc    … TypeScript 7 の `tsc --lsp`。node_modules/.bin → PATH の順に探される
--   eslint … JS / TS の診断（整形は format-lint.lua の conform）
--   biome  … biome.json があるプロジェクトだけで起動。node_modules/.bin → PATH の順に探される
--   ruby_lsp … Ruby / Rails。プロジェクトの Ruby ごとに `gem install ruby-lsp` で入れる。
--              Rails アプリでは ruby-lsp-rails が自動で加わる（Gemfile への追記は不要）
--              rubocop が Gemfile にあれば、その診断と整形も ruby-lsp が行う
--   gopls … Go。mason が `go install` で入れるので Go 本体が必要（Brewfile の go）。
--           保存時の整形と import の整理は format-lint.lua の goimports が行う
--   quint … Quint。nvim-lspconfig に定義が無いので lsp/quint.lua に置く
-- Java は java.lua で別に扱う
local servers = { "tsc", "eslint", "biome", "lua_ls", "gopls", "quint" }
if vim.fn.executable("ruby-lsp") == 1 then
	table.insert(servers, "ruby_lsp")
end

local function jump(count)
	return function()
		vim.diagnostic.jump({
			count = count,
			on_jump = function(_, bufnr)
				vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
			end,
		})
	end
end

local function picker(name)
	return function()
		require("snacks").picker[name]()
	end
end

-- カーソルを止めている間、同じシンボルをハイライトする
local function setup_document_highlight()
	local method = "textDocument/documentHighlight"
	local attach = vim.api.nvim_create_augroup("lsp-attach", { clear = true })
	local highlight = vim.api.nvim_create_augroup("lsp-highlight", { clear = true })

	vim.api.nvim_create_autocmd("LspAttach", {
		group = attach,
		callback = function(ev)
			local client = vim.lsp.get_client_by_id(ev.data.client_id)
			if not client or not client:supports_method(method, ev.buf) then
				return
			end
			vim.api.nvim_clear_autocmds({ group = highlight, buffer = ev.buf })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				group = highlight,
				buffer = ev.buf,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				group = highlight,
				buffer = ev.buf,
				callback = vim.lsp.buf.clear_references,
			})
		end,
	})

	vim.api.nvim_create_autocmd("LspDetach", {
		group = attach,
		callback = function(ev)
			for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf, method = method })) do
				if client.id ~= ev.data.client_id then
					return -- ほかのサーバーがまだ担当している
				end
			end
			vim.lsp.util.buf_clear_references(ev.buf)
			vim.api.nvim_clear_autocmds({ group = highlight, buffer = ev.buf })
		end,
	})
end

return {
	{
		"neovim/nvim-lspconfig",
		lazy = false, -- keys を書くと遅延読み込みになるため、起動時読み込みを明示する
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/cmp-nvim-lsp",
		},
		keys = {
			{ "gd", picker("lsp_definitions"), desc = "LSP: Go Definition" },
			{ "gD", vim.lsp.buf.declaration, desc = "LSP: Go declaration" },
			{ "gr", picker("lsp_references"), desc = "LSP: Show Reference" },
			{ "<leader>rn", vim.lsp.buf.rename, desc = "LSP: Rename" },
			{ "<leader>ca", vim.lsp.buf.code_action, desc = "LSP: Code Action" },
			{ "cj", jump(1), desc = "LSP: Next diagnostic" },
			{ "ck", jump(-1), desc = "LSP: Prev diagnostic" },
			{ "ge", vim.diagnostic.open_float, desc = "LSP: Show diagnostic" },
		},
		config = function()
			setup_document_highlight()

			vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
			vim.lsp.config("lua_ls", {
				settings = { Lua = { completion = { callSnippet = "Replace" } } },
			})

			require("mason").setup()
			-- tsc と biome はプロジェクトのもの、ruby_lsp はプロジェクトの Ruby に合わせた gem を使うので mason では入れない
			require("mason-lspconfig").setup({
				ensure_installed = { "lua_ls", "eslint", "gopls" },
				automatic_enable = { exclude = { "jdtls" } }, -- java.lua の nvim-java が起動する
			})
			vim.lsp.enable(servers)
		end,
	},

	-- Neovim の設定を書くときだけ、lua_ls に Neovim API の型を教える
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {},
	},
}
