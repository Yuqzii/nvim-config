require("julianbl.config.remap")
require("julianbl.config.lazy")

vim.o.number = true
vim.o.relativenumber = true
vim.o.guicursor = "n-v-i-c:block-Cursor" -- Always use block cursor

local tab = 4
vim.o.tabstop = tab
vim.o.softtabstop = tab
vim.o.shiftwidth = tab
vim.o.smartindent = true

vim.o.splitright = true

vim.o.wrap = false

vim.o.swapfile = false
vim.o.backup = false
vim.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.o.undofile = true

vim.o.hlsearch = false
vim.o.incsearch = true

vim.o.termguicolors = true

vim.o.signcolumn = "yes"
vim.o.scrolloff = 8

vim.o.updatetime = 50

local colcolumn = 100
vim.o.colorcolumn = "" .. colcolumn
-- Gruvbox colorcolumn
vim.cmd("hi ColorColumn ctermbg=235 guibg=#3c3836")
-- Catppuccin colorcolumn
--vim.cmd("hi ColorColumn ctermbg=235 guibg=#494d64")
vim.cmd("autocmd WinLeave * set colorcolumn=0")
vim.cmd("autocmd WinEnter * set colorcolumn=" .. colcolumn)

vim.o.mouse = ""

vim.api.nvim_create_augroup("AutoFormat", {})
vim.api.nvim_create_autocmd(
	"BufWritePre",
	{
		pattern = "*.go",
		group = "AutoFormat",
		callback = function(ev)
			local lines = vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false)
			local result = vim.system(
				{ "gofmt", "-s" },
				{ stdin = table.concat(lines, "\n") .. "\n" }
			):wait()
			if result.code ~= 0 then
				return
			end
			local formatted = vim.split((result.stdout:gsub("\n$", "")), "\n")
			if not vim.deep_equal(lines, formatted) then
				local save = vim.fn.winsaveview()
				vim.api.nvim_buf_set_lines(ev.buf, 0, -1, false, formatted)
				vim.fn.winrestview(save)
			end
		end,
	}
)
vim.api.nvim_create_autocmd(
	"BufWritePre",
	{
		group = "AutoFormat",
		callback = function()
			local save = vim.fn.winsaveview()
			vim.cmd("silent lua vim.lsp.buf.format()")
			vim.fn.winrestview(save)
		end,
	}
)

vim.cmd [[
	highlight Normal guibg=none
	highlight NonText guibg=none
	highlight Normal ctermbg=none
	highlight NonText ctermbg=none
]]

vim.filetype.add({
	pattern = {
		[".*%.hpp%.jinja"] = "cpp.jinja",
		[".*%.cpp%.jinja"] = "cpp.jinja",
	},
})
