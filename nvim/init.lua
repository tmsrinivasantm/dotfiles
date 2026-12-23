do
	-- Enable faster startup by caching compiled Lua modules
	vim.loader.enable()
	-- local function make_transparent()
	-- 	local groups = { 'Normal', 'NormalNC', 'SignColumn',
	-- 		'StatusLine', 'StatusLineNC', 'EndOfBuffer' }
	-- 	for _, group in ipairs(groups) do
	-- 		vim.api.nvim_set_hl(0, group, { bg = 'NONE', ctermbg = 'NONE' })
	-- 	end
	-- end

	-- make_transparent()
	-- vim.api.nvim_create_autocmd('ColorScheme', {
	-- 	callback = make_transparent,
	-- })

	vim.opt.fillchars = { eob = " " }
	vim.opt.number = true
	vim.o.wrap = false
	vim.g.mapleader = ' '
	vim.g.maplocalleader = ' '
	vim.g.have_nerd_font = true
	vim.o.undofile = true
	vim.o.signcolumn = 'yes'
	vim.o.breakindent = true
	vim.o.confirm = true
	vim.o.ignorecase = true

	vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

	vim.keymap.set("v", "<", "<gv", { desc = "Outdent and reselect" })
	vim.keymap.set("v", ">", ">gv", { desc = "Outdent and reselect" })

	vim.keymap.set('n', 'c', '"_c', { noremap = true })
	vim.keymap.set('v', 'c', '"_c', { noremap = true })
	vim.keymap.set('n', 'C', '"_C', { noremap = true })

	vim.api.nvim_set_keymap('n', 's', '"_s', { noremap = true })
	vim.api.nvim_set_keymap('v', 's', '"_s', { noremap = true })
	vim.api.nvim_set_keymap('n', 'S', '"_S', { noremap = true })

	vim.api.nvim_set_keymap('n', 'x', '"_x', { noremap = true })
	vim.api.nvim_set_keymap('v', 'x', '"_x', { noremap = true })

	vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
	vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
	vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
	vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

	vim.keymap.set('n', '<leader>wx', '<C-w>x', { desc = 'Move focus to the upper window' })

	vim.o.splitright = true
	vim.o.splitbelow = true
	vim.keymap.set('n', '<leader>wv', '<cmd>vsplit"<CR>', { desc = 'Move focus to the upper window' })
	vim.keymap.set('n', '<leader>ws', '<cmd>split"<CR>', { desc = 'Move focus to the upper window' })
	vim.keymap.set('n', '<leader>wc', '<cmd>close"<CR>', { desc = 'Move focus to the upper window' })

	vim.keymap.set('n', '<leader>zi', '<cmd>tab split<CR>', { desc = 'Zoom in'})
	vim.keymap.set('n', '<leader>zo', '<cmd>tab close<CR>', { desc = 'Zoom out' })


	vim.keymap.set("n", "<leader>c", "<cmd>bp | bd #<CR>", { desc = "Close buffer without closing split" })

	local function scratchBuffer()
		vim.cmd("belowright 17 split /tmp/scratch.txt")
		vim.cmd("setlocal buftype=nofile")
		vim.cmd("setlocal bufhidden=hide")
		vim.cmd("setlocal noswapfile")
		vim.cmd("set nonu")
	end
	vim.keymap.set("n", "<leader>x", scratchBuffer, { desc = "Scratch buffer" })


	vim.o.winborder = 'rounded'
	vim.o.cursorline = true
	vim.o.scrolloff = 10

	vim.opt.shiftwidth = 4 -- the number of spaces inserted for each indentation
	vim.opt.tabstop = 4    -- insert 2 spaces for a tab

	vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

	local function run_build(name, cmd, cwd)
		local result = vim.system(cmd, { cwd = cwd }):wait()
		if result.code ~= 0 then
			local stderr = result.stderr or ''
			local stdout = result.stdout or ''
			local output = stderr ~= '' and stderr or stdout
			if output == '' then output = 'No output from build command.' end
			vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
		end
	end

	vim.api.nvim_create_autocmd('PackChanged', {
		callback = function(ev)
			local name = ev.data.spec.name
			local kind = ev.data.kind
			if kind ~= 'install' and kind ~= 'update' then return end

			if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
				run_build(name, { 'make' }, ev.data.path)
				return
			end

			if name == 'LuaSnip' then
				if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then
					run_build(name,
						{ 'make', 'install_jsregexp' }, ev.data.path)
				end
				return
			end

			if name == 'nvim-treesitter' then
				if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
				vim.cmd 'TSUpdate'
				return
			end
		end,
	})
end

do
	local function gh(repo) return 'https://github.com/' .. repo end

	-- comment ---------------------------------------------------------------------------------
	vim.pack.add { gh 'numtostr/comment.nvim' }
	require('Comment').setup({
		toggler = {
			line = '<leader>/',
		},
		opleader = {
			line = '<leader>/',
		}
	})
	-- pairs ------------------------------------------------------------------------------------
	vim.pack.add({
	  { src = 'https://github.com/nvim-mini/mini.pairs', version = 'stable' },
	})
	require('mini.pairs').setup({})

	-- git --------------------------------------------------------------------------------------
	vim.pack.add { gh 'tpope/vim-fugitive' }
	vim.keymap.set('n', '<leader>gg', '<cmd>vertical G<CR>', { desc = 'Git status' })
	vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
	local gitsigns = require 'gitsigns'
	gitsigns.setup {
		signs = {
			add = { text = '+' }, ---@diagnostic disable-line: missing-fields
			change = { text = '~' }, ---@diagnostic disable-line: missing-fields
			delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
			topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
			changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
		},
		-- gitsigns.nvim's recommended keymaps:
		on_attach = function(bufnr)
			-- Navigation
			vim.keymap.set('n', ']c', function()
				if vim.wo.diff then
					vim.cmd.normal { ']c', bang = true }
				else
					gitsigns.nav_hunk 'next'
				end
			end, { desc = 'Jump to next git [c]hange', buf = bufnr })

			vim.keymap.set('n', '[c', function()
				if vim.wo.diff then
					vim.cmd.normal { '[c', bang = true }
				else
					gitsigns.nav_hunk 'prev'
				end
			end, { desc = 'Jump to previous git [c]hange', buf = bufnr })

			vim.keymap.set('n', '<leader>gs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk', buf = bufnr })
			vim.keymap.set('n', '<leader>gr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk', buf = bufnr })
			vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk', buf = bufnr })
			vim.keymap.set('n', '<leader>gB', gitsigns.toggle_current_line_blame,
				{ desc = '[T]oggle git show [b]lame line', buf = bufnr })
		end,
	}

	-- colour scheme ------------------------------------------------------------------------------------------------------------------------
	vim.pack.add { gh 'rose-pine/neovim' }
	local rosepine = require 'rose-pine'
	rosepine.setup {
		variant = "auto", -- auto, main, moon, or dawn
		dark_variant = "main", -- main, moon, or dawn
		dim_inactive_windows = false,
		extend_background_behind_borders = true,

		enable = {
			terminal = true,
			legacy_highlights = true,
			migrations = true,
		},
		styles = {
			bold = true,
			italic = true,
			transparency = true,
		},

		groups = {
			border = "muted",
			link = "iris",
			panel = "surface",

			error = "love",
			hint = "iris",
			info = "foam",
			note = "pine",
			todo = "rose",
			warn = "gold",

			git_add = "foam",
			git_change = "rose",
			git_delete = "love",
			git_dirty = "rose",
			git_ignore = "muted",
			git_merge = "iris",
			git_rename = "pine",
			git_stage = "iris",
			git_text = "rose",
			git_untracked = "subtle",

			h1 = "iris",
			h2 = "foam",
			h3 = "rose",
			h4 = "gold",
			h5 = "pine",
			h6 = "foam",
		},

		highlight_groups = {
			Comment = { fg = "#575757" },
			StatusLine = { fg = "text", bg = "surface", inherit = false },
			StatusLineNC = { fg = "subtle", bg = "surface", inherit = false },
		},

	}
	vim.api.nvim_create_autocmd("ColorScheme", {
		pattern = "*",
		callback = function()
			vim.api.nvim_set_hl(0, "Visual", { bg = "#56526e" })
			vim.api.nvim_set_hl(0, "LspReferenceText", { bg = "#2E3440" })
			vim.api.nvim_set_hl(0, "LspReferenceRead", { bg = "#2E3440" })
			vim.api.nvim_set_hl(0, "LspReferenceWrite", { bg = "#2E3440" })
			vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#907aa9", bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "FloatTitle", { fg = "#e0def4", bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "Pmenu", { bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "PmenuSel", { bg = "#403d52" })
			vim.api.nvim_set_hl(0, "BlinkCmpMenu", { bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "BlinkCmpMenuBorder", { fg = "#907aa9", bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "BlinkCmpDoc", { bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "BlinkCmpDocBorder", { fg = "#907aa9", bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelp", { bg = "#1f1d2e" })
			vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelpBorder", { fg = "#907aa9", bg = "#1f1d2e" })
		end,
	})

	vim.cmd("colorscheme rose-pine")

	-- indent lines ----------------------------------------------------------------------------------------------------------

	vim.pack.add { gh "lukas-reineke/indent-blankline.nvim" }
	require('ibl').setup({
		scope = {
			enabled = false
		}
	})

	-- telescope ------------------------------------------------------------------------------------------------------------
	local telescope_plugins = {
		gh 'nvim-lua/plenary.nvim',
		gh 'nvim-telescope/telescope.nvim',
		gh 'nvim-telescope/telescope-ui-select.nvim',
	}
	vim.pack.add(telescope_plugins)
	require('telescope').setup {
		extensions = {
			['ui-select'] = { require('telescope.themes').get_dropdown() },
		}
	}
	pcall(require('telescope').load_extension, 'fzf')
	pcall(require('telescope').load_extension, 'ui-select')
	local builtin = require 'telescope.builtin'

	vim.keymap.set('n', '<leader>f', builtin.find_files, { desc = 'find files' })
	vim.keymap.set('n', '<leader>st', builtin.live_grep, { desc = 'live grep' })


	-- treesitter --------------------------------------------------------------------------------------------------------------------------
	vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

	local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim',
		'vimdoc' }
	require('nvim-treesitter').install(parsers)

	local function treesitter_try_attach(buf, language)
		if not vim.api.nvim_buf_is_valid(buf) then return end
		if not vim.treesitter.language.add(language) then return end
		vim.treesitter.start(buf, language)
		local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil
		if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
	end

	local available_parsers = require('nvim-treesitter').get_available()
	vim.api.nvim_create_autocmd('FileType', {
		callback = function(args)
			local buf, filetype = args.buf, args.match

			local language = vim.treesitter.language.get_lang(filetype)
			if not language then return end

			local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

			if vim.tbl_contains(installed_parsers, language) then
				treesitter_try_attach(buf, language)
			elseif vim.tbl_contains(available_parsers, language) then
				require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
			else
				treesitter_try_attach(buf, language)
			end
		end,
	})

	-- LSP ---------------------------------------------------------------------------------------------------------------------------

	vim.api.nvim_create_autocmd('LspAttach', {
		group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
		callback = function(event)
			local buf = event.buf

			vim.keymap.set('n', 'gr', builtin.lsp_references, { buffer = buf, desc = '[G]oto [R]eferences' })

			-- vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementation' })

			vim.keymap.set('n', 'gd', builtin.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinition' })

			vim.keymap.set('n', '<leader>ls', builtin.lsp_document_symbols,
				{ buffer = buf, desc = 'Open Document Symbols' })

			vim.keymap.set('n', '<leader>lS', builtin.lsp_dynamic_workspace_symbols,
				{ buffer = buf, desc = 'Open Workspace Symbols' })

			vim.keymap.set('n', '<leader>ld', builtin.diagnostics,
				{ buffer = buf, desc = 'Open diagnostics' })

			-- vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]oto [T]ype Definition' })
		end,
	})

	vim.pack.add { gh 'j-hui/fidget.nvim' }
	require('fidget').setup {}

	vim.api.nvim_create_autocmd('LspAttach', {
		group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
		callback = function(event)
			local map = function(keys, func, desc, mode)
				mode = mode or 'n'
				vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
			end

			map('<leader>lr', vim.lsp.buf.rename, '[R]e[n]ame')
			map('<leader>la', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
			map('<leader>lf', function() vim.lsp.buf.format { async = true } end, '[F]ormat buffer')

			-- local client = vim.lsp.get_client_by_id(event.data.client_id)
		end,
	})

	vim.pack.add { gh 'neovim/nvim-lspconfig' }

	vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
	require('luasnip').setup {}


	vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
	require('blink.cmp').setup {
		keymap = {
			['<CR>'] = { 'select_and_accept', 'fallback' },
			['<Tab>'] = { 'select_and_accept', 'fallback' },

		},
		appearance = {
			nerd_font_variant = 'normal',
		},

		completion = {
			menu = { border = 'rounded' },
			-- 	menu = {
			-- 		border = "rounded",
			-- 		winhighlight = "Normal:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder,CursorLine:BlinkCmpMenuSelection,Search:None",
			-- 		draw = {
			-- 			treesitter = { "lsp" },
			-- 		},
			-- 	},
			documentation = {
				auto_show = false,
				window = { border = 'rounded' },
				auto_show_delay_ms = 800,
				-- 				window = {
				-- 					border = "rounded",
				-- 					winhighlight = "Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,CursorLine:BlinkCmpDocCursorLine,Search:None",
				--				},
			},
		},

		sources = {
			default = { 'lsp', 'path', 'snippets' },
		},

		snippets = { preset = 'luasnip' },

		fuzzy = { implementation = 'rust' },

		-- Shows a signature help window while you type arguments for a function
		signature = { enabled = true, window = { border = 'rounded' } },
	}
		local servers = {
		clangd = {},
		gopls = {},
		pyright = {},
		tsc = {},
		jdtls = {},
		rust_analyzer = {
			capabilities = require('blink.cmp').get_lsp_capabilities(),
			settings = {
				['rust-analyzer'] = {
					cargo = {
						allFeatures = true,
						loadOutDirsFromCheck = true,
						buildScripts = { enable = true },
					},
					procMacro = { enable = true },
				},
			},
		},

		stylua = {}, -- Used to format Lua code
		lua_ls = {
			on_init = function(client)
				client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

				if client.workspace_folders then
					local path = client.workspace_folders[1].name
					if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
				end

				local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
				client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
					runtime = {
						version = 'LuaJIT',
						path = { 'lua/?.lua', 'lua/?/init.lua' },
					},
					workspace = {
						checkThirdParty = false,
						-- NOTE: this is a lot slower and will cause issues when working on your own configuration.
						--  See https://github.com/neovim/nvim-lspconfig/issues/3189
						library = vim.api.nvim_get_runtime_file('', true),
					},
				})
			end,

			settings = {
				Lua = {
					format = { enable = false },
				},
			},
		},
	}

	for name, server in pairs(servers) do
		vim.lsp.config(name, server)
		vim.lsp.enable(name)
	end

	vim.diagnostic.config({
		virtual_text = {
			severity = {
				vim.diagnostic.severity.ERROR,
				vim.diagnostic.severity.HINT
			}
		},
		float = { border = 'rounded' },
		jump = {
			on_jump = function(_, bufnr)
				vim.diagnostic.open_float({
					bufnr = bufnr,
					scope = "cursor",
					focus = false,
				})
			end,
		},
		signs = true,
		underline = true,
		severity_sort = true,
	})
end
