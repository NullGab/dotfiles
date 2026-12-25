-- Floating cheat sheet of every keymap that has a description.
-- Built live from the current keymaps, so new plugins/keys show up automatically.
-- Open with <leader>? or :Cheatsheet. Inside: / to search, q or <Esc> to close.

local M = {}

-- section names for <leader> prefixes (keep in sync with which-key groups)
local groups = {
	{ "<leader>f", "Find (Snacks picker)" },
	{ "<leader>F", "Format (Conform)" },
	{ "<leader>e", "File Tree (mini.files)" },
	{ "<leader>g", "Git (Gitsigns)" },
	{ "<leader>l", "LSP / Live Server" },
	{ "<leader>s", "Sessions (auto-session)" },
	{ "<leader>c", "Snacks" },
	{ "<leader>n", "Noice" },
	{ "<leader>u", "Undotree" },
	{ "<leader>b", "Buffers" },
	{ "<leader>p", "Panes" },
	{ "<leader>o", "Options" },
	{ "<leader>r", "Rust (in .rs files)" },
}

-- plugin keys that only exist inside plugin windows/menus, so they can't be read live
local extras = {
	{
		"Inside mini.files",
		{
			{ "L / H", "n", "Go in (opens files) / go out" },
			{ "S", "n", "Synchronize (apply edits)" },
			{ "m{char} / '{char}", "n", "Set / go to bookmark" },
			{ "<BS>", "n", "Reset view" },
			{ ".", "n", "Reveal cwd" },
			{ "< / >", "n", "Trim left / right" },
			{ "g?", "n", "Help" },
			{ "q", "n", "Close" },
		},
	},
	{
		"Completion (blink.cmp)",
		{
			{ "<CR>", "i", "Accept" },
			{ "<C-space>", "i", "Show menu / toggle docs" },
			{ "<C-e>", "i", "Hide menu" },
			{ "<C-n> / <C-p>", "i", "Next / previous item" },
			{ "<C-f> / <C-b>", "i", "Scroll docs down / up" },
			{ "<C-j> / <C-k>", "i", "Snippet jump forward / back" },
			{ "<C-s>", "i", "Toggle signature help" },
		},
	},
	{
		"Snacks picker (while open)",
		{
			{ "<C-h>", "i", "Toggle hidden files" },
			{ "<C-,>", "i", "Toggle preview" },
			{ "<Esc>", "i", "Close" },
		},
	},
}

local modes = { "n", "x", "i", "t" }

local function normalize(lhs)
	local leader = vim.g.mapleader or "\\"
	if leader == " " then
		lhs = lhs:gsub("<Space>", " "):gsub(" ", "<leader>")
	elseif vim.startswith(lhs, leader) then
		lhs = "<leader>" .. lhs:sub(#leader + 1)
	end
	return lhs
end

-- collect keymaps with a desc; merge identical lhs+desc across modes
local user_paths = { vim.fn.stdpath("config"), vim.fn.stdpath("data") }

-- true for Neovim's own default mappings (defined in its runtime, or ":help ..." descs)
local function is_builtin(map)
	if map.desc:find("^:help ") then
		return true
	end
	if not map.callback then
		return false
	end
	local src = debug.getinfo(map.callback, "S").source or ""
	for _, path in ipairs(user_paths) do
		if src:find(path, 1, true) then
			return false
		end
	end
	return true
end

local function collect(src_buf)
	local seen, items = {}, {}
	local function add(map, buffer_local)
		if not map.desc or map.desc == "" or map.lhs:find("<Plug>") then
			return
		end
		local lhs = normalize(map.lhs)
		local id = lhs .. "\0" .. map.desc
		local mode = map.mode == "v" and "x" or map.mode
		if seen[id] then
			if not seen[id].modes:find(mode, 1, true) then
				seen[id].modes = seen[id].modes .. mode
			end
			return
		end
		local item = { lhs = lhs, desc = map.desc, modes = mode, buffer = buffer_local, builtin = is_builtin(map) }
		seen[id] = item
		table.insert(items, item)
	end
	for _, mode in ipairs(modes) do
		for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
			add(map, false)
		end
		for _, map in ipairs(vim.api.nvim_buf_get_keymap(src_buf, mode)) do
			add(map, true)
		end
	end
	return items
end

local function section_of(item)
	local lhs = item.lhs
	if item.builtin then
		return #groups + 3
	end
	for i, g in ipairs(groups) do
		if vim.startswith(lhs, g[1]) then
			return i
		end
	end
	return vim.startswith(lhs, "<leader>") and #groups + 1 or #groups + 2
end

local function build(src_buf)
	local sections = {}
	for i, g in ipairs(groups) do
		sections[i] = { title = g[2] .. "  " .. g[1], rows = {} }
	end
	sections[#groups + 1] = { title = "Other <leader> keys", rows = {} }
	sections[#groups + 2] = { title = "Other keys (yours & plugins)", rows = {} }
	sections[#groups + 3] = { title = "Neovim built-in defaults", rows = {} }

	for _, item in ipairs(collect(src_buf)) do
		local desc = item.buffer and (item.desc .. "  [buffer]") or item.desc
		table.insert(sections[section_of(item)].rows, { item.lhs, item.modes, desc })
	end
	for _, s in ipairs(sections) do
		table.sort(s.rows, function(a, b)
			return a[1]:lower() < b[1]:lower()
		end)
	end
	local builtin = table.remove(sections)
	for _, e in ipairs(extras) do
		table.insert(sections, { title = e[1], rows = e[2] })
	end
	table.insert(sections, builtin)
	return sections
end

local function render(sections)
	local lines, marks = {}, {}
	local keyw = 0
	for _, s in ipairs(sections) do
		for _, r in ipairs(s.rows) do
			keyw = math.max(keyw, vim.fn.strdisplaywidth(r[1]))
		end
	end
	keyw = math.min(keyw, 28)

	local function push(line, hls)
		table.insert(lines, line)
		for _, h in ipairs(hls or {}) do
			table.insert(marks, { #lines - 1, h[1], h[2], h[3] })
		end
	end

	push("  Keymaps cheat sheet  ·  / search  ·  n/N next/prev match  ·  q close", { { 0, -1, "Comment" } })
	for _, s in ipairs(sections) do
		if #s.rows > 0 then
			push("")
			push("  " .. s.title, { { 2, -1, "Title" } })
			for _, r in ipairs(s.rows) do
				local key = r[1]
				local pad = string.rep(" ", math.max(1, keyw - vim.fn.strdisplaywidth(key) + 2))
				local mode = string.format("%-4s", r[2])
				local prefix = "    " .. key .. pad
				push(prefix .. mode .. r[3], {
					{ 4, #prefix, "Special" },
					{ #prefix, #prefix + #mode, "Comment" },
				})
			end
		end
	end
	return lines, marks
end

function M.open()
	local src_buf = vim.api.nvim_get_current_buf()
	local lines, marks = render(build(src_buf))

	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	local ns = vim.api.nvim_create_namespace("grimmvim_cheatsheet")
	for _, m in ipairs(marks) do
		local line_len = #lines[m[1] + 1]
		vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2], {
			end_col = m[3] == -1 and line_len or math.min(m[3], line_len),
			hl_group = m[4],
		})
	end
	vim.bo[buf].modifiable = false
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].filetype = "cheatsheet"

	local width = math.min(100, math.floor(vim.o.columns * 0.9))
	local height = math.min(#lines, math.floor(vim.o.lines * 0.85))
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2) - 1,
		col = math.floor((vim.o.columns - width) / 2),
		style = "minimal",
		title = " Cheat Sheet ",
		title_pos = "center",
	})
	vim.wo[win].cursorline = true
	vim.wo[win].wrap = false

	local function close()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, true)
		end
	end
	vim.keymap.set("n", "q", close, { buffer = buf, nowait = true })
	vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true })
	vim.api.nvim_create_autocmd("WinLeave", { buffer = buf, once = true, callback = close })
end

vim.api.nvim_create_user_command("Cheatsheet", M.open, { desc = "Show keymaps cheat sheet" })
vim.keymap.set("n", "<leader>?", M.open, { desc = "Cheat Sheet", silent = true })

return M
