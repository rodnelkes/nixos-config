require("oil").setup({
	default_file_explorer = true,

	skip_confirm_for_simple_edits = true,

	view_options = {
		show_hidden = true,
	},

	preview_win = {
		update_on_cursor_moved = true,
		preview_method = "fast_scratch",
		disable_preview = function(_)
			return false
		end,
		win_options = {},
	},

	confirmation = {
		border = "rounded",
	},
})

vim.keymap.set("n", "<leader>p", "<CMD>Oil<CR>", { desc = "Open parent directory" })

local oil_clipboard_group = vim.api.nvim_create_augroup("OilClipboard", { clear = true })

vim.api.nvim_create_autocmd("BufEnter", {
	group = oil_clipboard_group,
	pattern = "oil://*",
	callback = function()
		vim.opt.clipboard = ""
	end,
})

vim.api.nvim_create_autocmd("BufLeave", {
	group = oil_clipboard_group,
	pattern = "oil://*",
	callback = function()
		vim.opt.clipboard = "unnamedplus"
	end,
})
