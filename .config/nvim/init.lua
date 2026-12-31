-- [[ Options ]]

-- Leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Appearance
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.wrap = false

-- Indentation
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

-- Whitespace display
vim.opt.list = true
vim.opt.listchars:append({ tab = "» ", trail = "·", nbsp = "␣" })

-- Scrolling: keep context around the cursor
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-- Search and substitution preview
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = "split"

-- Window splits: open right and below
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Persistent undo
vim.opt.undofile = true

-- System clipboard
vim.opt.clipboard = "unnamedplus"

-- [[ Keymaps & autocommands ]]

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight on yank",
	callback = function()
		vim.highlight.on_yank({
			higroup = "IncSearch",
			timeout = 200,
		})
	end,
})

-- Move selected lines
vim.keymap.set("x", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("x", "K", ":m '<-2<CR>gv=gv")

-- New empty buffer
vim.keymap.set("n", "<leader>fn", "<cmd>enew<CR>", { desc = "New file" })

-- [[ Plugins: build hooks ]]

-- Run a plugin's build step after vim.pack installs or updates it.
-- Stays above the first vim.pack.add() so it also runs on a fresh install.
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind

		-- telescope-fzf-native: compile the native sorter with make
		if name == "telescope-fzf-native.nvim" and (kind == "install" or kind == "update") then
			vim.system({ "make" }, { cwd = ev.data.path }):wait()
		end

		-- nvim-treesitter: parsers must be updated whenever the plugin is
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

-- [[ Plugins: theme ]]

-- Catppuccin: editor color theme
vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })
require("catppuccin").setup({
	flavour = "macchiato", -- latte, frappe, macchiato, mocha
	transparent_background = true,
})
vim.cmd.colorscheme("catppuccin-nvim")

-- [[ Plugins: search & file navigation ]]

-- Telescope: search files, text, buffers and help
vim.pack.add({
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/nvim-telescope/telescope-fzf-native.nvim",
})
require("telescope").setup({
	pickers = {
		find_files = {
			find_command = { "rg", "--files", "--hidden", "--glob", "!**/.git/*" },
		},
	},
})
require("telescope").load_extension("fzf")
local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
vim.keymap.set("n", "<leader>fg", builtin.git_files, { desc = "Telescope find git files" })
vim.keymap.set("n", "<leader>sg", builtin.live_grep, { desc = "Telescope live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })
vim.keymap.set("n", "<leader>sd", builtin.diagnostics, { desc = "Telescope diagnostics" })
vim.keymap.set("n", "<leader>ss", builtin.lsp_document_symbols, { desc = "Telescope goto symbol" })
vim.keymap.set("n", "<leader>gs", builtin.git_status, { desc = "Telescope git status" })
vim.keymap.set("n", "<leader>gl", builtin.git_commits, { desc = "Telescope git log" })

-- Grug Far: project-wide search and replace (also prefill from visual selection)
vim.pack.add({ "https://github.com/MagicDuck/grug-far.nvim" })
require("grug-far").setup({})
vim.keymap.set("n", "<leader>sr", "<cmd>GrugFar<CR>", { desc = "Search and replace" })
vim.keymap.set("x", "<leader>sr", ":GrugFar<CR>", { desc = "Search and replace selection" })

-- Oil: file explorer
vim.pack.add({ "https://github.com/stevearc/oil.nvim" })
require("oil").setup({
	keymaps = {
		-- Free Ctrl-h/l for vim-tmux-navigator
		["<C-h>"] = false,
		["<C-l>"] = false,
	},
	view_options = {
		-- Show files and directories that start with "."
		show_hidden = true,
		-- This function
	},
	watch_for_changes = true,
})
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

-- [[ Plugins: Git ]]

-- Gitsigns: Git change markers, hunk actions and blame
vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })
require("gitsigns").setup({
	signs = {
		add = { text = "┃" },
		change = { text = "┃" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
		untracked = { text = "┆" },
	},
	current_line_blame = true, -- Toggle with `:Gitsigns toggle_current_line_blame`
	current_line_blame_opts = {
		virt_text = true,
		virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
		delay = 1000,
		ignore_whitespace = false,
		virt_text_priority = 100,
		use_focus = true,
	},
	current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
	on_attach = function(bufnr)
		local gitsigns = require("gitsigns")

		local function map(mode, l, r, opts)
			opts = opts or {}
			opts.buffer = bufnr
			vim.keymap.set(mode, l, r, opts)
		end

		-- Navigation
		map("n", "]c", function()
			if vim.wo.diff then
				vim.cmd.normal({ "]c", bang = true })
			else
				gitsigns.nav_hunk("next")
			end
		end)

		map("n", "[c", function()
			if vim.wo.diff then
				vim.cmd.normal({ "[c", bang = true })
			else
				gitsigns.nav_hunk("prev")
			end
		end)

		-- Actions
		map("n", "<leader>hs", gitsigns.stage_hunk)
		map("n", "<leader>hr", gitsigns.reset_hunk)

		map("v", "<leader>hs", function()
			gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end)

		map("v", "<leader>hr", function()
			gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end)

		map("n", "<leader>hS", gitsigns.stage_buffer)
		map("n", "<leader>hR", gitsigns.reset_buffer)
		map("n", "<leader>hp", gitsigns.preview_hunk)
		map("n", "<leader>hi", gitsigns.preview_hunk_inline)

		map("n", "<leader>hb", function()
			gitsigns.blame_line({ full = true })
		end)

		map("n", "<leader>hd", gitsigns.diffthis)

		map("n", "<leader>hD", function()
			gitsigns.diffthis("~")
		end)

		map("n", "<leader>hQ", function()
			gitsigns.setqflist("all")
		end)
		map("n", "<leader>hq", gitsigns.setqflist)

		-- Toggles
		map("n", "<leader>tb", gitsigns.toggle_current_line_blame)
		map("n", "<leader>tw", gitsigns.toggle_word_diff)

		-- Text object
		map({ "o", "x" }, "ih", gitsigns.select_hunk)
	end,
})

-- [[ Plugins: syntax & context ]]

-- Treesitter: install syntax parsers and enable highlighting
vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })
require("nvim-treesitter").install({
	"rust",
	"java",
	"javascript",
	"go",
	"typescript",
	"tsx",
	"html",
	"css",
	"json",
	"yaml",
	"toml",
})
vim.api.nvim_create_autocmd("FileType", {
	pattern = {
		"go",
		"rust",
		"java",
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"html",
		"css",
		"json",
		"yaml",
		"toml",
	},
	callback = function()
		vim.treesitter.start()
	end,
})
vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter-context" })
require("treesitter-context").setup({
	enable = true, -- Enable this plugin (Can be enabled/disabled later via commands)
	multiwindow = false, -- Enable multiwindow support.
	max_lines = 0, -- How many lines the window should span. Values <= 0 mean no limit.
	min_window_height = 0, -- Minimum editor window height to enable context. Values <= 0 mean no limit.
	line_numbers = true,
	multiline_threshold = 20, -- Maximum number of lines to show for a single context
	trim_scope = "outer", -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
	mode = "cursor", -- Line used to calculate context. Choices: 'cursor', 'topline'
	-- Separator between context and content. Should be a single character string, like '-'.
	-- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
	separator = nil,
	zindex = 20, -- The Z-index of the context window
	on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
})

-- [[ Plugins: LSP & diagnostics ]]

-- LSPConfig: language server configurations
vim.pack.add({ { src = "https://github.com/neovim/nvim-lspconfig" } })
-- Other LSP keymaps use Neovim defaults: grr, gri, grt, grn, gra, gO, K
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Goto Definition" })
vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Goto Declaration" })
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Code Diagnostics" })

-- Diagnostics: show messages at the end of the line
vim.diagnostic.config({ virtual_text = true })

-- Mason: install and manage language servers and developer tools
vim.pack.add({ "https://github.com/mason-org/mason.nvim" })
require("mason").setup()
vim.keymap.set("n", "<leader>cm", "<cmd>Mason<CR>", { desc = "Mason" })

local servers = {
	lua_ls = {
		settings = {
			Lua = {
				runtime = { version = "LuaJIT" },
				workspace = {
					checkThirdParty = false,
					library = { vim.env.VIMRUNTIME },
				},
			},
		},
	},
	gopls = {
		settings = {
			gopls = {
				staticcheck = true,
			},
		},
	},
	rust_analyzer = {
		settings = {
			["rust-analyzer"] = {
				check = { command = "clippy" },
			},
		},
	},
	vtsls = {},
	eslint = {},
	html = {},
	cssls = {},
	jsonls = {},
	yamlls = {},
	taplo = {},
	jdtls = { cmd_env = { JAVA_HOME = vim.fn.expand("~/.local/share/mise/installs/java/temurin-25") } },
}
for name, opts in pairs(servers) do
	vim.lsp.config(name, opts)
	vim.lsp.enable(name)
end

-- Mason LSPConfig: auto-install the servers above
vim.pack.add({ "https://github.com/mason-org/mason-lspconfig.nvim" })
require("mason-lspconfig").setup({
	ensure_installed = vim.tbl_keys(servers),
	automatic_enable = false, -- already enabled above
})

-- [[ Plugins: formatting ]]

-- Conform: manual formatting with <leader>cf, using LSP as a fallback
vim.pack.add({ "https://github.com/stevearc/conform.nvim" })
require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		go = { "goimports" },
		rust = { "rustfmt" },
		json = { "jq" },
		javascript = { "prettierd" },
		javascriptreact = { "prettierd" },
		typescript = { "prettierd" },
		typescriptreact = { "prettierd" },
		css = { "prettierd" },
		html = { "prettierd" },
		yaml = { "prettierd" },
	},
	default_format_opts = { lsp_format = "fallback" },
})
vim.keymap.set("n", "<leader>cf", function()
	require("conform").format({ async = true })
end, { desc = "Format buffer" })

-- [[ Plugins: completion & snippets ]]

-- Blink: completion menu
vim.pack.add({
	"https://github.com/rafamadriz/friendly-snippets",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
})
require("blink.cmp").setup({
	keymap = { preset = "default" },
	appearance = {
		nerd_font_variant = "mono",
	},
	completion = {
		documentation = { auto_show = false },
	},
	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
	},
	fuzzy = { implementation = "prefer_rust_with_warning" },
})

-- Copilot: inline AI suggestions (authenticate with :Copilot setup)
vim.pack.add({
	{ src = "https://github.com/github/copilot.vim", version = "release" },
})

-- [[ Plugins: editing ]]

-- Surround: add, delete and change surrounding brackets, quotes and tags
vim.pack.add({
	{ src = "https://github.com/kylechui/nvim-surround", version = vim.version.range("4.x") },
})
require("nvim-surround").setup({})

-- Autopairs: automatically close brackets and quotes while typing
vim.pack.add({ "https://github.com/windwp/nvim-autopairs" })
require("nvim-autopairs").setup({})

-- Autotag: automatically close and rename HTML/JSX/TSX tag pairs
vim.pack.add({ "https://github.com/windwp/nvim-ts-autotag" })
require("nvim-ts-autotag").setup({})

-- [[ Plugins: Markdown rendering ]]

-- Render Markdown: display formatted Markdown inside the editor
vim.pack.add({
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
})
require("render-markdown").setup({})

-- [[ Plugins: images, indent guides, LazyGit & word highlights ]]

-- Snacks: show images in image files and Markdown, indent guides in code,
-- LazyGit with <leader>gg, and highlight other uses of the word under the cursor.
-- Image formats other than PNG need ImageMagick.
vim.pack.add({ "https://github.com/folke/snacks.nvim" })
require("snacks").setup({
	image = { enabled = true },
	indent = { enabled = true },
	lazygit = { enabled = true },
	words = { enabled = true },
})
vim.keymap.set("n", "<leader>gg", function()
	Snacks.lazygit()
end, { desc = "Open LazyGit" })

-- tuicr: pick uncommitted changes, commits or a pull request to review with <leader>gr
vim.keymap.set("n", "<leader>gr", function()
	Snacks.terminal.open({ "tuicr" })
end, { desc = "Review with tuicr" })

-- [[ Plugins: statusline ]]

-- Lualine: statusline
vim.pack.add({
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/nvim-lualine/lualine.nvim",
})
require("lualine").setup()

-- [[ Plugins: tmux navigation ]]

-- Vim Tmux Navigator: Ctrl-h/j/k/l to move between nvim splits and tmux panes
vim.pack.add({ "https://github.com/christoomey/vim-tmux-navigator" })

-- Obsession: :Obsess starts recording a project's Session.vim and keeps it current,
-- so tmux-resurrect can reopen Neovim with the same buffers and splits
vim.pack.add({ "https://github.com/tpope/vim-obsession" })
