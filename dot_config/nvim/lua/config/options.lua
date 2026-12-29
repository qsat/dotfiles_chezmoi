local options = {
	fileencoding = "utf-8",
	shell = "zsh",
	autochdir = true,
	breakindent = true,
	clipboard = "unnamedplus",
	cmdheight = 0,
	completeopt = { "menuone", "noselect" },
	ignorecase = true,
	pumheight = 10,
	showmode = false,
	smartcase = true,
	smartindent = true,
	swapfile = false,
	termguicolors = true,
	timeoutlen = 300,
	updatetime = 300,
	writebackup = false,
	backupskip = { "/tmp/*", "/private/tmp/*" },
	expandtab = true,
	shiftwidth = 2,
	tabstop = 2,
	softtabstop = 2,
	cursorline = true,
	numberwidth = 1,
	signcolumn = "yes",
	wildoptions = "pum",
	pumblend = 5,
	scrolloff = 8,
	inccommand = "split",
	sidescrolloff = 8,
	splitbelow = true, -- オンのとき、ウィンドウを横分割すると新しいウィンドウはカレントウィンドウの下に開かれる
	splitright = true, -- オのとき、ウィンドウを縦分割すると新しいウィンドウはカレントウィンドウの右に開かれる
	list = true,
	listchars = { tab = "--", trail = "-", nbsp = "+" },
	fillchars = { vert = " " },
}

vim.opt.shortmess:append("c")

for k, v in pairs(options) do
	vim.opt[k] = v
end

vim.cmd([[
  set whichwrap+=<,>,[,],h,l
  set iskeyword+=-
  autocmd QuickFixCmdPost *grep* cwindow
  let g:loaded_netrw = 1
  let g:loaded_netrwPlugin = 1
]])

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})
