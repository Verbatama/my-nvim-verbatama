-- nvim-tree convenience mappings: fokus / reveal file tanpa mouse
-- Tambahkan ke init.lua (atau simpan sebagai lua/nvim-tree-mappings.lua dan require dari init.lua)

-- Toggle explorer (jika belum ada)
vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { noremap = true, silent = true, desc = "Toggle NvimTree" })

-- Fokus explorer (jika sudah terbuka) tanpa menutup buffer saat ini
vim.keymap.set("n", "<leader>E", ":NvimTreeFocus<CR>", { noremap = true, silent = true, desc = ";Focus NvimTree" })

-- Reveal current file in explorer (buka explorer jika perlu, fokus & highlight file)
vim.keymap.set("n", "<leader>f", ":NvimTreeFindFile<CR>", { noremap = true, silent = true, desc = "Reveal file in NvimTree" })

-- Optional: cepat pindah jendela (Vim built-in)
vim.keymap.set("n", "<C-h>", "<C-w>h", { noremap = true, silent = true, desc = "Window left" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { noremap = true, silent = true, desc = "Window right" })
