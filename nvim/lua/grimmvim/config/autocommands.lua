-- code runner function
vim.api.nvim_create_augroup("RunMyCode", { clear = true })
local function CodeRunner(filetype, command)
	vim.api.nvim_create_autocmd("FileType", {
		group = "RunMyCode",
		pattern = filetype,
		callback = function()
			vim.api.nvim_buf_set_keymap(
				0,
				"n",
				"<leader>R",
				":w<CR>:split term://" .. command .. " %<CR>:resize 10<CR>",
				{ desc = "Execute File", noremap = true, silent = true }
			)
		end,
	})
end

CodeRunner("javascript", "node")
CodeRunner("typescript", "tsc % && node %:r.js")
CodeRunner("cpp", "g++ % -o %:r && ./%:r")
CodeRunner("c", "gcc % -o %:r && ./%:r")
CodeRunner("lua", "lua")
CodeRunner("python", "python3")
CodeRunner("sh", "bash")

-- keep cursor unchanged after quiting
vim.api.nvim_create_autocmd("ExitPre", {
	group = vim.api.nvim_create_augroup("Exit", { clear = true }),
	command = "set guicursor=a:ver90",
	desc = "Set cursor back to beam when leaving Neovim.",
})

-- Options for markdown
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		vim.opt_local.wrap = false
		vim.opt_local.linebreak = true
		vim.opt_local.tabstop = 2
		vim.opt_local.shiftwidth = 2
		vim.opt_local.softtabstop = 2
		vim.opt_local.expandtab = true
	end,
})

-- disalbe commenting next line
vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function()
		vim.opt_local.formatoptions:remove({ "r", "o" })
	end,
})

-- hide cursor in SnacksDashboardOpened
vim.api.nvim_create_autocmd("User", {
	pattern = "SnacksDashboardOpened",
	callback = function()
		vim.cmd([[hi Cursor blend=100]])
		vim.cmd("set guicursor+=a:Cursor/lCursor")
	end,
})

-- unhide cursor in SnacksDashboardClosed
vim.api.nvim_create_autocmd("User", {
	pattern = "SnacksDashboardClosed",
	callback = function()
		vim.cmd([[hi Cursor blend=0]])
		vim.cmd("set guicursor+=a:Cursor/lCursor")
	end,
})

-- auto-save when leaving insert mode, after normal-mode edits, or on focus loss.
-- uses noautocmd so auto-saves don't trigger format-on-save; a manual :w still formats.
vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "FocusLost" }, {
	group = vim.api.nvim_create_augroup("AutoSave", { clear = true }),
	callback = function(args)
		local bo = vim.bo[args.buf]
		if bo.buftype ~= "" or not bo.modifiable or bo.readonly or vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end
		vim.api.nvim_buf_call(args.buf, function()
			vim.cmd("silent! noautocmd update")
		end)
	end,
})
