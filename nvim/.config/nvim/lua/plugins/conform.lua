vim.pack.add({
	"https://github.com/stevearc/conform.nvim",
})

local py = require("config.python")

local function py_tool(name)
	return {
		command = function(_, ctx)
			return py.bin(ctx.dirname, name) or name
		end,
	}
end

require("conform").setup({
	formatters = {
		black = py_tool("black"),
		isort = py_tool("isort"),
		ruff_format = py_tool("ruff"),
		ruff_organize_imports = py_tool("ruff"),
		rustfmt = {
			command = "rustfmt",
			args = { "--config-path", vim.fn.expand("~/.config/rustfmt/"), "--edition", "2024" },
		},
		jq = {
			command = "jq",
			args = { "--indent", "2" },
		},
	},
	formatters_by_ft = {
		lua = { "stylua" },
		python = function(bufnr)
			local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
			local wanted = {}
			if py.uses_isort(dir) then
				table.insert(wanted, { "isort", "isort" })
			elseif py.ruff_sorts_imports(dir) then
				table.insert(wanted, { "ruff_organize_imports", "ruff" })
			end
			if py.uses_black(dir) then
				table.insert(wanted, { "black", "black" })
			elseif py.uses_ruff_format(dir) then
				table.insert(wanted, { "ruff_format", "ruff" })
			end
			local formatters = {}
			for _, f in ipairs(wanted) do
				if py.bin(dir, f[2]) then
					table.insert(formatters, f[1])
				end
			end
			return formatters
		end,
		rust = { "rustfmt" },
		-- json = { "jq" },
	},
})
