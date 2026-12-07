vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/j-hui/fidget.nvim",
})

require("fidget").setup({
	progress = {
		suppress_on_insert = true,
		display = {
			render_limit = 1,
		},
	},
	notification = {
		window = {
			winblend = 0,
		},
	},
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc, noremap = true })
		end
		local window_opts = { border = "rounded" }
		local telescope = require("telescope.builtin")
		map("gd", telescope.lsp_definitions, "[G]oto [D]efinition")
		map("grr", telescope.lsp_references, "[G]oto [R]eferences")
		map("gri", telescope.lsp_implementations, "[G]oto [I]mplementation")
		map("<leader>ds", function()
			telescope.lsp_document_symbols({ symbol_width = 60 })
		end, "[D]ocument [S]ymbols")
		map("<leader>ws", telescope.lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")
		map("grt", telescope.lsp_type_definitions, "[T]ype [D]efinitions")
		map("K", function()
			vim.lsp.buf.hover(window_opts)
		end, "Hover Documentation")
		map("H", function()
			vim.lsp.buf.signature_help(window_opts)
		end, "Signature [H]elp")
		map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
		map("<leader>e", function()
			vim.diagnostic.open_float(window_opts)
		end, "Diagnostic float")
		map("[d", function()
			vim.diagnostic.jump({ count = -1, float = window_opts })
		end, "Go to previous [D]iagnostic message")
		map("]d", function()
			vim.diagnostic.jump({ count = 1, float = window_opts })
		end, "Go to next [D]iagnostic message")
	end,
})

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = vim.tbl_deep_extend("force", capabilities, require("cmp_nvim_lsp").default_capabilities())

local servers = {
	lua_ls = {
		enabled = true,
	},
	pyright = {
		enabled = false,
		filetypes = { "python" },
		settings = {},
	},
	basedpyright = {
		enabled = true,
		filetypes = { "python" },
		settings = {
			basedpyright = {
				analysis = {
					autoSearchPaths = true,
					diagnosticMode = "openFilesOnly",
					exclude = {
						"**/*.ipynb",
						"**/.venv",
						"**/venv",
						"**/__pycache__",
						"**/build",
						"**/dist",
						"**/.git",
						"**/fixtures",
						"**/*.egg-info",
					},
					typeCheckingMode = "standard",
				},
			},
		},
	},
	ruff = {
		enabled = true,
		root_dir = function(bufnr, on_dir)
			local py = require("config.python")
			local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
			local root = py.ruff_root(dir)
			if root and py.bin(dir, "ruff") then
				on_dir(root)
			end
		end,
		cmd = function(dispatchers, config)
			local exe = require("config.python").bin(config.root_dir, "ruff") or "ruff"
			return vim.lsp.rpc.start({ exe, "server" }, dispatchers, { cwd = config.root_dir })
		end,
		on_attach = function(client)
			client.server_capabilities.hoverProvider = false
		end,
	},
	gopls = {
		enabled = true,
		settings = {
			gopls = {
				semanticTokens = true,
			},
		},
	},
	rust_analyzer = {
		enabled = true,
		filetypes = { "rust" },
		settings = {
			["rust-analyzer"] = {
				rustfmt = {
					enabled = true,
				},
			},
		},
	},
}

for server, settings in pairs(servers) do
	if settings["enabled"] then
		vim.lsp.config(server, settings)
		vim.lsp.enable(server)
	end
end
