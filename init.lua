vim.o.number = true
vim.o.cursorline = true
vim.o.wrap = false
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8
vim.o.guicursor = ''
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.signcolumn = 'no'
vim.o.showmode = false
vim.o.swapfile = false
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.clipboard = 'unnamedplus'
vim.o.termguicolors = true
vim.o.shiftround = true
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.ignorecase = true
vim.o.smartcase = true

vim.g.mapleader = ' '

vim.keymap.set('n', '<leader>w', '<cmd>w<cr>')
vim.keymap.set('n', '<leader>n', '<cmd>noh<cr>')
vim.keymap.set('n', '<leader>q', '<cmd>q<cr>')
vim.keymap.set('n', '<leader>o', '<cmd>on<cr>')

vim.o.makeprg = 'cmake --build build'
vim.keymap.set('n', '<M-m>', '<cmd>make<cr>', { desc = 'CMake build' })

vim.keymap.set('i', 'jk', '<esc>')
vim.keymap.set('i', 'jK', '<esc>')
vim.keymap.set('i', 'Jk', '<esc>')
vim.keymap.set('i', 'JK', '<esc>')

vim.keymap.set('i', 'kj', '<esc>')
vim.keymap.set('i', 'kJ', '<esc>')
vim.keymap.set('i', 'Kj', '<esc>')
vim.keymap.set('i', 'KJ', '<esc>')

-- Keep treesitter parsers in sync with the plugin after updates
vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
        if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
            if not ev.data.active then
                vim.cmd.packadd('nvim-treesitter')
            end
            vim.cmd('TSUpdate')
        end
    end,
})

vim.pack.add({
    'https://github.com/ellisonleao/gruvbox.nvim',
    'https://github.com/vague-theme/vague.nvim',
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    'https://github.com/folke/tokyonight.nvim',
    'https://github.com/rebelot/kanagawa.nvim',
    { src = "https://github.com/rose-pine/neovim", name = "rose-pine", },

    'https://github.com/windwp/nvim-autopairs',
    'https://github.com/nvim-mini/mini.move',
    'https://github.com/stevearc/oil.nvim',
    'https://github.com/ibhagwan/fzf-lua',
    'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/mason-org/mason.nvim',
    'https://github.com/mason-org/mason-lspconfig.nvim',
    { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },
    'https://github.com/nvim-treesitter/nvim-treesitter',
    'https://github.com/nvim-lualine/lualine.nvim',
    'https://github.com/tpope/vim-fugitive',
    'https://github.com/nvim-lua/plenary.nvim',
    { src = 'https://github.com/ThePrimeagen/harpoon', version = 'harpoon2' },
    'https://github.com/nvim-tree/nvim-web-devicons',
    'https://github.com/aserowy/tmux.nvim',
})

-- Ctrl+h/j/k/l: move between nvim splits, falling through to tmux panes at the edge.
-- Only navigation is used; the plugin's clipboard sync and resize/swap bindings are off.
local tmux = require('tmux')
tmux.setup({
    copy_sync = { enable = false },
    navigation = { cycle_navigation = false, enable_default_keybindings = false },
    resize = { enable_default_keybindings = false },
    swap = { enable_default_keybindings = false },
})
vim.keymap.set('n', '<C-h>', tmux.move_left, { desc = 'Window/pane left' })
vim.keymap.set('n', '<C-j>', tmux.move_bottom, { desc = 'Window/pane down' })
vim.keymap.set('n', '<C-k>', tmux.move_top, { desc = 'Window/pane up' })
vim.keymap.set('n', '<C-l>', tmux.move_right, { desc = 'Window/pane right' })

require('nvim-autopairs').setup()
require('mini.move').setup()
require('oil').setup({
    keymaps = {
        -- free <C-h>/<C-l> for tmux.nvim navigation
        ['<C-h>'] = false,
        ['<C-l>'] = false,
        ['<C-x>'] = { 'actions.select', opts = { horizontal = true } },
        ['<C-r>'] = 'actions.refresh',
    },
})
require('lualine').setup({
    options = {
        section_separators = { left = '', right = '' },     -- straight edges between sections
        component_separators = { left = '│', right = '│' }, -- straight bar between components
    },
    sections = {
        lualine_c = { { 'filename', path = 1 } }, -- path relative to cwd
    },
})
require('mason').setup()
require('mason-lspconfig').setup({
    ensure_installed = { 'clangd', 'vtsls', 'vue_ls', 'eslint', 'pyright' },
})
require('blink.cmp').setup({
    fuzzy = { implementation = 'rust' },
})

local ts_filetypes = { 'c', 'cpp', 'lua', 'javascript', 'typescript', 'vue', 'css', 'scss', 'python' }
require('nvim-treesitter').install(ts_filetypes)
vim.api.nvim_create_autocmd('FileType', {
    pattern = ts_filetypes,
    callback = function()
        -- pcall: the parser may still be compiling on first launch
        if not pcall(vim.treesitter.start) then return end
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})

vim.diagnostic.config({ virtual_text = true })

-- Give diagnostic virtual text and CursorLineNr the CursorLine background (reapplied on colorscheme change)
vim.api.nvim_create_autocmd('ColorScheme', {
    callback = function()
        local bg = vim.api.nvim_get_hl(0, { name = 'CursorLine', link = false }).bg
        local groups = { 'CursorLineNr' }
        for _, severity in ipairs({ 'Error', 'Warn', 'Info', 'Hint', 'Ok' }) do
            table.insert(groups, 'DiagnosticVirtualText' .. severity)
        end
        for _, name in ipairs(groups) do
            local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
            hl.bg = bg
            vim.api.nvim_set_hl(0, name, hl)
        end
    end,
})

vim.lsp.config('clangd', {
    cmd = { 'clangd', '--header-insertion=never' },
})

-- vtsls also serves TS inside .vue files via @vue/typescript-plugin; vue_ls forwards its requests to it
vim.lsp.config('vtsls', {
    filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue' },
    settings = {
        vtsls = {
            autoUseWorkspaceTsdk = true, -- use the project's node_modules/typescript
            tsserver = {
                globalPlugins = {
                    {
                        name = '@vue/typescript-plugin',
                        location = vim.fn.stdpath('data')
                            .. '/mason/packages/vue-language-server/node_modules/@vue/language-server',
                        languages = { 'vue' },
                        configNamespace = 'typescript',
                    },
                },
            },
        },
    },
})

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == 'clangd' then
            vim.keymap.set('n', '<leader>s', '<cmd>LspClangdSwitchSourceHeader<cr>',
                { buffer = args.buf, desc = 'Switch source/header' })
        end
    end,
})

-- Default options:
require("gruvbox").setup({
    bold = false,
    italic = {
        strings = false,
        emphasis = false,
        comments = false,
        operators = false,
        folds = false,
    },
    overrides = {
        Delimiter = { link = 'Normal' },
        Identifier = { link = 'Normal' },
        Operator = { link = 'Normal' },
    },
})

require('vague').setup({
    bold = false,
    italic = false,
})

require("catppuccin").setup({
    no_italic = true,
    no_bold = true,
    no_underline = true,
})

require('tokyonight').setup({
    styles = {
        comments = { italic = false },
        keywords = { italic = false },
    }
})

require('kanagawa').setup({
    undercurl = false,
    commentStyle = { italic = false },
    keywordStyle = { italic = false},
    statementStyle = { bold = false },
})

require("rose-pine").setup({
    styles = {
        bold = false,
        italic = false,
    },
})

-- vim.cmd.colorscheme('vague')
vim.cmd.colorscheme('gruvbox')

vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

local fzf = require('fzf-lua')
fzf.setup {
    fzf_opts   = {
        ["--cycle"] = true
    },
    keymap = {
        builtin = {
            true, -- inherit the default builtin binds
            ["<C-j>"] = "preview-page-down",
            ["<C-k>"] = "preview-page-up"
        },
    },
}

vim.keymap.set('n', '<leader>ff', fzf.files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fb', fzf.buffers, { desc = 'Find open buffers' })
vim.keymap.set('n', '<leader>fg', fzf.live_grep_native, { desc = 'Live grep' })
vim.keymap.set('n', '<leader>fw', fzf.grep_cword, { desc = 'Find word under cursor' })

vim.keymap.set('n', '<leader>lr', fzf.lsp_references, { desc = 'LSP references' })
vim.keymap.set('n', '<leader>ld', fzf.lsp_definitions, { desc = 'LSP definitions' })
vim.keymap.set('n', '<leader>lD', fzf.lsp_declarations, { desc = 'LSP declarations' })
vim.keymap.set('n', '<leader>lt', fzf.lsp_typedefs, { desc = 'LSP type definitions' })
vim.keymap.set('n', '<leader>li', fzf.lsp_implementations, { desc = 'LSP implementations' })
vim.keymap.set('n', '<leader>lsd', fzf.lsp_document_symbols, { desc = 'LSP symbols (document)' })
vim.keymap.set('n', '<leader>lsw', fzf.lsp_workspace_symbols, { desc = 'LSP symbols (workspace)' })
vim.keymap.set('n', '<leader>lci', fzf.lsp_incoming_calls, { desc = 'LSP calls (incoming)' })
vim.keymap.set('n', '<leader>lco', fzf.lsp_outgoing_calls, { desc = 'LSP calls (outgoing)' })
vim.keymap.set('n', '<leader>lca', fzf.lsp_code_actions, { desc = 'LSP code actions' })
vim.keymap.set('n', '<leader>led', fzf.lsp_document_diagnostics, { desc = 'LSP diagnostics (document)' })
vim.keymap.set('n', '<leader>lew', fzf.lsp_workspace_diagnostics, { desc = 'LSP diagnostics (workspace)' })

vim.keymap.set('n', '<leader>gf', fzf.git_files, { desc = 'Git files' })
vim.keymap.set('n', '<leader>gb', fzf.git_branches, { desc = 'Git branches' })
vim.keymap.set('n', '<leader>gcp', fzf.git_commits, { desc = 'Git commits (project)' })
vim.keymap.set('n', '<leader>gcb', fzf.git_bcommits, { desc = 'Git commits (buffer)' })
vim.keymap.set('n', '<leader>gs', fzf.git_stash, { desc = 'Git stash' })
vim.keymap.set('n', '<leader>gw', fzf.git_worktrees, { desc = 'Git worktrees' })

vim.keymap.set('n', '<leader>mht', fzf.helptags, { desc = 'Misc help tags' })
vim.keymap.set('n', '<leader>mhl', fzf.highlights, { desc = 'Misc highlight groups' })
vim.keymap.set('n', '<leader>mk', fzf.keymaps, { desc = 'Misc keymaps' })
vim.keymap.set('n', '<leader>ms', fzf.search_history, { desc = 'Misc search history' })
vim.keymap.set('n', '<leader>mo', fzf.nvim_options, { desc = 'Misc nvim options' })
vim.keymap.set('n', '<leader>mcs', fzf.colorschemes, { desc = 'Misc colorschemes' })
vim.keymap.set('n', '<leader>mcc', fzf.commands, { desc = 'Misc neovim commands' })
vim.keymap.set('n', '<leader>mch', fzf.command_history, { desc = 'Misc command history' })

vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = 'LSP hover' })
vim.keymap.set('n', '<leader>r', vim.lsp.buf.rename, { desc = 'LSP rename' })
vim.keymap.set('n', '<leader>j', vim.diagnostic.open_float, { desc = 'LSP diagnostic (line)' })
vim.keymap.set('n', '<C-n>', function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = 'Next diagnostic' })
vim.keymap.set('n', '<C-p>', function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = 'Previous diagnostic' })

local harpoon = require('harpoon')
harpoon:setup()

vim.keymap.set('n', '<leader>a', function() harpoon:list():add() end, { desc = 'Harpoon add file' })
vim.keymap.set('n', '<leader>h', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = 'Harpoon menu' })
for i, key in ipairs({ 'u', 'i', 'o', 'p' }) do
    vim.keymap.set('n', '<M-' .. key .. '>', function() harpoon:list():select(i) end, { desc = 'Harpoon file ' .. i })
end
