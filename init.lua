vim.g.mapleader = ' '

vim.o.termguicolors = true
vim.opt.clipboard = 'unnamedplus'
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.wrap = false
vim.opt.list = true
vim.opt.linebreak = false
vim.opt.breakindent = false

vim.diagnostic.config({ virtual_text = true, virtual_lines = false })

-- Ripgrep search with fzf-lua (will be defined after lazy loads)
vim.keymap.set('n', '<leader>s', function()
	require'fzf-lua'.live_grep()
end)

vim.keymap.set('n', '<leader>f', function()
  require('fzf-lua').files({
    cmd = 'fd --hidden --type f --type l --exclude .git',
  })
end)

-- Show stats
vim.keymap.set('n', '<leader>q', 'g<c-g>')
--vim.cmd.colorscheme("zenburn")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
   {
    'lewis6991/gitsigns.nvim',
    config = function()
      require('gitsigns').setup({
        signs = {
          add          = { text = '│' },
          change       = { text = '│' },
          delete       = { text = '_' },
          topdelete    = { text = '‾' },
          changedelete = { text = '~' },
        },
        current_line_blame = true, -- Show blame on current line
        current_line_blame_opts = {
          delay = 500,
        },
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
  
          -- Navigation between hunks
          vim.keymap.set('n', ']c', function()
            if vim.wo.diff then return ']c' end
            vim.schedule(function() gs.next_hunk() end)
            return '<Ignore>'
          end, {expr=true, buffer=bufnr})
  
          vim.keymap.set('n', '[c', function()
            if vim.wo.diff then return '[c' end
            vim.schedule(function() gs.prev_hunk() end)
            return '<Ignore>'
          end, {expr=true, buffer=bufnr})
  
          -- Actions
          vim.keymap.set('n', '<leader>hs', gs.stage_hunk, {buffer=bufnr})
          vim.keymap.set('n', '<leader>hr', gs.reset_hunk, {buffer=bufnr})
          vim.keymap.set('n', '<leader>hp', gs.preview_hunk, {buffer=bufnr})
          vim.keymap.set('n', '<leader>hb', function() gs.blame_line{full=true} end, {buffer=bufnr})
        end
      })
    end
  },
  {
    "blazkowolf/gruber-darker.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			vim.cmd([[colorscheme gruber-darker]])
			vim.cmd([[hi Normal ctermbg=NONE]])
			vim.api.nvim_set_hl(0, "WinSeparator", { fg = 1250067 })
			local bools = vim.api.nvim_get_hl(0, { name = 'Boolean' })
			vim.api.nvim_set_hl(0, 'Comment', bools)
			local marked = vim.api.nvim_get_hl(0, { name = 'PMenu' })
			vim.api.nvim_set_hl(0, 'LspSignatureActiveParameter', { 
				fg = marked.fg, 
				bg = marked.bg, 
				ctermfg = marked.ctermfg, 
				ctermbg = marked.ctermbg, 
				bold = true 
			})
		end
  },
	{
		"RostislavArts/naysayer.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			--vim.cmd([[colorscheme naysayer]])
			vim.cmd([[hi Normal ctermbg=NONE]])
			vim.api.nvim_set_hl(0, "WinSeparator", { fg = 1250067 })
			local bools = vim.api.nvim_get_hl(0, { name = 'Boolean' })
			vim.api.nvim_set_hl(0, 'Comment', bools)
			local marked = vim.api.nvim_get_hl(0, { name = 'PMenu' })
			vim.api.nvim_set_hl(0, 'LspSignatureActiveParameter', { 
				fg = marked.fg, 
				bg = marked.bg, 
				ctermfg = marked.ctermfg, 
				ctermbg = marked.ctermbg, 
				bold = true 
			})
		end
	},
	{
		'itchyny/lightline.vim',
		lazy = false,
		config = function()
			vim.o.showmode = false
			vim.g.lightline = {
				active = {
					left = {
						{ 'mode', 'paste' },
						{ 'readonly', 'filename', 'modified' }
					},
					right = {
						{ 'lineinfo' },
						{ 'percent' },
						{ 'fileencoding', 'filetype' }
					},
				},
				component_function = {
					filename = 'LightlineFilename'
				},
			}
			function LightlineFilenameInLua(opts)
				if vim.fn.expand('%:t') == '' then
					return '[No Name]'
				else
					return vim.fn.getreg('%')
				end
			end
			vim.api.nvim_exec(
				[[
				function! g:LightlineFilename()
					return v:lua.LightlineFilenameInLua()
				endfunction
				]],
				true
			)
		end
	},
	{
		'ibhagwan/fzf-lua',
		config = function()
			require'fzf-lua'.setup{
				winopts = {
					split = "belowright 10new",
					preview = {
						hidden = true,
					}
				},
				files = {
					file_icons = false,
					git_icons = true,
					_fzf_nth_devicons = true,
				},
				buffers = {
					file_icons = false,
					git_icons = true,
				},
				fzf_opts = {
					["--layout"] = "default",
				},
			}
			
			vim.keymap.set('', '<C-p>', function()
				opts = {}
				opts.cmd = 'fd --color=never --hidden --type f --type l --exclude .git'
				local base = vim.fn.fnamemodify(vim.fn.expand('%'), ':h:.:S')
				if base ~= '.' then
					opts.cmd = opts.cmd .. (" | proximity-sort %s"):format(vim.fn.shellescape(vim.fn.expand('%')))
				end
				opts.fzf_opts = {
					['--scheme']    = 'path',
					['--tiebreak']  = 'index',
					["--layout"]    = "default",
				}
				require'fzf-lua'.files(opts)
			end)
			
			vim.keymap.set('n', '<leader>;', function()
				require'fzf-lua'.buffers({
					fzf_opts = {
						["--with-nth"]      = "{-3..-2}",
						["--nth"]           = "-1",
						["--delimiter"]     = "[:\u{2002}]",
						["--header-lines"]  = "false",
					},
					header = false,
				})
			end)
		end
	},
  {

	"nvim-tree/nvim-tree.lua",
	dependencies = {
		"nvim-tree/nvim-web-devicons"
	},
	config = function()
		vim.g.loaded_netrw = 1
		vim.g.loaded_netrwPlugin = 1

		-- optionally enable 24-bit colour
		vim.opt.termguicolors = true

		-- empty setup using defaults
		require("nvim-tree").setup()

		-- OR setup with some options
		require("nvim-tree").setup({
		  sort = {
		    sorter = "case_sensitive",
		  },
		  view = {
		    width = 30,
		  },
		  renderer = {
		    group_empty = true,
		  },
		  filters = {
		    dotfiles = true,
		  },
		})

		require("nvim-tree").setup({
		  renderer = {
		    icons = {
		      show = {
			git = true,
			file = false,
			folder = false,
			folder_arrow = true,
		      },
		      glyphs = {
			folder = {
			  arrow_closed = "⏵",
			  arrow_open = "⏷",
			},
			git = {
			  unstaged = "✗",
			  staged = "✓",
			  unmerged = "⌥",
			  renamed = "➜",
			  untracked = "★",
			  deleted = "⊖",
			  ignored = "◌",
			},
		      },
		    },
		  },
		})
    vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { silent = true })
	end
  },
})
