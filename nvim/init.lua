-- init.lua — Customized: added additional colorschemes and show LSP clients in lualine
-- Note: I only added the requested plugins (tokyonight, gruvbox, rose-pine, catppuccin)
-- and added an LSP component to lualine. Other configuration left as-is.

vim.g.mapleader = ","

-- Ensure lazy.nvim on runtimepath
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
vim.opt.rtp:prepend(lazypath)

-- Plugins
require("lazy").setup({
  { "nvim-lua/plenary.nvim" },
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },
  { "neovim/nvim-lspconfig" },
  { "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },
  },
  { "windwp/nvim-autopairs" },
  { "folke/which-key.nvim" },
  { "stevearc/overseer.nvim" },

  -- icons and UI
  { "nvim-tree/nvim-web-devicons" },
  { "nvim-tree/nvim-tree.lua" },
  { "akinsho/bufferline.nvim", dependencies = "nvim-tree/nvim-web-devicons" },
  { "nvim-lualine/lualine.nvim", dependencies = "nvim-tree/nvim-web-devicons" },

  -- themes (added as requested)
  { "EdenEast/nightfox.nvim" },            -- already used (dayfox)
  { "folke/tokyonight.nvim" },             -- tokyonight
  { "morhetz/gruvbox" },                   -- gruvbox
  { "rose-pine/neovim" },                  -- rose-pine
  { "catppuccin/nvim", name = "catppuccin" }, -- catppuccin

	{
  "williamboman/mason.nvim",
  config = function()
    require("mason").setup()
  end,
},
{
  "williamboman/mason-lspconfig.nvim",
  dependencies = { "neovim/nvim-lspconfig" },
  config = function()
    require("mason-lspconfig").setup({
      ensure_installed = { "pyright", "gopls", "lua_ls", "clangd","jdtls"}, -- server otomatis diinstall
      automatic_installation = true,
    })
  end,
},{
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local conform = require("conform")
      conform.setup({
        formatters_by_ft = {
          lua = { "stylua" },
          python = { "black" },
          javascript = { "prettier" },
          typescript = { "prettier" },
          html = { "prettier" },
          css = { "prettier" },
          c = { "clang-format" },
          cpp = { "clang-format" },
          go = { "gofmt" },
          java = { "google-java-format" },
        },
      })

      vim.keymap.set("n", "<leader>l", function()
        conform.format({ async = true, lsp_fallback = true })
      end, { desc = "Format file" })

      vim.keymap.set("v", "<leader>l", function()
        conform.format({ async = true, lsp_fallback = true, range = true })
      end, { desc = "Format selection" })
    end,
  },
})



local lspconfig = require("lspconfig")
local util = require("lspconfig.util")

lspconfig.jdtls.setup {
  cmd = {
    "jdtls",
    "-configuration", vim.fn.stdpath("cache") .. "/jdtls/config",
    "-data", vim.fn.stdpath("cache") .. "/jdtls/workspace",
  },
  root_dir = function(fname)
    return util.root_pattern("pom.xml", "build.gradle", ".git")(fname)
      or vim.fn.getcwd() -- fallback ke folder aktif
  end,
}


-- Safe requires
local ok_webicons, webicons = pcall(require, "nvim-web-devicons")
local ok_nightfox, nightfox = pcall(require, "nightfox")
local ok_treesitter, treesitter = pcall(require, "nvim-treesitter.configs")
local ok_cmp, cmp = pcall(require, "cmp")
local ok_cmp_apairs, cmp_autopairs = pcall(require, "nvim-autopairs.completion.cmp")
local ok_apairs, autopairs = pcall(require, "nvim-autopairs")
local ok_which, which_key = pcall(require, "which-key")
local ok_overseer, overseer = pcall(require, "overseer")
local ok_bufferline, bufferline = pcall(require, "bufferline")
local ok_lualine, lualine = pcall(require, "lualine")
local ok_nvimtree, nvimtree = pcall(require, "nvim-tree")
local ok_lspconfig, lspconfig = pcall(require, "lspconfig")


-- ========== Basic UI & line-number fixes (ver9 style) ==========
vim.o.termguicolors = true
vim.o.background = "light"
-- Use absolute numbers (no relative) to avoid duplicate/odd numbering
vim.wo.number = true
vim.wo.relativenumber = false
vim.wo.numberwidth = 4
vim.wo.foldcolumn = "0"
vim.wo.signcolumn = "yes"
vim.o.wrap = false

vim.o.clipboard = "unnamedplus"
vim.o.updatetime = 300
vim.o.splitright = true
vim.o.splitbelow = true

-- ========== Colorscheme (dayfox) ==========
if ok_nightfox then
  nightfox.setup({
    options = { transparent = false, terminal_colors = true, dim_inactive = false },
    styles = { comments = "italic", keywords = "bold" },
  })
  pcall(vim.cmd, "colorscheme catppuccin-mocha")
end

-- ========== web-devicons early setup ==========
if ok_webicons then
  pcall(webicons.setup, { default = true })
end

-- ========== Treesitter ==========
if ok_treesitter then
  treesitter.setup({
    ensure_installed = { "lua", "python", "javascript", "typescript", "go", "java","cpp"},
    highlight = { enable = true },
    indent = { enable = true },
  })
end

-- ========== nvim-tree ==========
if ok_nvimtree then
  nvimtree.setup({
    disable_netrw = true,
    hijack_netrw = true,
    update_cwd = true,
    view = { width = 30, side = "left" },
    renderer = { icons = { show = { file = true, folder = true, git = true } } },
  })
end

-- ========== bufferline (lebih menarik) ==========
if ok_bufferline then
  bufferline.setup({
    options = {
      numbers = "none",                    -- hilangkan nomor buffer
      close_command = "bdelete! %d",       -- close buffer dengan perintah
      right_mouse_command = "bdelete! %d",
      left_mouse_command = "buffer %d",
      middle_mouse_command = nil,
      indicator = { style = "icon", icon = "▎" }, -- indikator tipis vertikal
      buffer_close_icon = "✖",               -- icon buffer close
      modified_icon = "●",                 -- icon modified
      close_icon = "",                    -- close icon di kanan
      left_trunc_marker = "",
      right_trunc_marker = "",
      max_name_length = 25,
      max_prefix_length = 15,
      tab_size = 20,
      diagnostics = "nvim_lsp",            -- LSP diagnostic di buffer
      show_buffer_icons = true,            -- icon tiap file
      show_buffer_close_icons = true,
      show_close_icon = false,             -- hide close icon utama
      show_tab_indicators = true,
      persist_buffer_sort = true,
      separator_style = "slant",           -- thin → slant lebih dinamis
      enforce_regular_tabs = false,
      always_show_bufferline = true,
      offsets = {
        { filetype = "NvimTree", text = "File Explorer", text_align = "center", padding = 1 },
      },
      hover = { enabled = true, delay = 200, reveal = {'close'} }, -- hover efek keren
    },
  })
end


-- ========== lualine (dark palette, no white) with LSP client display ==========
if ok_lualine then
  local fg = "#cdd6f4"
  local my_lualine_theme = {
    normal = { a = { fg = fg, bg = "#6c71c4", gui = "bold" }, b = { fg = fg, bg = "#2a313c" }, c = { fg = fg, bg = "#1f2430" } },
    insert = { a = { fg = fg, bg = "#4caf50", gui = "bold" }, b = { fg = fg, bg = "#2a313c" }, c = { fg = fg, bg = "#1f2430" } },
    visual = { a = { fg = fg, bg = "#b58900", gui = "bold" }, b = { fg = fg, bg = "#2a313c" }, c = { fg = fg, bg = "#1f2430" } },
    replace = { a = { fg = fg, bg = "#e46876", gui = "bold" }, b = { fg = fg, bg = "#2a313c" }, c = { fg = fg, bg = "#1f2430" } },
    command = { a = { fg = fg, bg = "#268bd2", gui = "bold" }, b = { fg = fg, bg = "#2a313c" }, c = { fg = fg, bg = "#1f2430" } },
    inactive = { a = { fg = fg, bg = "#1f2430" }, b = { fg = fg, bg = "#1f2430" }, c = { fg = fg, bg = "#1f2430" } },
  }

  -- component to show active LSP clients for current buffer
  local lsp_clients_component = function()
    local clients = vim.lsp.get_active_clients({ bufnr = 0 })
    if not clients or vim.tbl_isempty(clients) then
      return "No LSP"
    end
    local names = {}
    for _, c in ipairs(clients) do
      if c.name then table.insert(names, c.name) end
    end
    return table.concat(names, ", ")
  end

  lualine.setup({
    options = {
      theme = my_lualine_theme,
      icons_enabled = true,
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
      globalstatus = true,
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch", "diff" },
      lualine_c = { { "filename", path = 1 } },
      lualine_x = {
        { lsp_clients_component, icon = "", color = { fg = fg, bg = "#1f2430" } },
        "encoding",
        "fileformat",
        "filetype"
      },
      lualine_y = { "progress" },
      lualine_z = {
        "location",
        {
          function()
            return " " .. os.date("%d %b") .. " |  " .. os.date("%H:%M:%S")
          end,
          color = { fg = fg, bg = "#1f2430" },
        },
      },
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = { "filename" },
      lualine_x = { "location" },
      lualine_y = {},
      lualine_z = {},
    },
  })

  -- Update jam setiap detik
  local timer = vim.loop.new_timer()
  timer:start(0, 1000, vim.schedule_wrap(function()
    vim.cmd("redrawstatus")
  end))
end
  -- ========== completion & autopairs ==========
if ok_cmp then
  local cmp_nvim_lsp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  if cmp_nvim_lsp_ok and cmp_nvim_lsp and cmp_nvim_lsp.default_capabilities then
    capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
  elseif cmp_nvim_lsp_ok and cmp_nvim_lsp and cmp_nvim_lsp.update_capabilities then
    capabilities = cmp_nvim_lsp.update_capabilities(capabilities)
  end

  cmp.setup({
    mapping = cmp.mapping.preset.insert({
      ["<CR>"] = cmp.mapping.confirm({ select = true }),
      ["<S-CR>"] = function(fallback)                    -- Alt+Enter buat newline biasa
      cmp.abort()
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<CR>", true, true, true), "n", true)
    end,
      ["<End>"] = function(fallback)
  if cmp.visible() then
    cmp.abort()  -- tutup popup completion
  end
  fallback()      -- lanjut fungsi End normal
end,
      ["<C-Space>"] = cmp.mapping.complete(),
      ["<Tab>"] = cmp.mapping.select_next_item(),
      ["<S-Tab>"] = cmp.mapping.select_prev_item(),
    }),
    sources = {
      { name = "nvim_lsp" },
      { name = "buffer" },
      { name = "path" },
    },
  })

  if ok_apairs then
    autopairs.setup({ check_ts = true, disable_filetype = { "TelescopePrompt", "vim" } })
  end

  if ok_cmp_apairs and cmp_autopairs and cmp then
    cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
  end
end

 -- ================== Run Current File in Floating Terminal ==================
function _G.run_current_file()
    local ft = vim.bo.filetype
    local file = vim.fn.expand("%:p")
    if file == "" then
        vim.notify("No file to run", vim.log.levels.WARN)
        return
    end

    -- Tentukan command berdasarkan filetype
    local cmd
    if ft == "python" then
        cmd = (vim.fn.executable("python3") == 1) and { "python3", file } or { "python", file }
    elseif ft == "lua" then
        cmd = { "lua", file }
    elseif ft == "javascript" then
        cmd = { "node", file }
    elseif ft == "typescript" then
        cmd = { "ts-node", file }
    elseif ft == "go" then
        cmd = { "go", "run", file }
    elseif ft == "java" then
        local classname = vim.fn.fnamemodify(file, ":t:r")
        local dir = vim.fn.fnamemodify(file, ":h")
        cmd = { "bash", "-lc", "javac " .. vim.fn.shellescape(file) .. " && java -cp " .. vim.fn.shellescape(dir) .. " " .. classname }
    elseif ft == "sh" or ft == "bash" then
        cmd = { "bash", file }
    elseif ft == "c" then
	local output = "/tmp/a.out"	
	cmd = {"bash", "-c", "gcc " .. vim.fn.shellescape(file) .. " -o " .. output .. " && " .. output}
    elseif ft == "cpp" then
	local output = "/tmp/" .. vim.fn.expand("%:t:r") 
	cmd = {"bash", "-c", "g++ " .. vim.fn.shellescape(file) .. " -o " .. output .. " && " .. output}
    else
        cmd = { "cat", file }
    end

    -- Buat floating terminal
    local bufnr = vim.api.nvim_create_buf(false, true)
    local width = math.max(80, math.floor(vim.o.columns * 0.8))
    local height = math.max(12, math.floor(vim.o.lines * 0.6))
    local row = math.floor((vim.o.lines - height) / 2)
    local col = math.floor((vim.o.columns - width) / 2)

    local win = vim.api.nvim_open_win(bufnr, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
    })

    vim.api.nvim_set_current_win(win)
    vim.api.nvim_buf_set_option(bufnr, "bufhidden", "wipe")
    vim.api.nvim_buf_set_option(bufnr, "filetype", "terminal")

    -- Keymaps
    vim.api.nvim_buf_set_keymap(bufnr, "n", "q", "<cmd>close<CR>", { noremap = true, silent = true })
    vim.api.nvim_buf_set_keymap(bufnr, "t", "<C-c>", "<C-\\><C-n><cmd>stopinsert<CR>", { noremap = true, silent = true })

    -- Jalankan command di floating terminal
    local term_opts = {
        cwd = vim.fn.fnamemodify(file, ":h"),
        on_exit = function(_, exit_code, _)
            vim.schedule(function()
                if not vim.api.nvim_buf_is_valid(bufnr) then return end
                local prev_mod = vim.api.nvim_buf_get_option(bufnr, "modifiable")
                vim.api.nvim_buf_set_option(bufnr, "modifiable", true)
                vim.api.nvim_buf_set_lines(bufnr, -1, -1, false, { "", "[Process exited " .. tostring(exit_code) .. "] (press q to close)" })
                vim.api.nvim_buf_set_option(bufnr, "modifiable", prev_mod)
            end)
        end,
    }

    vim.fn.termopen(cmd, term_opts)
    vim.cmd("startinsert")

    -- Opsional: jalankan Overseer di background jika tersedia
    local ok_overseer, overseer = pcall(require, "overseer")
    if ok_overseer and type(overseer.new_task) == "function" then
        local task_opts = { name = "Run " .. vim.fn.fnamemodify(file, ":t"), cmd = cmd, strategy = "terminal", close_on_exit = false }
        local task = overseer.new_task(task_opts)
        if task and type(task.start) == "function" then task:start() end
    end
end


-- ========== Keymaps & which-key ==========
-- Restore <leader>w to previous behavior (save file)
if ok_which then
  which_key.setup({})
  which_key.register({
    ["<leader>"] = {
      f = { ":Telescope find_files<CR>", "Find File" },
      g = { ":Telescope live_grep<CR>", "Grep in project" },
      b = { ":Telescope buffers<CR>", "List buffers" },
      h = { ":Telescope help_tags<CR>", "Help tags" },
      e = { ":NvimTreeToggle<CR>", "Explorer (NvimTree)" },
      r = { ':lua _G.run_current_file()<CR>', "Run current file" },
      s = { ":w<CR>:source %<CR>", "Reload init.lua" },
      w = { ":w<CR>", "Save file" },        -- restored mapping ,w -> :w
      q = { ":q<CR>", "Quit" },
    },
  })
else
  vim.keymap.set("n", "<leader>r", function() _G.run_current_file() end, { noremap = true, silent = true })
  vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { noremap = true, silent = true })
  vim.keymap.set("n", "<leader>s", ":w<CR>:source %<CR>", { noremap = true, silent = true })
  vim.keymap.set("n", "<leader>w", ":w<CR>", { noremap = true, silent = true }) -- restored mapping
end

vim.api.nvim_create_user_command("RF", function(opts)
  local old = vim.fn.expand("%:p")
  local new = opts.args
  if new == "" then
    print("⚠️  Kasih nama baru, misal: :RenameFile script.py")
    return
  end
  vim.cmd("write")  -- save dulu
  os.rename(old, vim.fn.fnamemodify(old, ":h") .. "/" .. new)
  vim.cmd("edit " .. new)
  vim.cmd("bdelete " .. vim.fn.bufnr(old))
  print(" File renamed to " .. new)
end, { nargs = 1, complete = "file" })


-- Bufferline nav
if ok_bufferline then
  vim.keymap.set("n", "<S-h>", ":BufferLineCyclePrev<CR>", { noremap = true, silent = true })
  vim.keymap.set("n", "<S-l>", ":BufferLineCycleNext<CR>", { noremap = true, silent = true })
  vim.keymap.set("n", "<leader>bd", ":bdelete!<CR>", { noremap = true, silent = true })
end

-- Run file mapping
vim.api.nvim_set_keymap("n", "<F5>", ":lua _G.run_current_file()<CR>", { noremap = true, silent = true })
vim.api.nvim_create_user_command("RunCurrentFile", function() _G.run_current_file() end, {})

-- End of init.lua
