-- local dev
-- vim.opt.rtp:prepend("")
vim.pack.add({
	"https://github.com/jwllzp/themer",
})

require("themer").setup({
	highlights_variant = "semantic",
	transparent = true,
})

vim.cmd.colorscheme("themer")
