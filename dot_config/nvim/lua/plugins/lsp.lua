return {
	{
		"neovim/nvim-lspconfig",
		lazy = false, -- keys を書くと遅延読み込みになるため、起動時読み込みを明示する
		keys = {
			{
				"cj",
				mode = "n",
				noremap = true,
				desc = "LSP: Next diagnostic",
				"<cmd>lua vim.diagnostic.goto_next()<CR>",
			},
			{
				"ck",
				mode = "n",
				noremap = true,
				desc = "LSP: Prev diagnostic",
				"<cmd>lua vim.diagnostic.goto_prev()<CR>",
			},
			{
				"ge",
				mode = "n",
				noremap = true,
				desc = "LSP: Show diagnostic",
				"<cmd>lua vim.diagnostic.open_float()<CR>",
			},
			{
				"gD",
				mode = "n",
				noremap = true,
				desc = "LSP: Go declaration",
				"<cmd>lua vim.lsp.buf.declaration()<CR>",
			},
			{ "<leader>rn", mode = "n", noremap = true, desc = "LSP: Rename", "<cmd>lua vim.lsp.buf.rename()<CR>" },
			{
				"<leader>ca",
				mode = "n",
				noremap = true,
				desc = "LSP: Code Action",
				"<cmd>lua vim.lsp.buf.code_action()<CR>",
			},
			{
				"gd",
				mode = "n",
				noremap = true,
				desc = "LSP: Go Definition",
				"<cmd>lua require('snacks').picker.lsp_definitions()<CR>",
			},
			{
				"gr",
				mode = "n",
				noremap = true,
				desc = "LSP: Show Reference",
				"<cmd>lua require('snacks').picker.lsp_references()<CR>",
			},
		},
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			{
				"folke/lazydev.nvim",
				ft = "lua",
				opts = {
					library = {
						-- Load luvit types when the `vim.uv` word is found
						{ path = "luvit-meta/library", words = { "vim%.uv" } },
					},
				},
			},
			{ "Bilal2453/luvit-meta", lazy = true },
		},
		config = function()
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
				callback = function(event)
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
						local highlight_augroup =
							vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
						vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
							buffer = event.buf,
							group = highlight_augroup,
							callback = vim.lsp.buf.document_highlight,
						})

						vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
							buffer = event.buf,
							group = highlight_augroup,
							callback = vim.lsp.buf.clear_references,
						})

						vim.api.nvim_create_autocmd("LspDetach", {
							group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
							callback = function(event2)
								vim.lsp.buf.clear_references()
								vim.api.nvim_clear_autocmds({
									group = "kickstart-lsp-highlight",
									buffer = event2.buf,
								})
							end,
						})
					end
				end,
			})

			local capabilities = vim.lsp.protocol.make_client_capabilities()
			capabilities = vim.tbl_deep_extend("force", capabilities, require("cmp_nvim_lsp").default_capabilities())

			-- サーバーごとの上書き設定。既定の cmd / filetypes / root 判定は
			-- nvim-lspconfig と runtimepath の `lsp/<name>.lua` が持っている。
			--
			-- tsc: TypeScript 7 の `tsc --lsp`。lspconfig の既定が node_modules/.bin と
			-- PATH からバイナリを探し、monorepo のルート判定まで面倒を見るので上書きしない。
			-- leanls: 定義の実体は lsp/leanls.lua。
			local servers = {
				tsc = {},
				leanls = {},
				lua_ls = {
					settings = { Lua = { completion = { callSnippet = "Replace" } } },
				},
				eslint = {
					settings = {
						codeAction = {
							disableRuleComment = { enable = true, location = "separateLine" },
							showDocumentation = { enable = true },
						},
					},
				},
			}

			require("mason").setup()
			require("mason-lspconfig").setup({
				ensure_installed = { "lua_ls", "eslint" },
			})

			-- capabilities は全サーバー共通なので `*` に一度だけ載せる
			vim.lsp.config("*", { capabilities = capabilities })

			-- `vim.lsp.enable` の第2引数は有効/無効の bool であって config ではない。
			-- 設定は `vim.lsp.config` で登録してから enable する、の2段階で書く。
			for server_name, server_config in pairs(servers) do
				vim.lsp.config(server_name, server_config)
				vim.lsp.enable(server_name)
			end
		end,
	},
}
