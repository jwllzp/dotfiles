vim.keymap.set("i", "jk", "<Esc>")
vim.keymap.set("n", "<leader>]", ":lnext <Cr>")
vim.keymap.set("n", "<leader>[", ":lprev <Cr>")
vim.keymap.set("n", "]q", ":cnext <Cr>")
vim.keymap.set("n", "[q", ":cprev <Cr>")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")
vim.keymap.set("n", "<C-l>", "<C-w>l")
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("i", "<C-j>", "<Esc><C-w>j")
vim.keymap.set("i", "<C-k>", "<Esc><C-w>k")
vim.keymap.set("i", "<C-l>", "<Esc><C-w>l")
vim.keymap.set("i", "<C-h>", "<Esc><C-w>h")
vim.keymap.set("n", "gs", function()
	require("gitsigns").setqflist("all", {}, function()
		local seen, files = {}, {}
		for _, item in ipairs(vim.fn.getqflist()) do
			if not seen[item.bufnr] then
				seen[item.bufnr] = true
				table.insert(files, { bufnr = item.bufnr, lnum = item.lnum, col = item.col, text = "changed" })
			end
		end
		vim.fn.setqflist({}, "r", { title = "Git changed files", items = files })
		if #files > 0 then
			vim.cmd.cfirst()
		else
			print("No hunks available")
		end
	end)
end, { desc = "Git hunks to quickfix" })
require("keymaps.file_copy").setup()
