-- disable netrw for nvim-tree
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Packages
vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter.git" },
	{ src = "https://github.com/nvim-mini/mini.pick.git" },
	{ src = "https://github.com/neovim/nvim-lspconfig.git" },
	{ src = "https://github.com/mason-org/mason.nvim.git" },
	{ src = "https://github.com/mason-org/mason-lspconfig.nvim.git" },
	{ src = "https://github.com/stevearc/conform.nvim.git" },
	{ src = "https://github.com/folke/tokyonight.nvim.git" },
	{ src = "https://github.com/nvim-tree/nvim-tree.lua.git" },
})

-- Editor Settings
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.encoding = "UTF-8"

-- Visual Settings
vim.opt.termguicolors = true
vim.cmd.colorscheme("tokyonight")
vim.opt.signcolumn = "yes"
vim.opt.winborder = "rounded"
vim.opt.showmode = false
vim.opt.winblend = 0 -- Floating window transparency
vim.opt.pumheight = 10
vim.opt.pumborder = "shadow"
vim.opt.colorcolumn = "100"
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
vim.api.nvim_set_hl(0, "FloatBorder", { bg = "none" })
vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })

-- Behavior Settings
vim.opt.mouse = "a"
vim.opt.clipboard:append("unnamedplus")
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99
vim.opt.splitbelow = true
vim.opt.splitright = true

-- General Keymaps
vim.keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode" })
vim.keymap.set("n", "<leader>rc", ":e $MYVIMRC<CR>", { desc = "Edit config" })
vim.keymap.set("n", "<leader>rl", ":so $MYVIMRC<CR>", { desc = "Reloadlconfig" })

-- Navigation Keymaps & Settings
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
vim.keymap.set("n", "<C-j>", "<C-w>h", { desc = "Move to bottom window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
vim.keymap.set("n", "<leader>bd", ":bnext | bdelete #<CR>", { desc = "Close current buffer" })
vim.keymap.set("n", "<leader>ba", ":%bd<CR>", { desc = "Close current buffer" })
vim.keymap.set("n", "<leader>bn", ":bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", ":bprevious<CR>", { desc = "Previous buffer" })
require("mini.pick").setup()
vim.keymap.set("n", "<leader>ff", ":Pick files<CR>", { desc = "Mini.pick Find Files" })
vim.keymap.set("n", "<leader>fb", ":Pick buffers<CR>", { desc = "Mini.pick Find Buffers" })
vim.keymap.set("n", "<leader>fg", ":Pick grep_live<CR>", { desc = "Mini.pick Find Live Grep" })

vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, { desc = "Go to definition" })

-- Splitting / Resizing Keymaps & Settings
vim.keymap.set("n", "<leader>sh", ":vsplit<CR>", { desc = "Split window vertically" })
vim.keymap.set("n", "<leader>sv", ":split<CR>", { desc = "Split window horizontally" })
vim.keymap.set("n", "<C-Up>", ":resize +2<CR>", { desc = "Increase window height" })
vim.keymap.set("n", "<C-Down>", ":resize -2<CR>", { desc = "Decrease window height" })
vim.keymap.set("n", "<C-Left>", ":vertical resize -2<CR>", { desc = "Decrease window width" })
vim.keymap.set("n", "<C-Right>", ":vertical resize +2<CR>", { desc = "Increase window width" })

-- LSP
require("mason").setup()
require("mason-lspconfig").setup({
	ensure_installed = {
		"lua_ls",
		"vtsls",
		"basedpyright",
		"ruff",
		"beancount",
	},
})

local mason_registry = require("mason-registry")
mason_registry.refresh(function()
	local ensure_installed = { "prettier", "stylua", "mbake", "shfmt" }
	for _, name in ipairs(ensure_installed) do
		local ok, pkg = pcall(mason_registry.get_package, name)
		if ok and not pkg:is_installed() then
			pkg:install()
		end
	end
end)

vim.keymap.set("n", "<leader>gl", vim.diagnostic.open_float)

-- Autocompletion
vim.opt.autocomplete = true
vim.opt.complete:append("o")
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("my.lsp", {}),
	callback = function(ev)
		local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
		-- Enable auto-completion. Note: Use CTRL-Y to select an item. |complete_CTRL-Y|
		if client:supports_method("textDocument/completion") then
			-- Optional: trigger autocompletion on EVERY keypress. May be slow!
			-- local chars = {}; for i = 32, 126 do table.insert(chars, string.char(i)) end
			-- client.server_capabilities.completionProvider.triggerCharacters = chars
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end

		if client:supports_method("textDocument/rename") then
			vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, {
				buffer = ev.buf,
				desc = "Rename current symbol",
			})
		end
	end,
})

vim.keymap.set("i", "<Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-n>"
	end
	return "<Tab>"
end, { expr = true })

vim.keymap.set("i", "<S-Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-p>"
	end
	return "<S-Tab>"
end, { expr = true })

vim.keymap.set("i", "<CR>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-y>"
	end
	return "<CR>"
end, { expr = true })

-- Formatters
local conform = require("conform")
conform.setup({
	formatters_by_ft = {
		lua = { "stylua" },
		javascript = { "prettierd" },
		typescript = { "prettierd" },
		json = { "prettierd" },
		css = { "prettierd" },
		html = { "prettierd" },
		markdown = { "prettierd" },
		python = { "ruff_format" },
		make = { "bake" },
	},
})

vim.keymap.set("n", "<leader>lf", function()
	conform.format({
		async = true,
		lsp_format = "fallback",
	})
end)

-- Treesitter
local treesitter = require("nvim-treesitter")
treesitter.install({ "javascript", "typescript", "lua", "python", "json" })
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "<filetype>" },
	callback = function()
		vim.treesitter.start()
	end,
})

-- nvim-tree
local nvim_tree = require("nvim-tree")
nvim_tree.setup({
	filters = { dotfiles = true },
})

vim.keymap.set("n", "<leader>ef", ":NvimTreeFocus<CR>", { desc = "Focus file tree explorer" })
vim.keymap.set("n", "<leader>ee", ":NvimTreeToggle<CR>", { desc = "Toggle file tree explorer" })
