-- Mute upstream deprecation warnings from plugins (nvim-lspconfig, nvim-java, etc.)
local _notify_once = vim.notify_once
vim.notify_once = function(msg, ...)
  if msg:find("deprecated") or msg:find("client%.request") then return end
  return _notify_once(msg, ...)
end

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
  -- Mason: LSP installer
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup({
        registries = {
          "github:nvim-java/mason-registry",
          "github:mason-org/mason-registry",
        },
      })
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "kotlin_language_server" },
      })
    end,
  },
  -- LSP config + keymaps
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      -- Merge cmp_nvim_lsp capabilities for Neovim 0.11+ LSP clients
      local cmp_capabilities = require("cmp_nvim_lsp").default_capabilities()
      vim.lsp.config._default = vim.lsp.config._default or {}
      vim.lsp.config._default.capabilities = vim.tbl_deep_extend(
        "force",
        vim.lsp.config._default.capabilities or vim.lsp.protocol.make_client_capabilities(),
        cmp_capabilities
      )

      -- LSP keymaps via LspAttach autocmd (Neovim 0.11+ style)
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then return end
          local bufnr = args.buf

          -- Suppress inline diagnostics for Kotlin LSP (keep completions)
          if client.name == "kotlin_language_server" then
            vim.diagnostic.enable(false, { bufnr = bufnr })
          end
          local bufmap = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
          end
          bufmap("n", "gd", vim.lsp.buf.definition, "Go to definition")
          bufmap("n", "gr", vim.lsp.buf.references, "Go to references")
          bufmap("n", "K", vim.lsp.buf.hover, "Hover info")
          bufmap("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          bufmap("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
          bufmap("n", "[d", vim.diagnostic.goto_prev, "Previous diagnostic")
          bufmap("n", "]d", vim.diagnostic.goto_next, "Next diagnostic")
        end,
      })

      -- Kotlin language server (Neovim 0.11+ vim.lsp.config API)
      vim.lsp.config("kotlin_language_server", {
        filetypes = { "kotlin" },
        root_dir = function()
          return vim.fn.getcwd()
        end,
        settings = {
          kotlin = {
            compiler = { jvm = { target = "17" } },
            languageVersion = "2.0",
          },
          hints = {
            typeHints = true,
            parameterHints = true,
            chainedHints = true,
          },
        },
      })
      vim.lsp.enable("kotlin_language_server")
    end,
  },
  -- Autocompletion: nvim-cmp + sources
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "buffer" },
          { name = "path" },
          { name = "luasnip" },
        }),
      })
    end,
  },
  -- Java LSP (jdtls) via nvim-java
  {
    "nvim-java/nvim-java",
    dependencies = {
      "nvim-java/lua-async-await",
      "nvim-java/nvim-java-core",
      "nvim-java/nvim-java-test",
      "nvim-java/nvim-java-dap",
      "neovim/nvim-lspconfig",
    },
    config = function()
      require("java").setup({
        root_markers = {
          "settings.gradle", "settings.gradle.kts",
          "pom.xml", "build.gradle", "build.gradle.kts",
          "mvnw", "gradlew", ".git",
        },
        jdk = { auto_install = false },
        notifications = { dap = false },
      })
      -- jdtls still requires lspconfig (nvim-java isn't compatible with vim.lsp.config yet)
      require("lspconfig").jdtls.setup({})
    end,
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
						{ 'readonly', 'filename', 'modified' },
						{ 'branch', 'gitchanges' }
					},
					right = {
						{ 'lineinfo' },
						{ 'percent' },
						{ 'fileencoding', 'filetype' }
					},
				},
				component_function = {
					filename = 'LightlineFilename',
					branch = 'LightlineBranch',
					gitchanges = 'LightlineGitChanges',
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

			-- Git branch for lightline (reads from gitsigns.nvim)
			function GitBranchInLua()
				local head = vim.b.gitsigns_head or ''
				if head == '' then return '' end
				return '⎇ ' .. head
			end
			vim.api.nvim_exec(
				[[
				function! g:LightlineBranch()
					return v:lua.GitBranchInLua()
				endfunction
				]],
				true
			)

			-- Git change counts for lightline (reads from gitsigns.nvim)
			function GitChangesInLua()
				local status = vim.b.gitsigns_status_dict
				if not status then return '' end
				local added = status.added or 0
				local changed = status.changed or 0
				local removed = status.removed or 0
				if added == 0 and changed == 0 and removed == 0 then return '' end
				return string.format('+%d ~%d -%d', added, changed, removed)
			end
			vim.api.nvim_exec(
				[[
				function! g:LightlineGitChanges()
					return v:lua.GitChangesInLua()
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
