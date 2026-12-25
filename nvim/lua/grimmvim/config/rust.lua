-- Rust keymaps, only set in .rs buffers.

-- make rustup's tools visible even if nvim wasn't started from a shell
local cargo_bin = vim.fn.expand("~/.cargo/bin")
if vim.fn.isdirectory(cargo_bin) == 1 and not vim.env.PATH:find(cargo_bin, 1, true) then
	vim.env.PATH = cargo_bin .. ":" .. vim.env.PATH
end

local function term(cmd, cwd)
	vim.cmd("botright 15new")
	vim.fn.jobstart(cmd, { term = true, cwd = cwd })
	vim.cmd("startinsert")
end

-- save, then run: rustlings exercise, cargo project, or a single loose file
local function run()
	vim.cmd("write")
	local file = vim.api.nvim_buf_get_name(0)
	local root = vim.fs.root(file, "Cargo.toml")
	if root and vim.uv.fs_stat(root .. "/exercises/00_intro") then
		term({ "rustlings", "run", vim.fn.fnamemodify(file, ":t:r") }, root)
	elseif root then
		term({ "cargo", "run" }, root)
	else
		local out = vim.fn.tempname()
		term({ "sh", "-c", 'rustc --edition 2024 "$1" -o "$2" && "$2"', "sh", file, out })
	end
end

local function cargo(subcommand)
	return function()
		local root = vim.fs.root(0, "Cargo.toml")
		if not root then
			vim.notify("Not inside a cargo project", vim.log.levels.WARN)
			return
		end
		vim.cmd("write")
		term({ "cargo", subcommand }, root)
	end
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("RustKeymaps", { clear = true }),
	pattern = "rust",
	callback = function(args)
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc, silent = true })
		end
		map("<leader>R", run, "Execute File")
		map("<leader>rt", cargo("test"), "Cargo Test")
		map("<leader>rc", cargo("clippy"), "Cargo Clippy")
		map("<leader>ra", vim.lsp.buf.code_action, "Code Action")
		map("<leader>re", vim.diagnostic.open_float, "Explain Error (float)")
		map("<leader>ri", function()
			local filter = { bufnr = args.buf }
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
		end, "Toggle Inlay Type Hints")
	end,
})
