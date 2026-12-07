local M = {}

local function find_up(dir, names, opts)
	return vim.fs.find(names, vim.tbl_extend("force", { path = dir, upward = true }, opts or {}))[1]
end

local function file_has(file, prefixes)
	if not file then
		return false
	end
	for line in io.lines(file) do
		line = vim.trim(line)
		for _, prefix in ipairs(prefixes) do
			if vim.startswith(line, prefix) then
				return true
			end
		end
	end
	return false
end

local function precommit_has(dir, hook_ids)
	local cfg = find_up(dir, ".pre-commit-config.yaml")
	return file_has(
		cfg,
		vim.tbl_map(function(id)
			return "- id: " .. id
		end, hook_ids)
	)
end

local function pyproject(dir)
	return find_up(dir, "pyproject.toml")
end

function M.ruff_root(dir)
	local cfg = find_up(dir, { "ruff.toml", ".ruff.toml" })
	if cfg then
		return vim.fs.dirname(cfg)
	end
	local pp = pyproject(dir)
	if file_has(pp, { "[tool.ruff" }) then
		return vim.fs.dirname(pp)
	end
	local pc = find_up(dir, ".pre-commit-config.yaml")
	if precommit_has(dir, { "ruff", "ruff-format", "ruff-check" }) then
		return vim.fs.dirname(pc)
	end
end

function M.uses_black(dir)
	return file_has(pyproject(dir), { "[tool.black" }) or precommit_has(dir, { "black" })
end

function M.uses_isort(dir)
	return find_up(dir, ".isort.cfg") ~= nil
		or file_has(pyproject(dir), { "[tool.isort" })
		or file_has(find_up(dir, "setup.cfg"), { "[isort" })
		or file_has(find_up(dir, "tox.ini"), { "[isort" })
		or precommit_has(dir, { "isort" })
end

function M.ruff_sorts_imports(dir)
	local root = M.ruff_root(dir)
	if not root then
		return false
	end
	for _, name in ipairs({ "ruff.toml", ".ruff.toml", "pyproject.toml" }) do
		local f = io.open(root .. "/" .. name)
		if f then
			local text = f:read("*a")
			f:close()
			if text:find("[\"']I[\"']") or text:find("[\"']I00") or text:find("[\"']ALL[\"']") then
				return true
			end
		end
	end
	return false
end

function M.uses_ruff_format(dir)
	return M.ruff_root(dir) ~= nil and not M.uses_black(dir)
end

function M.bin(dir, name)
	local venv = find_up(dir, { ".venv", "venv" }, { type = "directory" })
	local candidates = {
		venv and (venv .. "/bin/" .. name),
		vim.env.VIRTUAL_ENV and (vim.env.VIRTUAL_ENV .. "/bin/" .. name),
		name,
	}
	for i = 1, 3 do
		local exe = candidates[i]
		if exe and vim.fn.executable(exe) == 1 then
			return exe
		end
	end
end

return M
