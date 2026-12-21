-- TODO: add .gitconfig to dotfiles

---@diagnostic disable: redefined-local
---@diagnostic disable-next-line: undefined-global
local vim = vim

vim.deprecate = function() end

-- color scheme
vim.opt.termguicolors = true
vim.cmd.colorscheme("yaroscheme")
vim.fn["yaroscheme#apply"]()
vim.opt.title = true

-- run scripts after installing packages
vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == 'telescope-fzf-native.nvim' and (kind == 'install' or kind == 'update') then
            vim.system({ 'make' }, { cwd = ev.data.path })
        end
    end,
})

vim.pack.add({
    'https://github.com/hrsh7th/nvim-cmp',                             -- Completion
    'https://github.com/hrsh7th/cmp-nvim-lsp',                         -- Completion + LSP
    'https://github.com/nvim-lualine/lualine.nvim',                    -- Status line
    'https://github.com/tpope/vim-fugitive',                           -- Git
    'https://github.com/bkad/CamelCaseMotion',                         -- Jump to camel case words
    'https://github.com/airblade/vim-gitgutter',                       -- More Git
    'https://github.com/ysoftware/vim-bufferline',                     -- Show all open buffers
    'https://github.com/kshenoy/vim-signature',                        -- Show marks
    'https://github.com/mhinz/vim-startify',                           -- Startup screen
    'https://github.com/tpope/vim-commentary',                         -- Comment lines of code
    'https://github.com/rluba/jai.vim',                                -- Jai support
    'https://github.com/norcalli/nvim-colorizer.lua',                  -- Hex Colors
    'https://github.com/preservim/nerdtree',                           -- File browser
    'https://github.com/nvim-lua/plenary.nvim',                        -- Needed for telescope
    'https://github.com/nvim-telescope/telescope.nvim',                -- needed for search
    'https://github.com/nvim-telescope/telescope-live-grep-args.nvim', -- additional tool for search
    'https://github.com/nvim-telescope/telescope-fzf-native.nvim',     -- telescope with better sorting
    'https://github.com/gbprod/cutlass.nvim'
})

if vim.fn.has('mac') == 1 then
    vim.pack.add({
        'https://github.com/wojciech-kulik/xcodebuild.nvim',     -- Xcode tools
        'https://github.com/MunifTanjim/nui.nvim',               -- needed for xcodebuild
        'https://github.com/mfussenegger/nvim-lint',             -- Linter for web
        'https://github.com/angular/vscode-ng-language-service', -- Angular support
        'https://github.com/keith/swift.vim',                    -- Swift support
    })
end

-- utils
local function check_dependencies(required_executables)
    for _, executable in ipairs(required_executables) do
        if vim.fn.executable(executable) == 0 then
            vim.notify("Telescope requires '" .. executable .. "' but it was not found in PATH", vim.log.levels.ERROR)
            return false
        end
    end
    return true
end

do -- colorizer plugin
    require'colorizer'.setup()
    vim.api.nvim_create_autocmd('FileType', { pattern = 'diff', callback = function() require'colorizer'.detach_from_buffer(0) end, })
end -- colorizer plugin

do -- status line plugin
    require('lualine').setup {
        options = {
            theme = 'auto',
            disabled_filetypes = { statusline = { 'TelescopePrompt' }}, icons_enabled = false,
            section_separators = { left = '', right = '' }, component_separators = { left = '', right = '' },
            always_show_tabline = false,
        },
        sections = {
            lualine_a = { 'mode' },
            lualine_b = { 'FugitiveHead', 'readonly', 'modified' },
            lualine_c = {},
            lualine_x = { 'fileencoding', 'filetype', '%B' },
            lualine_y = { 'location' },
            lualine_z = {},
        },
        tabline = {
            lualine_a = {
                { 'tabs',
                tab_max_length = 50, mode = 1, use_mode_colors = false,
                tabs_color = { active = 'LualineActiveTab', inactive = 'LualineInactiveTab' },
                color = { fg = 'Normal', bg = 'Normal' },
            },
        },
    },
}
end -- status line plugin

do -- basic settings ------------------------------------------------
    vim.cmd('syntax on')
    vim.g.mapleader = " "
    vim.opt.path:append('**')
    vim.opt.ruler = true
    vim.opt.relativenumber = true
    vim.opt.number = true
    vim.opt.autowrite = true
    vim.opt.wildignorecase = true
    vim.opt.scroll = 15
    vim.opt.scrolloff = 3
    vim.opt.langmap = "ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz"

    vim.api.nvim_create_autocmd("FileType", {
        callback = function()
            vim.opt_local.textwidth = 0
        end,
    })

    -- Start page
    vim.g.startify_custom_header = {'   neovim'}

    -- show invisible characters
    vim.opt.listchars = { tab = '»-', trail = '·', nbsp = '␣', extends = '>', precedes = '<' }
    vim.opt.list = true

    -- Tabs and shit
    vim.cmd('filetype plugin indent on')
    vim.opt.tabstop = 4
    vim.opt.shiftwidth = 4
    vim.opt.softtabstop = 4
    vim.opt.expandtab = true
    vim.opt.showmode = false

    -- Work project specifies tab width as 2
    vim.api.nvim_create_autocmd('BufWinEnter', {
        pattern = vim.fn.expand('~/Documents/Check24/mftravel-mono') .. '/*',
        command = 'setlocal tabstop=2 shiftwidth=2 softtabstop=2',
    })

    -- Don't search in folded code
    vim.opt.fdo:remove("search")
    vim.opt.fdo:remove("jump")
    vim.opt.ic = true -- case insensitive search
    vim.opt.gdefault = true
    vim.g.searchindex_line_limit = 2000000

end -- basic settings

do -- tree sitter custom settings -----------------------------------

    -- highlight markdown links as underdotted
    local lines = {}
    for _, path in ipairs(vim.treesitter.query.get_files("markdown_inline", "highlights")) do
        vim.list_extend(lines, vim.fn.readfile(path))
    end
    table.insert(lines, "(inline_link [(link_text) (link_destination)] @markup.link.dotted)")
    vim.treesitter.query.set("markdown_inline", "highlights", table.concat(lines, "\n"))
    local link_groups = {
        ["@markup.link.markdown_inline"] = false,
        ["@markup.link.label.markdown_inline"] = false,
        ["@markup.link.url.markdown_inline"] = false,
        ["@markup.link.dotted.markdown_inline"] = true,
    }
    local function apply_markdown_link_highlights()
        local foreground = vim.api.nvim_get_hl(0, { name = "Underlined", link = false }).fg
        for name, underdotted in pairs(link_groups) do
            vim.api.nvim_set_hl(0, name, { fg = foreground, underdotted = underdotted })
        end
    end
    vim.api.nvim_create_autocmd("ColorScheme", { callback = apply_markdown_link_highlights })
    apply_markdown_link_highlights()

end -- tree sitter

do -- multiline
    -- add cursor and jump to next occurrence
    local pattern
    local last_pos
    local function add_cursor(backwards)
        local mode = vim.fn.mode()

        if mode ~= "n" then
            local text = table.concat(vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode }), "\n")
            if text == "" then return end

            pattern = [[\C\V]] .. vim.fn.escape(text, [[\]]):gsub("\n", [[\n]])
            vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
            vim.api.nvim_win_set_cursor(0, vim.api.nvim_buf_get_mark(0, "<"))
        elseif not vim.deep_equal(vim.api.nvim_win_get_cursor(0), last_pos) then
            local word = vim.fn.expand("<cword>")
            if word == "" then return end

            pattern = [[\C\V\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]]
        end

        vim.cmd("normal! 1Q")
        vim.fn.search(pattern, backwards and "b" or "")
        vim.cmd("normal! 1Q")
        last_pos = vim.api.nvim_win_get_cursor(0)
    end
    vim.keymap.set({ "n", "x" }, "<C-n>", function() add_cursor(false) end)
    vim.keymap.set({ "n", "x" }, "<C-S-n>", function() add_cursor(true) end)

    -- I like escape to cancel multicursor mode
    vim.keymap.set('n', '<Esc>', '<C-l>', { remap = true })
end -- multiline

do -- basic mapping -------------------------------------------------

    -- Search&Replace in the file
    vim.keymap.set('v', 'ts', '"hy:%s/\\V<C-R>=escape(@h, \'\\/\')<CR>//cI<Left><Left><Left><Left>')

    -- Navigation
    vim.keymap.set('n', 'n', 'nzz')
    vim.keymap.set('n', 'N', 'Nzz')
    vim.opt.switchbuf:append('useopen')

    -- camel case navigation
    vim.keymap.set('', ',w', '<Plug>CamelCaseMotion_w', { silent = true, remap = true })
    vim.keymap.set('', ',b', '<Plug>CamelCaseMotion_b', { silent = true, remap = true })
    vim.keymap.set('', ',e', '<Plug>CamelCaseMotion_e', { silent = true, remap = true })
    vim.keymap.set('', ',ge', '<Plug>CamelCaseMotion_ge', { silent = true, remap = true })

    -- Funny command to quit insert mode without escape
    vim.keymap.set('i', 'jk', '<Esc>:cd %:p:h<CR>', { remap = true })

    -- Tab lines
    vim.keymap.set('v', '<', '<gv')
    vim.keymap.set('v', '>', '>gv')

    -- copy paste with system buffer
    vim.opt.clipboard = "unnamedplus" -- always use standard system clipboard
    vim.keymap.set('n', 'Y', 'yy') -- I am used to copying the whole line like this already
    vim.keymap.set('x', 'p', 'P') -- by default in visual mode paste replaces buffer with what we've deleted, no thanks
    require("cutlass").setup({ cut_key = 'm' })

    -- Move lines
    vim.keymap.set('n', '<S-down>', ':m .+1<CR>==')
    vim.keymap.set('n', '<S-up>', ':m .-2<CR>==')
    vim.keymap.set('i', '<S-down>', '<Esc>:m .+1<CR>==gi')
    vim.keymap.set('i', '<S-up>', '<Esc>:m .-2<CR>==gi')
    vim.keymap.set('v', '<S-down>', ":m '>+1<CR>gv=gv")
    vim.keymap.set('v', '<S-up>', ":m '<-2<CR>gv=gv")

    -- Switch letters/words places (put cursor on the left one)
    vim.keymap.set('n', '<leader>xl', '"qx"qph')
    vim.keymap.set('n', '<leader>xw', 'viw"qdxea <Esc>"qpbb')
    vim.keymap.set('n', '<leader>xe', 'viw"qywwPlve"qdbbbviwpb')

    -- Prepend an operator at the start of the current C member expression
    local function prepend_expression(operator)
        local cursor = vim.api.nvim_win_get_cursor(0)
        local row, col = cursor[1], cursor[2]
        local line = vim.api.nvim_get_current_line()
        local keywords = { ['return'] = true, ['if'] = true, ['while'] = true, ['for'] = true, ['switch'] = true, ['sizeof'] = true, ['_Alignof'] = true }
        local i = 1
        while i <= col + 1 do
            local start = line:find('[%a_("\']', i)
            if not start then return end
            local char = line:sub(start, start)
            if char == '"' or char == "'" then
                i = start + 1
                while i <= #line do
                    local current = line:sub(i, i)
                    i = i + (current == '\\' and 2 or 1)
                    if current == char then break end
                end
            else
                local text = line:match('^[%a_][%w_]*', start) or line:match('^%b()', start)
                local finish = start + #(text or char) - 1
                if keywords[text] then text = nil end
                local function suffix(pattern) return line:match('^%s*' .. pattern, finish + 1) end
                while text do
                    local next = suffix('%.%s*[%a_][%w_]*') or suffix('%->%s*[%a_][%w_]*') or suffix('%b()') or suffix('%b[]')
                    if not next then break end
                    local opening = next:find('(', 1, true)
                    if opening and col + 1 > finish + opening and col + 1 < finish + #next then
                        finish = finish + opening
                        text = nil
                        break
                    end
                    finish = finish + #next
                end
                if text and col + 1 >= start and col + 1 <= finish then
                    vim.api.nvim_buf_set_text(0, row - 1, start - 1, row - 1, start - 1, { operator })
                    vim.api.nvim_win_set_cursor(0, { row, start - 1 })
                    return
                end
                i = finish + 1
            end
        end
    end
    vim.keymap.set('n', '<leader>x&', function() prepend_expression('&') end)
    vim.keymap.set('n', '<leader>x*', function() prepend_expression('*') end)

    -- Toggle C member access at the cursor or after the current identifier
    local function toggle_member_access()
        local cursor = vim.api.nvim_win_get_cursor(0)
        local row, col = cursor[1], cursor[2]
        local line = vim.api.nvim_get_current_line()
        local start = col + 1
        if line:sub(start, start) == '>' and start > 1 and line:sub(start - 1, start) == '->' then
            start = start - 1
        elseif not line:sub(start, start):match('[%a_]') and line:sub(start, start) ~= '.' and line:sub(start, start + 1) ~= '->' then
            if not line:sub(1, start):match('[%a_][%w_]*$') then return end
        end

        local last = math.min(start + 49, #line)
        for i = start, last do
            local char = line:sub(i, i)
            local arrow = i < last and line:sub(i, i + 1) == '->'
            if char == '.' or arrow then
                vim.api.nvim_buf_set_text(0, row - 1, i - 1, row - 1, i - 1 + (arrow and 2 or 1), { arrow and '.' or '->' })
                vim.api.nvim_win_set_cursor(0, { row, i - 1 })
                return
            end
            if not char:match('[%w_%s]') then return end
        end
    end
    vim.api.nvim_create_user_command('ToggleMemberAccess', toggle_member_access, {})
    vim.keymap.set('n', '<leader>xm', toggle_member_access)

    -- Tabs
    vim.keymap.set('n', 'tg', 'gT')
    vim.keymap.set('n', "<leader>'", ':tabnew<CR>')
    vim.keymap.set('n', '<leader>q', ':bp<CR>:bd #<CR>')
    vim.keymap.set('n', '<leader>w', '<C-w>c')

    -- Brackets around selection
    vim.keymap.set('x', '<leader>[', '<Esc>a]<Esc>gv`<<Esc>i[<Esc>')
    vim.keymap.set('x', '<leader>(', '<Esc>a)<Esc>gv`<<Esc>i(<Esc>')
    vim.keymap.set('x', '<leader>{', '<Esc>a}<Esc>gv`<<Esc>i{<Esc>')

    -- Jump to next empty line
    vim.keymap.set('', '}', function() vim.fn.search('^\\s*$\\|\\%$', 'W') end)
    vim.keymap.set('', '{', function() vim.fn.search('^\\s*$\\|\\%^', 'Wb') end)

    -- Jump to next git change
    vim.keymap.set('n', ']h', '<Plug>(GitGutterNextHunk)zz')
    vim.keymap.set('n', '[h', '<Plug>(GitGutterPrevHunk)zz')

    -- Uppercase / lowercase one letter
    vim.keymap.set('n', '<leader>u', 'vu')
    vim.keymap.set('n', '<leader>U', 'vU')
    vim.keymap.set('n', '<leader>g', ':vertical:G<CR>')

    -- LSP
    vim.keymap.set('n', '<leader>l', ':ccl<CR>:call bufferline#refresh()<CR>', { silent = true })
    vim.keymap.set('n', '<leader>e', function() vim.diagnostic.setqflist({ severity = vim.diagnostic.severity.ERROR }) vim.cmd('copen') end, { silent = true })
    vim.keymap.set('n', '<leader>E', function() vim.diagnostic.setqflist() vim.cmd('copen') end, { silent = true })
    vim.keymap.set('n', '<leader>h', vim.lsp.buf.hover, { silent = true })
    vim.keymap.set('n', '<leader>o', vim.diagnostic.open_float, { silent = true })
    vim.keymap.set('n', '<leader>d', vim.lsp.buf.definition, { silent = true })
    vim.keymap.set('n', '<leader>D', vim.lsp.buf.references, { silent = true })
    vim.keymap.set('n', '<leader><C-A>', '<cmd>InlayHintsToggle<CR>', { silent = true })
    vim.keymap.set('n', '<leader><C-d>', function() vim.cmd('tab split | lua vim.lsp.buf.definition()') end, { noremap = true, silent = true })

    -- stop insert mode of terminal
    vim.keymap.set('t', '<C-q>', [[<C-\><C-n>]])

    -- open url
    vim.keymap.set('n', 'gu', ':UrlOpen<CR>', {})
    vim.keymap.set('n', 'gj', ':JiraOpen<CR>')

end -- basic mapping

do -- custom commands -----------------------------------------------

    -- buffers
    vim.api.nvim_create_user_command('Bufo', function() pcall(vim.cmd, '%bd|e#|bd#') end, {})
    vim.keymap.set('n', '<C-W>.', ':vertical res +10<CR>')
    vim.keymap.set('n', '<C-W>,', ':vertical res -10<CR>')
    vim.keymap.set('n', '<C-W>>', ':res +20<CR>')
    vim.keymap.set('n', '<C-W><', ':res -20<CR>')
    vim.api.nvim_create_user_command('CountMatches', function() vim.cmd('%s///gn') end, {})
    vim.api.nvim_create_user_command('W', function() vim.cmd('w') end, {})
    vim.api.nvim_create_user_command('Wq', function() vim.cmd('wq') end, {})
    vim.api.nvim_create_user_command('WQ', function() vim.cmd('wq') end, {})

    -- auto fold imports
    vim.api.nvim_create_user_command('FoldPhpImport', function() vim.cmd([[silent! normal! zEG$/^use <CR>VGNzf]]) vim.fn.setreg('/', ('%x'):format(vim.fn.rand())) vim.cmd('normal! gg<C-l>') end, {})
    vim.api.nvim_create_user_command('FoldTsImport', function() vim.cmd([[silent! normal! zEG$/^import <CR>VGNzf]]) vim.fn.setreg('/', ('%x'):format(vim.fn.rand())) vim.cmd('normal! gg<C-l>') end, {})

    -- code formatting
    vim.api.nvim_create_autocmd('FileType', { pattern = {'c','cpp','h'}, command = [[setlocal commentstring=//\ %s]] })
    vim.api.nvim_create_autocmd('FileType', { pattern = {'typescript','html','scss','css','javascript'}, command = 'setlocal tabstop=4 shiftwidth=4 softtabstop=4 expandtab' })
    local twig_ft = vim.api.nvim_create_augroup('twig_ft', { clear = true })
    vim.api.nvim_create_autocmd({'BufNewFile','BufRead'}, { pattern = '*.html.twig', group = twig_ft, command = 'set syntax=html' })

    -- snippets
    local SwiftSnippets = vim.api.nvim_create_augroup('SwiftSnippets', { clear = true })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'swift', group = SwiftSnippets, command = [[abbrev wink .sink { [weak self] in<CR><CR>}<CR>.store(in: &subscribers)<Up><Up><Up><Left><Left><Left>]] })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'swift', group = SwiftSnippets, command = [[abbrev ws [weak self] in<Left><Left><Left>]] })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'swift', group = SwiftSnippets, command = [[abbrev gl guard let self else { return }]] })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'swift', group = SwiftSnippets, command = [[abbrev si .store(in: &subscribers)]] })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'swift', group = SwiftSnippets, command = [[abbrev infii .frame(maxWidth: .infinity, alignment: .leading)]] })
    local PhpSnippets = vim.api.nvim_create_augroup('PhpSnippets', { clear = true })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'php', group = PhpSnippets, command = [[abbrev fwr fwrite(STDOUT, var_export(, true));<Left><Left><Left><Left><Left><Left><Left><Left><Left>]] })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'php', group = PhpSnippets, command = [[abbrev stackTrace catch (Throwable $e) { fwrite(STDOUT, " \n \n".$e->getMessage()."\n \n".$e->getTraceAsString()); }]] })
    local AllSnippets = vim.api.nvim_create_augroup('AllSnippets', { clear = true })
    vim.api.nvim_create_autocmd('FileType', { pattern = {'typescript','javascript'}, group = AllSnippets, command = [[abbrev cons console.info(); // nocheckin<Left><Left><Left><Left><Left><Left><Left><Left><Left><Left><Left><Left><Left><Left>]] })

    -- linter
    if vim.fn.has('mac') == 1 then vim.api.nvim_create_autocmd('BufWritePost', { pattern = '*', callback = function() require('lint').try_lint() end, }) end

    -- Prettify json (depends on installed jq)
    local PrettifyJson = vim.api.nvim_create_augroup('PrettifyJson', { clear = true })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'json', group = PrettifyJson, command = [[command! -buffer Prettify %!jq --indent 2]], })

    -- Prettify html (depends on installed pup)
    local PrettifyHtml = vim.api.nvim_create_augroup('PrettifyHtml', { clear = true })
    vim.api.nvim_create_autocmd('FileType', { pattern = {'html','htmljinja','html.twig'}, group = PrettifyHtml, command = [[command! -buffer Prettify %!pup -i 2 -f html]], })

    -- Open nvim config file
    vim.keymap.set('n', '<C-S-up>', ':e ~/Documents/GitHub/dotfiles/nvim.lua<CR>')
    vim.keymap.set('n', '<leader><Down>', ':e ~/Documents/GitHub/Notes/Notes.txt<CR>')

    if vim.fn.has('mac') == 1 then
        vim.keymap.set('n', '<C-S-down>', ':e ~/Documents/Check24/check24-worklog/worklog.txt<CR>')
    elseif vim.fn.has('linux') == 1 then
        vim.keymap.set('n', '<C-S-down>', ':e ~/Documents/Text/os-todos.txt<CR>')
    end

    -- Build
    local function run_build(force)
        if vim.fn.filereadable('Makefile') == 1 or vim.fn.filereadable('makefile') == 1 then
            vim.print("Calling makefile");
            vim.cmd('make')
        elseif vim.fn.filereadable('nob') == 1 then
            vim.print("Calling nob");
            if force then vim.cmd('!./nob -f') else vim.cmd('!./nob') end
        elseif vim.fn.filereadable('nob.c') == 1 then
            vim.print("Compiling and calling nob");
            if force then vim.cmd('!cc nob.c -o nob && ./nob -f') end if force then vim.cmd('!cc nob.c -o nob && ./nob')
            end
        elseif vim.fn.filereadable('first.jai') == 1 then
            vim.cmd('!jai first.jai')
        else
            vim.notify('Nothing to build in this directory', vim.log.levels.ERROR)
        end
    end

    vim.keymap.set('n', '<C-b>', function() run_build(false) end)
    vim.keymap.set('n', '<C-S-b>', function() run_build(true) end)

    -- Color scheme
    vim.keymap.set('', '<C-S-Right>', ':set background=light<CR><CR><C-l>')
    vim.keymap.set('', '<C-S-Left>', ':set background=dark<CR><C-l>')
    vim.api.nvim_create_autocmd('OptionSet', { pattern = 'background', callback = function() vim.fn['yaroscheme#apply']() end })

    -- Reset search
    vim.keymap.set('n', '<leader>/', function() vim.fn.setreg('/', ('%x'):format(vim.fn.rand())) vim.cmd('redraw!') end, { silent = true })
    vim.api.nvim_create_autocmd('FileType', {
        pattern = 'vim',
        callback = function()
            vim.keymap.set('n', '<leader>/', ':noh<CR><C-l>', { buffer = true, silent = true })
        end,
    })

    if vim.fn.has('mac') == 1 then
        vim.api.nvim_create_user_command('Cancel', 'XcodebuildCancel', {})
    end

    if vim.fn.has('mac') == 1 then
        vim.keymap.set('n', '<leader>r', ':w<CR> :Simo<CR> :XcodebuildBuildRun<CR>')
        vim.keymap.set('n', '<leader>Q', ':XcodebuildCodeActions<CR>')
        vim.api.nvim_create_user_command('Simo', function()
            vim.cmd("cd ~/Documents/Check24/ios-pod-mobile-sim/")
        end, {})
        vim.api.nvim_create_user_command('Set', 'XcodebuildPicker', {})
        vim.api.nvim_create_user_command('Lg', 'XcodebuildOpenLog', {})
    end

    vim.keymap.set('n', '<leader>n', ':cn<CR>')
    vim.api.nvim_create_user_command('Mess', "put =execute('messages')", {})
    vim.keymap.set('n', '<leader>Q', vim.lsp.buf.code_action, { silent = true })

end -- custom commands

do -- search for files / in files -----------------------------------
    local telescope = require('telescope')
    local actions = require('telescope.actions')
    local action_set = require('telescope.actions.set')

    local function scroll_results(direction)
        return function(prompt_bufnr)
            local status = require('telescope.state').get_status(prompt_bufnr)
            local height = vim.api.nvim_win_get_height(status.results_win)
            action_set.shift_selection(prompt_bufnr, direction * math.floor(height / 2))
        end
    end

    -- Smart directory search: git root -> current dir -> ~/Documents fallback with special buffer handling
    local function get_search_directory()
        local current_file = vim.fn.expand('%:p:h')
        local buftype = vim.bo.buftype
        local filetype = vim.bo.filetype

        if buftype ~= '' or filetype == 'fugitive' or filetype == 'git' or current_file:match('^fugitive://') then
            current_file = vim.fn.getcwd()
        elseif current_file == '' or not vim.fn.isdirectory(current_file) then
            current_file = vim.fn.getcwd()
        end

        local git_root = vim.fn.system('git -C ' .. vim.fn.shellescape(current_file) .. ' rev-parse --show-toplevel 2>/dev/null')

        if vim.v.shell_error == 0 and git_root ~= '' then
            local clean_root = vim.fn.substitute(git_root, '\n', '', '')
            if vim.fn.isdirectory(clean_root) == 1 then
                return clean_root
            end
        end

        if vim.fn.isdirectory(current_file) == 1 then
            return current_file
        else
            return vim.fn.expand('~/Documents')
        end
    end

    -- highlight mobile/desktop
    local function highlight_entry(entry_maker, patterns)
        return function(entry)
            local made = entry_maker(entry)
            if not made then return nil end
            local original_display = made.display
            made.display = function(e)
                local str, highlights = original_display(e)
                highlights = highlights or {}
                for _, p in ipairs(patterns) do
                    if e.value and e.value:match(p.pattern) then
                        table.insert(highlights, { { 0, #str }, p.hl_group })
                        break
                    end
                end
                return str, highlights
            end
            return made
        end
    end
    local entry_patterns = {
        { pattern = '/mobile/',  hl_group = 'BufferLineType1' },
        { pattern = '/desktop/', hl_group = 'BufferLineType2' },
    }

    local lga_actions = require("telescope-live-grep-args.actions")
    telescope.setup({
        defaults = {
            layout_strategy = 'vertical', layout_config = { vertical = { width = 0.99, height = 0.99, prompt_position = 'top', preview_height = 0.15, }},
            scroll_strategy = 'limit', sorting_strategy = 'ascending',
            mappings = {
                i = {
                    ['<Esc>'] = actions.close, ['<C-j>'] = actions.move_selection_next, ['<C-k>'] = actions.move_selection_previous,
                    ['<C-a>'] = actions.select_all, ['<C-o>'] = actions.send_selected_to_qflist + actions.open_qflist, ['<C-b>'] = actions.toggle_selection,
                    ['<C-d>'] = scroll_results(1), ['<C-u>'] = scroll_results(-1),
                    ['<C-e>'] = actions.preview_scrolling_down, ['<C-y>'] = actions.preview_scrolling_up,
                    ['<C-]>'] = actions.cycle_history_next, ['<C-p>'] = actions.cycle_history_prev,
                    ['<C-h>'] = actions.results_scrolling_left, ['<C-l>'] = actions.results_scrolling_right,
                },
            },
            preview = { hide_on_startup = false },
            vimgrep_arguments = { "rg", "--color=never", "--no-heading", "--with-filename", "--line-number", "--column", "--smart-case", },
            history = { path = vim.fn.stdpath('data') .. '/telescope_history', limit = 100, },
            generic_sorter = require('telescope').extensions.fzf.native_fzf_sorter, file_sorter = require('telescope').extensions.fzf.native_fzf_sorter,
        },
        extensions = {
            live_grep_args = {
                auto_quoting = true,
                mappings = {
                    i = {
                        ["<C-q>"] = lga_actions.quote_prompt(),
                        ["<C-f>"] = actions.to_fuzzy_refine,
                    },
                },
            },
        }
    })

    telescope.load_extension('fzf')
    telescope.load_extension('live_grep_args')

    -- vim.opt.laststatus = 3 TODO: this needs to be enabled only for some windows (telescope search)

    local builtin = require('telescope.builtin')
    local lga = require('telescope').extensions.live_grep_args

    vim.keymap.set('n', '<C-]>', function()
        if not check_dependencies({ 'rg', 'fd' }) then return end

        local dir = get_search_directory()
        builtin.find_files({
            cwd = dir,
            find_command = { 'fd', '--type', 'f' },
            entry_maker = highlight_entry(require('telescope.make_entry').gen_from_file({ cwd = dir }), entry_patterns),
        })
    end, { noremap = true, silent = true })

    vim.keymap.set('n', '<leader><C-]>', function()
        if not check_dependencies({ 'rg', 'fd' }) then return end

        local dir = vim.fn.expand('~/Documents')
        builtin.find_files({
            cwd = dir,
            find_command = { 'fd', '--type', 'f' },
            entry_maker = highlight_entry(require('telescope.make_entry').gen_from_file({ cwd = dir }), entry_patterns),
        })
    end, { noremap = true, silent = true })

    vim.keymap.set('n', '<C-p>', function()
        lga.live_grep_args({
            cwd = get_search_directory(),
            entry_maker = highlight_entry(
                require('telescope.make_entry').gen_from_vimgrep(),
                entry_patterns
            ),
        })
    end, { noremap = true, silent = true })
end -- telescope file search

do -- switch buffer by number ---------------------------------------
    function SwitchToBuffer(n)
        local buffers = vim.fn.getbufinfo({ buflisted = 1 })
        if n <= #buffers then
            vim.cmd('buffer ' .. buffers[n].bufnr)
        end
    end
    vim.keymap.set('n', '<leader>1', ':lua SwitchToBuffer(1)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>2', ':lua SwitchToBuffer(2)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>3', ':lua SwitchToBuffer(3)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>4', ':lua SwitchToBuffer(4)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>5', ':lua SwitchToBuffer(5)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>6', ':lua SwitchToBuffer(6)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>7', ':lua SwitchToBuffer(7)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>8', ':lua SwitchToBuffer(8)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>9', ':lua SwitchToBuffer(9)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>0', ':lua SwitchToBuffer(10)<CR>', { silent = true })
    vim.keymap.set('n', '<leader>-', ':lua SwitchToBuffer(11)<CR>', { silent = true })
end -- switch buffer by number

do -- highlight merge conflicted blocks -----------------------------
    local merge_conflict_group = vim.api.nvim_create_augroup('MergeConflictHighlight', { clear = true })
    local function setup_merge_conflict_highlight()
        vim.cmd([[syn region ConflictMarkerOurs start=/^<<<<<<< .*$/ end=/^\ze\(=======$\||||||||\)/]])
        vim.cmd([[syn region ConflictMarkerSeparator start=/^||||||| .*$/ end=/^\ze=======$/]])
        vim.cmd([[syn region ConflictMarkerTheirs start=/^\(=======$\||||||| |\)/ end=/^>>>>>>> .*$/]])
    end
    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
        group = merge_conflict_group,
        pattern = '*',
        callback = setup_merge_conflict_highlight,
    })
end -- highlight merge conflicted blocks

do -- git commands / mapping -----------------------------------------
    vim.api.nvim_create_user_command('Diff', 'GitGutterDiff', {})

    function GitCheckoutFromBranchesView()
        vim.cmd('normal! 0w"hy$')
        local branch = vim.fn.getreg('h')
        vim.cmd('Git checkout ' .. branch)
        vim.cmd('bd')
        vim.cmd('Git branch')
        vim.cmd('redraw!')
    end

    function GitCheckoutNewRemoteFromBranchesView()
        local line = vim.fn.getline('.')
        local remote, branch = line:match('^%s*([^/%s]+)/(.+)$')
        if not remote then
            return
        end
        vim.cmd('Git checkout -b ' .. branch .. ' ' .. remote .. '/' .. branch)
        vim.cmd('bd')
        vim.cmd('Git branch')
        vim.cmd('redraw!')
    end

    -- Show list of branches / remote branches (if inside git file, then close it first)
    vim.keymap.set('n', 'gb', ':Git branch<CR>')
    vim.keymap.set('n', 'grb', ':Git branch -r<CR>')

    vim.api.nvim_create_autocmd('FileType', { pattern = 'git', callback = function(a) vim.keymap.set('n', 'gb', ':bd<CR>:Git branch<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'git', callback = function(a) vim.keymap.set('n', 'grb', ':bd<CR>:Git branch -r<CR>', { buffer = a.buf }) end })

    -- Checkout commit
    vim.api.nvim_create_autocmd('FileType', { pattern = 'git', callback = function(a) vim.keymap.set('n', 'gc', ':lua GitCheckoutFromBranchesView()<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'git', callback = function(a) vim.keymap.set('n', 'grc', ':lua GitCheckoutNewRemoteFromBranchesView()<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'git', callback = function(a) vim.keymap.set('n', 'gd', ':GitDelete<CR>', { buffer = a.buf }) end })

    -- Fetch, Pull, Merge, Log
    vim.api.nvim_create_autocmd('FileType', { pattern = 'git', callback = function(a) vim.keymap.set('n', 'gm', '0w"hy$:exe \'Git merge \' . @h<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'git', callback = function(a) vim.keymap.set('n', 'gp', ':Git pull<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'fugitive', callback = function(a) vim.keymap.set('n', 'gp', ':Git pull<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'fugitive', callback = function(a) vim.keymap.set('n', 'gP', ':Git push<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'fugitive', callback = function(a) vim.keymap.set('n', 'gFP', ':Git push --force', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'fugitive', callback = function(a) vim.keymap.set('n', 'grp', ':Git fetch<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'fugitive', callback = function(a) vim.keymap.set('n', 'gl', ':Git log -500 --decorate<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'fugitive', callback = function(a) vim.keymap.set('n', 'cC', ':Git commit --no-verify<CR>', { buffer = a.buf }) end })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'fugitive', callback = function(a) vim.keymap.set('n', 'cA', ':Git commit --amend --no-verify<CR>', { buffer = a.buf }) end })

    vim.api.nvim_create_autocmd('FileType', {
        pattern = { 'git', 'fugitive', 'fugitiveblame' },
        callback = function(a)
            local function close_git_buffer()
                if vim.fn.winnr('$') == 1 and vim.fn.tabpagenr('$') == 1 then
                    vim.cmd.bdelete()
                else
                    vim.cmd.close()
                end
            end
            vim.keymap.set('n', 'q', close_git_buffer, { buffer = a.buf })
            vim.keymap.set('n', '<leader>q', close_git_buffer, { buffer = a.buf })
        end,
    })
    vim.api.nvim_create_autocmd('FileType', { pattern = 'qf', callback = function(a) vim.keymap.set('n', 'q', '<C-w>c', { buffer = a.buf }) end })

    -- highlight fugitive buffers (/.git//0)
    local function is_fugitive_object() local name = vim.api.nvim_buf_get_name(0) return name:match("^fugitive://") and not name:match("%.git//$") end
    vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, { callback = function() if is_fugitive_object() then vim.wo.winhighlight = "Normal:WarningBuffer" else vim.wo.winhighlight = "" end end, })

    -- switch pwd to git root when file is opened (after 100ms)
    vim.api.nvim_create_autocmd("BufEnter", {
        callback = function()
            vim.defer_fn(function()
                if vim.fn.FugitiveGitDir() ~= "" then
                    vim.cmd.Gcd()
                end
            end, 100)
        end,
    })

end -- git commands / mapping

do -- advanced LSP features -----------------------------------------
    local function goto_error_then_hint(goto_func)
        local pos = vim.api.nvim_win_get_cursor(0)
        goto_func( {severity=vim.diagnostic.severity.ERROR, wrap = true} )
        local pos2 = vim.api.nvim_win_get_cursor(0)
        local r1, c1 = pos[1], pos[2]
        local r2, c2 = pos2[1], pos2[2]
        local condition = r1 == r2 and c1 == c2
        if (condition) then
            goto_func( {wrap = true} )
        end
    end
    vim.keymap.set('n', '[g', function() goto_error_then_hint(vim.diagnostic.goto_prev) end, { silent = true })
    vim.keymap.set('n', ']g', function() goto_error_then_hint(vim.diagnostic.goto_next) end, { silent = true })

    vim.keymap.set('n', 'go', function()
        vim.diagnostic.enable(not vim.diagnostic.is_enabled())
    end, {})

    local function break_arguments()
        local line = vim.api.nvim_get_current_line()
        local new_lines = {}
        local current_line = ""
        local inside_parens = false

        for i = 1, #line do
            local char = line:sub(i, i)

            if char == "(" and not inside_parens then
                current_line = current_line .. char
                table.insert(new_lines, current_line)
                current_line = ""
                inside_parens = true
            elseif char == "," and inside_parens then
                current_line = current_line .. char
                table.insert(new_lines, current_line)
                current_line = ""
            elseif char == ")" and inside_parens then
                table.insert(new_lines, current_line)
                current_line = char
                inside_parens = false
            else
                current_line = current_line .. char
            end
        end

        table.insert(new_lines, current_line) -- add the last part
        local row = vim.api.nvim_win_get_cursor(0)[1]
        vim.api.nvim_buf_set_lines(0, row - 1, row, false, new_lines) -- replace current line with new lines
        vim.cmd("normal! V%=") -- auto-format
    end
    vim.keymap.set('n', '<leader>M', function() break_arguments() end, { silent = true })
end -- advanced LSP features

-- this might not be needed in nvim, but I added it for some reason
vim.cmd('set nocompatible')

-- remap go to definition for markdown
vim.api.nvim_create_autocmd('FileType', {
    pattern = 'markdown',
    callback = function()
        vim.keymap.set('n', '<leader>d', function()
            local line = vim.api.nvim_get_current_line()
            local col = vim.fn.col('.')
            for start_col, target, end_col in line:gmatch('()%[[^%]]+%]%(([^%)]+)%)()') do
                if col >= start_col and col <= end_col then
                    local path, fragment = target:match('^([^#]*)#(.*)$')
                    path = path or target
                    if path ~= '' then
                        vim.cmd('edit ' .. vim.fn.fnameescape(vim.fn.expand('%:p:h') .. '/' .. path))
                    end

                    if fragment and fragment ~= '' then
                        local title = vim.fn.escape(vim.uri_decode(fragment), '\\'):gsub('-', [[\m[- ]\V]])
                        local pattern = [[\m\c^#\+\s\+\V]] .. title .. [[\m$]]
                        local index = vim.fn.match(vim.api.nvim_buf_get_lines(0, 0, -1, false), pattern)
                        if index >= 0 then
                            if path == '' then
                                vim.cmd("normal! m'")
                            end
                            vim.api.nvim_win_set_cursor(0, { index + 1, 0 })
                            vim.cmd('normal! zv')
                        end
                    end
                    return
                end
            end
        end, { buffer = true, silent = true })
    end,
})

-- bufferline

vim.g.bufferline_echo = 1
vim.g.bufferline_modified = ''
vim.g.bufferline_show_bufnr = 0
vim.g.bufferline_show_bufpos = 1
vim.g.bufferline_inactive_highlight = 'StatusLineNC'
vim.g.bufferline_active_highlight = 'Search'
vim.g.bufferline_active_buffer_left = ''
vim.g.bufferline_active_buffer_right = ''
vim.g.bufferline_solo_highlight = 0
vim.g.bufferline_rotate = 2
vim.g.bufferline_custom_pattern_indicator = {
    {'*/angular/*/mobile/*',  'BufferLineType1'},
    {'*/angular/*/desktop/*', 'BufferLineType2'},
    {'*/frontend-client/*/mobile/*',  'BufferLineType3'},
    {'*/frontend-client/*/desktop/*', 'BufferLineType4'},
}

do -- nerd tree
    vim.g.NERDTreeShowHidden = 1
    vim.g.NERDTreeCustomOpenArgs = { file = { keepopen = '0' } }
    vim.g.NERDTreeWinSize = 60
    vim.g.NERDTreeRespectWildIgnore = 1
    vim.g.NERDTreeNodeDelimiter = vim.fn.nr2char(0xa0) -- https://github.com/preservim/nerdtree/issues/928
    vim.g.NERDTreeGitStatusIndicatorMapCustom = { Modified = 'm', Staged = 's', Untracked = 't', Renamed = 'r',
    Unmerged = 'n', Deleted = 'd', Dirty = 'x', Ignored = 'i', Clean = 'c', Unknown = 'u', }

    vim.opt.wildignore:append({ '*.pyc', '*.svn', '*.swp', '*.hg', '*.DS_Store' })

    vim.keymap.set('n', '<C-t>', ':NERDTreeRefreshRoot<CR>:NERDTreeFind<CR>')
    vim.keymap.set('n', '<leader><C-f>', ':NERDTreeVCS<CR>')
    vim.keymap.set('n', '<C-f>', ':NERDTreeToggle<CR>')

    vim.api.nvim_create_augroup('NerdTreeTabWidth', { clear = true })
    vim.api.nvim_create_autocmd('FileType', {
        group = 'NerdTreeTabWidth',
        pattern = 'nerdtree',
        callback = function(args)
            vim.opt_local.tabstop = 1
            vim.opt_local.shiftwidth = 1
            vim.opt_local.softtabstop = 1
            vim.opt_local.expandtab = false

            local function close_nerdtree()
                if vim.fn.winnr('$') == 1 and vim.fn.tabpagenr('$') == 1 then
                    vim.cmd.bdelete()
                else
                    vim.cmd.NERDTreeClose()
                end
            end
            vim.keymap.set('n', 'q', close_nerdtree, { buffer = args.buf })
            vim.keymap.set('n', '<leader>q', close_nerdtree, { buffer = args.buf })

            -- open menu immediately so nothing else interrupts it
            local menu_map = vim.fn.maparg(vim.g.NERDTreeMapMenu, 'n', false, true)
            menu_map.nowait = 1
            vim.fn.mapset(menu_map)
        end,
    })

    vim.api.nvim_create_autocmd('FileType', {
        pattern = 'nerdtree',
        once = true,
        callback = function()
            vim.cmd([[
            function! NERDTreeCopyPath()
            let @+ = g:NERDTreeFileNode.GetSelected().path.str()
            call nerdtree#echo('Copied path to clipboard')
            endfunction
            ]])
        end,
    })
end -- nerdtree

if vim.g.neovide then -- neovide ------------------------------------
    vim.g.neovide_pixel_geometry = "RGBH"
    vim.g.neovide_text_gamma = 0.85

    vim.g.neovide_cursor_antialiasing = true
    vim.g.neovide_cursor_trail_size = 0.2
    vim.g.neovide_cursor_animation_length = 0.02

    vim.g.neovide_position_animation_length = 0.15
    vim.g.neovide_scroll_animation_length = 0.1

    vim.g.neovide_progress_bar_enabled = true
    vim.g.neovide_progress_bar_height = 5.0
    vim.g.neovide_progress_bar_animation_speed = 200.0
    vim.g.neovide_progress_bar_hide_delay = 0.2

    -- remove bold highlights from yarosheme
    for _, group in ipairs(vim.fn.getcompletion("", "highlight")) do
        local hl = vim.api.nvim_get_hl(0, { name = group })
        if hl.bold then
            hl.bold = false
            vim.api.nvim_set_hl(0, group, hl)
        end
    end

    -- include path from bash
    local handle = io.popen('/bin/bash -lc \'printf "%s" "$PATH"\'')
    if handle then
        local path = handle:read("*a")
        handle:close()
        if path and path ~= "" then
            vim.env.PATH = path
        end
    end
end -- neovide

do -- setup lsp servers ------------------------------------------------
    vim.lsp.set_log_level("off") -- set log level off, so log files don't pile up

    vim.lsp.config('*', {
        flags = { debounce_text_changes = 1000 },
        capabilities = require('cmp_nvim_lsp').default_capabilities(vim.lsp.protocol.make_client_capabilities()),
    })

    local function enable_lsp(name, executable)
        if vim.fn.executable(executable or vim.lsp.config[name].cmd[1]) == 1 then
            vim.lsp.enable(name)
        end
    end

    -- work config
    if vim.fn.has('mac') == 1 then
        -- xcodebuild
        local ok, xcodebuild = pcall(require, 'xcodebuild')
        if ok and xcodebuild then
            xcodebuild.setup({ auto_save = false })
        end
    end -- if macos

    -- linter + downgrade errors to warnings
    local ok, lint = pcall(require, 'lint')
    if ok and lint then
        lint.linters_by_ft = {
            javascript = { "eslint" },
            typescript = { "eslint" },
            -- swift      = { "swiftlint" },
        }
        lint.linters.eslint = require("lint.util").wrap(lint.linters.eslint, function(diagnostic)
            if diagnostic.source and diagnostic.source:lower() == "eslint" then
                diagnostic.severity = vim.diagnostic.severity.WARN
            end
            return diagnostic
        end)
        lint.linters.swiftlint = require("lint.util").wrap(lint.linters.swiftlint, function(diagnostic)
            if diagnostic.source and diagnostic.source:lower() == "swiftlint" then
                diagnostic.severity = vim.diagnostic.severity.WARN
            end
            return diagnostic
        end)
    end

    -- php lsp (phpactor - free alternative with code actions)
    vim.lsp.config('phpactor', {
        cmd = { "phpactor", "language-server" },
        filetypes = { "php" },
        root_markers = { "composer.json", ".git" },
        workspace_required = true,
        init_options = {
            ["language_server_configuration.auto_config"] = false,
            ["language_server_phpstan.enabled"] = false,
            ["language_server_psalm.enabled"] = false,
        },
        handlers = {
            ["window/showMessage"] = function() end,
        },
    })
    enable_lsp('phpactor')

    -- angular lsp
    vim.lsp.config('ts_ls', {
        cmd = { vim.fn.expand("~/.serena/language_servers/static/rewrite-web-lsp/node_modules/.bin/typescript-language-server"), "--stdio" },
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
        init_options = {
            hostInfo = "neovim",
            tsserver = {
                path = vim.fn.expand("~/.serena/language_servers/static/rewrite-web-lsp/node_modules/typescript/lib/tsserver.js"),
            },
            preferences = {
                importModuleSpecifier = "non-relative",
                importModuleSpecifierPreference = "non-relative",
            },
        },
    })
    enable_lsp('ts_ls')

    vim.lsp.config('angularls', {
        cmd = function(dispatchers, config)
            local project_library_path = config.root_dir .. "/node_modules"
            return vim.lsp.rpc.start({ "ngserver", "--stdio", "--tsProbeLocations", project_library_path, "--ngProbeLocations", project_library_path }, dispatchers)
        end,
        filetypes = { "typescript", "typescriptreact", "html", "htmlangular" },
        root_markers = { "angular.json" },
        workspace_required = true,
    })
    enable_lsp('angularls', 'ngserver')

    -- vanilla html/js
    vim.lsp.config('html', {
        cmd = { 'vscode-html-language-server', '--stdio' },
        filetypes = { 'html' },
        root_markers = { 'package.json', '.git' },
        workspace_required = false,
        init_options = {
            provideFormatter = true,
            embeddedLanguages = {
                css = true,
                javascript = true,
            },
            configurationSection = { 'html', 'css', 'javascript' },
        },
    })
    enable_lsp('html')

    vim.lsp.config('rust_analyzer', {
        cmd = { "rust-analyzer" },
        filetypes = { "rust" },
        capabilities = { experimental = { serverStatusNotification = true } },
        root_dir = function(bufnr, on_dir)
            local filename = vim.api.nvim_buf_get_name(bufnr)
            local cargo_home = vim.env.CARGO_HOME or vim.fn.expand("~/.cargo")
            local rustup_home = vim.env.RUSTUP_HOME or vim.fn.expand("~/.rustup")
            for _, dir in ipairs({ cargo_home .. "/registry/src", cargo_home .. "/git/checkouts", rustup_home .. "/toolchains" }) do
                if filename ~= "" and vim.fs.relpath(dir, filename) then
                    local clients = vim.lsp.get_clients({ name = "rust_analyzer" })
                    local client = clients[#clients]
                    if client and client.root_dir then
                        return on_dir(client.root_dir)
                    end
                    break
                end
            end

            local cargo_crate_dir = vim.fs.root(bufnr, "Cargo.toml")
            if not cargo_crate_dir or vim.fn.executable("cargo") == 0 then
                return on_dir(cargo_crate_dir or vim.fs.root(bufnr, { "rust-project.json", ".git" }))
            end

            vim.system({ "cargo", "metadata", "--no-deps", "--format-version", "1", "--manifest-path", cargo_crate_dir .. "/Cargo.toml" },
                { text = true }, vim.schedule_wrap(function(result)
                    if result.code == 0 then
                        local ok, metadata = pcall(vim.json.decode, result.stdout)
                        if ok and type(metadata) == "table" and type(metadata.workspace_root) == "string" then
                            return on_dir(vim.fs.normalize(metadata.workspace_root))
                        end
                    end
                    on_dir(cargo_crate_dir)
                end))
        end,
    })
    enable_lsp('rust_analyzer')

    vim.lsp.config('ols', {
        cmd = { "ols" },
        filetypes = { "odin" },
        root_dir = function(bufnr, on_dir)
            local root = vim.fs.root(bufnr, { "ols.json", ".git" })
                or vim.fs.root(bufnr, function(name) return name:match("%.odin$") ~= nil end)
            if root then on_dir(root) end
        end,
    })
    enable_lsp('ols')

    local watcher = vim.uv.new_fs_event()
    local timer = vim.uv.new_timer()
    vim.lsp.config('clangd', {
        filetypes = { "c", "h", "cpp", "m", "objc", "objcpp" },
        cmd = { "clangd", "--clang-tidy=false" },
        root_markers = { ".clangd", ".clang-tidy", ".clang-format", "compile_commands.json", "compile_flags.txt", "configure.ac", ".git" },
        capabilities = {
            textDocument = { completion = { editsNearCursor = true } },
            offsetEncoding = { "utf-8", "utf-16" },
        },
        on_init = function(client, result)
            if result.offsetEncoding then
                client.offset_encoding = result.offsetEncoding
            end
        end,
        on_attach = function(client)
            if not client.config.root_dir then
                return
            end

            watcher:start(client.config.root_dir, {}, function(_, filename)
                if filename ~= "compile_commands.json" then
                    return
                end

                timer:stop()
                timer:start(100, 0, vim.schedule_wrap(function()
                    vim.cmd("lsp restart clangd")
                end))
            end)
        end,
    })
    enable_lsp('clangd')

    vim.lsp.config('lua_ls', {
        cmd = { "lua-language-server" },
        filetypes = { "lua" },
        root_markers = { ".luarc.json", ".luarc.jsonc", ".luacheckrc", ".stylua.toml", "stylua.toml", "selene.toml", "selene.yml", ".git" },
    })
    enable_lsp('lua_ls')

    vim.lsp.config('sourcekit', {
        cmd = { "sourcekit-lsp" },
        filetypes = { "swift" },
        root_dir = "/Users/iaroslav.erokhin/Documents/Check24/ios-pod-mobile-sim",
        capabilities = {
            workspace = { didChangeWatchedFiles = { dynamicRegistration = true } },
            textDocument = { diagnostic = { dynamicRegistration = true, relatedDocumentSupport = true } },
        },
    })
    enable_lsp('sourcekit')
end -- setup lsp servers

-- Setup float diagnostic windows behaviour
local function close_lsp_floats_if_not_in_float()
    local curwin = vim.api.nvim_get_current_win()
    if vim.api.nvim_win_get_config(curwin).relative ~= '' then
        return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        local ok, win = pcall(vim.api.nvim_buf_get_var, buf, 'lsp_floating_preview')
        if ok and type(win) == 'number' and vim.api.nvim_win_is_valid(win) and win ~= curwin then
            pcall(vim.api.nvim_win_close, win, true)
        end
    end
end
vim.api.nvim_create_augroup('CloseLspFloats', { clear = true })
vim.api.nvim_create_autocmd({ 'WinEnter', 'WinScrolled' }, {
    group = 'CloseLspFloats',
    callback = close_lsp_floats_if_not_in_float,
})

-- Code completion
local ELLIPSIS_CHAR = '…'
local MAX_LABEL_WIDTH = 80
local MIN_LABEL_WIDTH = 30

local cmp = require'cmp'
cmp.setup({
    completion = {
        autocomplete = false,
    },
    experimental = {
        ghost_text = false,
    },
    window = {
        completion = {
            winhighlight = "Normal:ColorColumn,CursorLine:Search,Search:None",
            scrollbar = false,
        },
        documentation = {
            col_offset = 1,
            side_padding = 0,
            winhighlight = "Normal:ColorColumn,FloatBorder:ColorColumn",
            max_width = 50,
            max_height = 80,
        },
    },
    formatting = {
        format = function(_, vim_item)
            local label = vim_item.abbr
            local truncated_label = vim.fn.strcharpart(label, 0, MAX_LABEL_WIDTH)
            if truncated_label ~= label then
                vim_item.abbr = truncated_label .. ELLIPSIS_CHAR
            elseif string.len(label) < MIN_LABEL_WIDTH then
                local padding = string.rep(' ', MIN_LABEL_WIDTH - string.len(label))
                vim_item.abbr = label .. padding
            end
            return vim_item
        end,
    },
    mapping = {
        ['<C-e>'] = cmp.mapping.abort(),
        ['<C-b>'] = cmp.mapping.scroll_docs(-4),
        ['<C-f>'] = cmp.mapping.scroll_docs(4),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<C-n>'] = cmp.mapping.select_next_item(),
        ['<C-p>'] = cmp.mapping.select_prev_item(),
        ['<CR>'] = cmp.mapping.confirm({ select = false }),
    },
    sources = {
        { name = 'nvim_lsp' },
        { name = 'buffer' },
        { name = 'path' },
        { name = 'cmdline' },
    },
})

-- Function to create and setup a new git branch with different local and remote names
vim.api.nvim_create_user_command('Branch', function()
    local current_branch = vim.fn.system("git rev-parse --abbrev-ref HEAD"):gsub("%s+", "")
    if current_branch ~= "master" and current_branch ~= "main" and current_branch ~= "development" then
        local choice = vim.fn.confirm("You are on '" .. current_branch .. "', not master, main or development. Continue?", "&Yes\n&No", 2)
        if choice ~= 1 then
            print("Branch creation cancelled")
            return
        end
    end
    vim.ui.input({ prompt = "Enter ticket number (e.g., TEMOSO-22524): " }, function(ticket)
        if not ticket or ticket == "" then
            print("Branch creation cancelled - no ticket number provided")
            return
        end
        vim.ui.input({ prompt = "Enter extra info for local branch: " }, function(extra_info)
            if not extra_info or extra_info == "" then
                print("Branch creation cancelled - no extra info provided")
                return
            end
            local local_branch = ticket .. "-" .. extra_info
            local remote_branch = ticket
            local commands = {
                "git checkout -b " .. local_branch,
                "git push origin HEAD:" .. remote_branch,
                "git branch --set-upstream-to=origin/" .. remote_branch
            }

            print("\n")
            for i, cmd in ipairs(commands) do
                print("Executing: " .. cmd)
                local result = vim.fn.system(cmd)

                if vim.v.shell_error ~= 0 then
                    print("Error executing command: " .. cmd)
                    print("Error output: " .. result)
                    return
                end
                if i == 1 then
                    print("Local branch created: " .. local_branch)
                elseif i == 2 then
                    print("Pushed to remote: " .. remote_branch)
                elseif i == 3 then
                    print("Upstream tracking set")
                end
            end
            print("Branch setup complete!")
        end)
    end)
end, { })

-- Function to pull a remote branch while specifying a custom name for the local branch
vim.api.nvim_create_user_command('BranchRemote', function()
    local function git(args)
        local result = vim.fn.system(vim.list_extend({ "git" }, args))
        return result, vim.v.shell_error
    end

    local status, status_error = git({ "status", "--porcelain" })
    if status_error ~= 0 then
        print("Error checking git status")
        print("Error output: " .. status)
        return
    end

    if status ~= "" then
        print("Branch checkout cancelled - working tree is not clean")
        print(status)
        return
    end

    vim.ui.input({ prompt = "Enter remote branch name (e.g., TEMOSO-22524): " }, function(remote_branch)
        if not remote_branch or remote_branch == "" then
            print("Branch checkout cancelled - no remote branch provided")
            return
        end

        vim.ui.input({ prompt = "Enter local branch name: ", default = remote_branch }, function(local_branch)
            if not local_branch or local_branch == "" then
                print("Branch checkout cancelled - no local branch provided")
                return
            end

            local _, branch_exists = git({ "show-ref", "--verify", "--quiet", "refs/heads/" .. local_branch })
            if branch_exists == 0 then
                print("Branch checkout cancelled - local branch already exists: " .. local_branch)
                return
            end

            local commands = {
                {
                    label = "Fetched remote branch",
                    args = { "fetch", "origin", "+refs/heads/" .. remote_branch .. ":refs/remotes/origin/" .. remote_branch }
                },
                {
                    label = "Checked out local branch: " .. local_branch,
                    args = { "checkout", "-b", local_branch, "origin/" .. remote_branch }
                },
                {
                    label = "Upstream tracking set to origin/" .. remote_branch,
                    args = { "branch", "--set-upstream-to=origin/" .. remote_branch, local_branch }
                }
            }

            print("\n")
            for _, command in ipairs(commands) do
                print("Executing: git " .. table.concat(command.args, " "))
                local result, error = git(command.args)

                if error ~= 0 then
                    print("Error executing command: git " .. table.concat(command.args, " "))
                    print("Error output: " .. result)
                    return
                end

                print(command.label)
            end

            print("Remote branch checkout complete!")
        end)
    end)
end, { })

-- Jump between mobile and desktop files of the same name
vim.api.nvim_create_user_command('WebJump', function()
    local current_file = vim.fn.expand('%:p')
    if current_file == '' then
        return
    end
    local filename = vim.fn.expand('%:t')
    local base_path = nil
    local target_platform = nil
    if current_file:find('/mobile/') then
        base_path = current_file:match('(.*)/mobile/')
        target_platform = 'desktop'
    elseif current_file:find('/desktop/') then
        base_path = current_file:match('(.*)/desktop/')
        target_platform = 'mobile'
    else
        return
    end
    local search_pattern = base_path .. '/' .. target_platform .. '/**/' .. filename
    local matches = vim.fn.glob(search_pattern, 0, 1)
    if #matches > 0 then
        vim.cmd('edit ' .. vim.fn.fnameescape(matches[1]))
    else
        print("Target file does not exist: " .. search_pattern)
    end
end, {})

-- Show git history of one file
vim.api.nvim_create_user_command('GitFileHistory', function(command_opts)
    local target_file = (command_opts.args and command_opts.args ~= '' and vim.fn.expand(command_opts.args)) or vim.fn.expand('%:p')
    if not target_file or target_file == '' then
        print("No file selected")
        return
    end

    local file_dir = vim.fn.fnamemodify(target_file, ':p:h')
    local git_root_lines = vim.fn.systemlist({ 'git', '-C', file_dir, 'rev-parse', '--show-toplevel' })
    if vim.v.shell_error ~= 0 or #git_root_lines == 0 then
        print("File not in a git repository")
        return
    end
    local git_root = vim.fn.fnamemodify(git_root_lines[1], ':p')
    target_file = vim.fn.fnamemodify(target_file, ':p')

    local relpath
    if string.sub(target_file, 1, #git_root + 1) == git_root .. '/' then
        relpath = string.sub(target_file, #git_root + 2)
    elseif target_file == git_root then
        relpath = vim.fn.fnamemodify(target_file, ':t')
    else
        relpath = target_file
    end

    local git_cmd = { 'git', '-C', git_root, 'log', '--follow', '-p', '-n', '100', '--', relpath }

    local output_lines = vim.fn.systemlist(git_cmd)
    local buf_handle = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_option(buf_handle, 'buftype', 'nofile')
    vim.api.nvim_buf_set_option(buf_handle, 'bufhidden', 'wipe')
    vim.api.nvim_buf_set_option(buf_handle, 'filetype', 'git')
    vim.api.nvim_buf_set_lines(buf_handle, 0, -1, false, output_lines)
    vim.api.nvim_set_current_buf(buf_handle)
end, { nargs = '?', complete = 'file' })

local function open_url(url)
    local sysname = vim.loop.os_uname().sysname
    if sysname == "Darwin" then
        vim.fn.jobstart({ "open", url }, { detach = true })
    elseif sysname == "Windows_NT" then
        vim.fn.jobstart({ "cmd", "/c", "start", "", url }, { detach = true })
    else
        vim.fn.jobstart({ "xdg-open", url }, { detach = true })
    end
end

-- Open URL under the cursor
vim.api.nvim_create_user_command('UrlOpen', function()
    local col = vim.api.nvim_win_get_cursor(0)[2] + 1
    local line = vim.api.nvim_get_current_line()

    for idx = col, 1, -1 do
        if line:sub(idx, idx) == 'h' then
            local url = line:sub(idx):match("^https?://[^%s<>\"'%)%]%}]+")
            if url and col < idx + #url then
                open_url(url)
                return
            end
        end
    end

    print("No URL found under the cursor.")
end, {})

-- Open jira ticket from nvim
vim.api.nvim_create_user_command('JiraOpen', function()
    local col = vim.api.nvim_win_get_cursor(0)[2]
    local line = vim.api.nvim_get_current_line()
    if line == '' then
        return
    end

    local idx = col + 1
    local len = #line
    if idx > len then
        idx = len
    end

    local ticket = nil

    while idx >= 1 do
        if line:sub(idx, idx) == 'T' then
            local m = line:match("TEMOSO%-%d+", idx)
            if m then
                ticket = m
                break
            end
        end
        idx = idx - 1
    end

    if not ticket then
        print("No TEMOSO ticket found on this line.")
        return
    end

    local url = "https://c24-mobilfunk.atlassian.net/browse/" .. ticket

    open_url(url)
end, {})

-- Open a Bitbucket pull request for the current branch's upstream
vim.api.nvim_create_user_command('PRCreate', function()
    local git_root = vim.trim(vim.fn.system({ 'git', 'rev-parse', '--show-toplevel' }))
    if vim.v.shell_error ~= 0 or not git_root:find('mftravel-mono', 1, true) then
        vim.notify('PRCreate: Run this from the mftravel-mono Git repository.', vim.log.levels.ERROR)
        return
    end

    local upstream = vim.trim(vim.fn.system({ 'git', 'rev-parse', '--abbrev-ref', '@{upstream}' }))
    local branch = upstream:match('^[^/]+/(.+)$')
    if vim.v.shell_error ~= 0 or not branch then
        vim.notify('PRCreate: The current branch has no remote upstream.', vim.log.levels.ERROR)
        return
    end

    open_url('https://bitbucket.org/check24/mftravel-mono/pull-requests/new?source=' .. vim.uri_encode(branch))
end, {})

-- Delete local branch
vim.api.nvim_create_user_command('GitDelete', function()
    if vim.bo.filetype ~= 'git' then
        return
    end

    local line = vim.api.nvim_get_current_line()
    if not line or line == '' then
        return
    end

    -- currently checked out branch
    if line:match("^%s*%*") then
        print("Can not delete currently checked out branch.")
        return
    end

    -- strip leading whitespace
    line = line:gsub("^%s*", "")
    local branch = line

    if branch:match("^origin/") then
        print("This command can only delete local branches")
        return
    end

    local answer = vim.fn.input("Delete branch '" .. branch .. "' in '" .. vim.fn["FugitiveWorkTree"]() .. "'? [y/N]: ")
    vim.api.nvim_echo({{""}}, false, {})
    vim.cmd("redraw")

    if answer ~= 'y' then
        vim.api.nvim_echo({{"Cancelled."}}, false, {})
        vim.cmd("redraw")
        return
    end

    vim.cmd("Git branch -D " .. vim.fn.fnameescape(branch))
end, {})

-- Trim trailing spaces on selected lines
vim.api.nvim_create_user_command('Trim', function(opts)
  vim.cmd(opts.line1 .. ',' .. opts.line2 .. 's/\\s\\+$//e')
end, { range = true })

-- Align selected lines by inserted query
vim.api.nvim_create_user_command('AlignByQuery', function(opts)
    local start_line = opts.line1
    local end_line = opts.line2

    if start_line == 0 or end_line == 0 or start_line > end_line then
        print("Error: Invalid visual selection")
        return
    end

    vim.ui.input({ prompt = "Query to align by: " }, function(query)
        if not query or query == "" then
            return
        end

        if #query > 200 then
            print(" -> Error: Query too long (max 200 chars)")
            return
        end

        local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
        local positions = {}
        local max_length = 0
        local non_empty_count = 0

        for i, line in ipairs(lines) do
            if not line:match("^%s*$") then
                non_empty_count = non_empty_count + 1
                local pos = string.find(line, query, 1, true)

                if not pos then
                    print(" -> Error: Query not found in line " .. (start_line + i - 1))
                    return
                end

                local before = string.sub(line, 1, pos - 1):gsub("(%S)%s+$", "%1")
                local after = string.sub(line, pos)
                local length = vim.fn.strwidth(before)
                positions[i] = { before = before, after = after, length = length }

                if length > max_length then
                    max_length = length
                end
            end
        end

        if non_empty_count < 2 then
            print(" -> Error: Must select at least 2 non-empty lines")
            return
        end

        for i, _ in ipairs(lines) do
            local info = positions[i]
            if info then
                local extra_space = query == " " and 0 or 1
                local spaces = string.rep(" ", max_length - info.length + extra_space)
                lines[i] = info.before .. spaces .. info.after
            end
        end

        vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, lines)
    end)
end, { range = true })

-- Populate quickfix
local function quickfix_from_command(command)
    local output = vim.trim(vim.fn.system(command))
    vim.fn.setqflist({}, 'r', { lines = vim.split(output, '\n', { plain = true }), efm = "%f:%l:%c %m" })
    vim.cmd('copen')
end

vim.keymap.set('n', '<leader>f', function()
    local ok, command = pcall(vim.fn.input, "Command for quickfix: ")
    if ok and command ~= "" then
        quickfix_from_command(command)
    end
end, { noremap = true, silent = true })

vim.keymap.set('n', '<leader>F', function()
    local command = vim.fn.input('Lua for quickfix: ')
    local result = load('return ' .. command)()
    vim.fn.setqflist({}, 'r', { lines = vim.split(vim.inspect(result), '\n') })
    vim.cmd.copen()
end, { noremap = true, silent = true })

-- Jump to task when cursor is over huid
local function open_task_under_cursor()
    local task_dir, pat = "tasks", "%d%d%d%d%d%d%d%d%-%d%d%d%d%d%d"
    local line = vim.api.nvim_get_current_line()
    local col = vim.api.nvim_win_get_cursor(0)[2] + 1 -- 1-based

    local huid, s = nil, 1
    while true do
        local a, b = line:find(pat, s)
        if not a then break end
        if a <= col and col <= b then huid = line:sub(a, b); break end
        s = b + 1
    end
    if not huid then return vim.notify("No HUID under cursor", vim.log.levels.WARN) end

    local path = string.format("%s/%s/%s/task.md", vim.fn.getcwd(), task_dir, huid)
    if vim.fn.filereadable(path) == 0 then
        return vim.notify("Task file not found: " .. path, vim.log.levels.ERROR)
    end

    local old = vim.o.splitright
    vim.o.splitright = true
    vim.cmd("vsplit " .. vim.fn.fnameescape(path))
    vim.o.splitright = old
end

-- convert todo into a task
local function todo_to_task()
    local line = vim.api.nvim_get_current_line()
    local huid = os.date("%Y%m%d-%H%M%S")

    local title, tags, new_line = "", "", nil
    do
        local a, b, tag, desc = line:find("//%s*TODO%s*%(([^)]+)%)%s*:%s*(.+)")
        if not a then a, b, desc = line:find("//%s*TODO%s*:%s*(.+)") end
        if a then
            title = desc:gsub("^%s+", ""):gsub("%s+$", "")
            tags = tag and (" " .. tag:lower()) or ""
            new_line = line:sub(1, a - 1) .. ("// TASK(" .. huid .. ")") .. line:sub(b + 1)
        end
    end

    local dir = ("%s/tasks/%s"):format(vim.fn.getcwd(), huid)
    local path = dir .. "/task.md"
    if vim.fn.filereadable(path) == 1 then
        return vim.notify("Refusing to overwrite: " .. path, vim.log.levels.ERROR)
    end

    vim.fn.mkdir(dir, "p")
    local f, err = io.open(path, "w")
    if not f then return vim.notify("Failed to write: " .. (err or path), vim.log.levels.ERROR) end
    f:write(("# %s\n\n- STATUS: OPEN\n- PRIORITY: 20\n- TAGS:%s\n\n"):format(title, tags))
    f:close()

    if new_line then
        vim.api.nvim_set_current_line(new_line)
    end

    local old = vim.o.splitright
    vim.o.splitright = true
    vim.cmd("vsplit " .. vim.fn.fnameescape(path))
    vim.o.splitright = old
end

-- Find references to task and populate qf
local function task_find_from_current_buffer()
    local path = vim.api.nvim_buf_get_name(0)
    local huid = path:match("/tasks/(%d%d%d%d%d%d%d%d%-%d%d%d%d%d%d)/")
    if not huid then return vim.notify("Not a /tasks/<huid>/ buffer", vim.log.levels.WARN) end
    quickfix_from_command("replace " .. huid .. " -n -s")
end

-- Task commands
local function task_title_print_limit() return math.min(100, vim.api.nvim_win_get_width(0)-80) end
vim.keymap.set("n", "<leader>tg", open_task_under_cursor)
vim.keymap.set("n", "<leader>tp", task_find_from_current_buffer)
vim.keymap.set("n", "<leader>tn", todo_to_task)

vim.keymap.set('n', '<leader>tl', function()
    local path = vim.api.nvim_buf_get_name(0)
    local huid = path:match("/tasks/(%d%d%d%d%d%d%d%d%-%d%d%d%d%d%d)/")
    vim.cmd("Git log --all --grep='" .. huid .."'")
end, { noremap = true, silent = true})

vim.keymap.set('n', '<leader>tf', function()
    vim.cmd('copen ' .. math.floor(vim.api.nvim_list_uis()[1].height * 0.4))
    quickfix_from_command('task ls -t ' .. vim.fn.input("Tag for searching tasks: ") .. ' -f ' .. task_title_print_limit())
    vim.api.nvim_feedkeys('f|;ll', 'n', false)
end, { noremap = true, silent = true })

vim.keymap.set('n', '<leader>tr', function()
    vim.cmd('copen ' .. math.floor(vim.api.nvim_list_uis()[1].height * 0.6))
    quickfix_from_command('task ls' .. ' -f ' .. task_title_print_limit())
    vim.api.nvim_feedkeys('f|;ll', 'n', false)
end, { noremap = true, silent = true })

vim.keymap.set('n', '<leader>te', function()
    vim.cmd('copen ' .. math.floor(vim.api.nvim_list_uis()[1].height * 0.6))
    quickfix_from_command('task ls -c' .. ' -f ' .. task_title_print_limit())
    vim.api.nvim_feedkeys('f|;ll', 'n', false)
end, { noremap = true, silent = true })

-- Check if work repo
local function is_work_repo()
    return vim.fn.expand("%:p"):find("/Documents/Check24/", 1, true) ~= nil
end

-- Ticket number insert in the git commit
vim.api.nvim_create_autocmd("FileType", {
    pattern = "gitcommit",
    callback = function()
        if is_work_repo() then
            vim.cmd([[command! Ticket execute 'keeppatterns normal! /TEMOSO<CR>veee"qygg"qpI[<Esc>A] ']])
        else
            vim.cmd([[command! Ticket execute 'keeppatterns normal! gg0"+Pa] <Esc>I[<Esc>A']])
        end
        vim.keymap.set("n", "T", "<Cmd>Ticket<CR>A", { buffer = true })
    end,
})
