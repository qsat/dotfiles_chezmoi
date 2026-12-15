-- Quint の LSP。サーバーは npm の @informalsystems/quint-language-server。

---@type vim.lsp.Config
return {
	cmd = { "quint-language-server", "--stdio" },
	filetypes = { "quint" },
	root_markers = { ".git" },
}
