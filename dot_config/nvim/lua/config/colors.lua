vim.cmd.colorscheme("iceberg")

local function link(links)
	for from, to in pairs(links) do
		vim.api.nvim_set_hl(0, from, { link = to })
	end
end

local function set(hls)
	for group, value in pairs(hls) do
		vim.api.nvim_set_hl(0, group, value)
	end
end

local c = { fg = "#888888", bg = "#202020" }

link({
	SnacksDashboardDesc = "Yellow",
	SnacksDashboardDir = "Grey",
	SnacksDashboardFile = "Blue",
	SnacksDashboardHeader = "Blue",
	SnacksDashboardIcon = "Blue",
	SnacksDashboardKey = "Green",
	SnacksDashboardTitle = "RedItalic",
	SnacksPicker = "Normal",
	SnacksPickerBorder = "Grey",
	SnacksPickerTitle = "Title",
	SnacksPickerFooter = "SnacksPickerTitle",
	SnacksPickerTotals = "Grey",
	SnacksPickerSelected = "Blue",
	SnacksPickerInputCursorLine = "Normal",
	SnacksPickerListCursorLine = "CursorLine",
	SnacksPickerToggle = "Yellow",
	SnacksPickerDir = "Comment",
	SnacksPickerBufFlags = "Blue",
	SnacksPickerGitStatus = "Special",
	SnacksPickerKeymapRhs = "Normal",
})

set({
	TabLine = { fg = "#707070", bg = "#202020" },
	TabLineSel = { fg = "#cccccc", bg = "#202020" },
	TabLineFill = { fg = "NONE", bg = "#202020" },

	StatusLine = { fg = "#cccccc", bg = "#202020" },
	StatusLineNC = { fg = "#505050", bg = "#202020" },
	StatusLineFill = { fg = "#707070", bg = "#202020" },

	SignColumn = { fg = "#707070", bg = "#202020" },

	VertSplit = { fg = "#1c1c1c", bg = "#1c1c1c" },
	WinSeparator = { fg = "#1c1c1c", bg = "#1c1c1c" },
	ModeMsg = { fg = "#1c1c1c", bg = "#1c1c1c" },

	NoiceCmdlinePopupBorder = { bg = c.bg, fg = c.fg },
	NoiceCmdlineIcon = { bg = c.bg, fg = c.fg },
	NoiceCmdlineIconSearch = { bg = c.bg, fg = c.fg },
	NoiceCmdline = { fg = c.fg },
	NoiceCmdlinePopupBorderSearch = { fg = c.fg },
	NoiceConfirmBorder = { fg = c.fg },
	NoiceMini = { fg = c.fg, blend = 0 },
})
