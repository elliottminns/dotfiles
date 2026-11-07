return {
	"nvim-tree/nvim-tree.lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus", "NvimTreeFindFile" },
	keys = {
		{ "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
		{ "<leader>fe", "<cmd>NvimTreeFindFile<CR>", desc = "Find current file in tree" },
	},
	opts = {
		-- Keep Oil as the handler when opening a directory directly.
		hijack_directories = { enable = false },
		view = { width = 35 },
		renderer = { group_empty = true },
		update_focused_file = { enable = true },
	},
}
