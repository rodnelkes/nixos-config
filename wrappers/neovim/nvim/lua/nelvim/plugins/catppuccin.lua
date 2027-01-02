require("catppuccin").setup({
	flavour = "mocha",
	transparent_background = true,
	float = {
		transparent = true,
	},
	integrations = {
		blink_cmp = {
			style = "bordered",
		},
		fzf = true,
		mini = {
			enabled = true,
			indentscope_color = "rosewater",
		},
	},
})

vim.cmd.colorscheme("catppuccin-nvim")
