return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		cmd = { "TSInstall", "TSUpdate", "TSUninstall", "TSLog" },
		build = ":TSUpdate",
		dependencies = {
			"apple/pkl-neovim",
			"windwp/nvim-ts-autotag",
			--"vrischmann/tree-sitter-templ",
		},
		opts = function()
			return require("plugins.configs.treesitter")
		end,
		config = function(_, languages)
			local treesitter = require("nvim-treesitter")
			if treesitter.install then
				treesitter.setup()
				treesitter.install(languages)
			else
				-- Older locked commits use the configs module instead of the main API.
				require("nvim-treesitter.configs").setup({ ensure_installed = languages })
			end

			vim.api.nvim_create_autocmd("FileType", {
				pattern = languages,
				callback = function()
					if vim.bo.filetype == "nix" then
						-- Keep parser updates for rainbow delimiters, but use Vim's Nix colors.
						vim.treesitter.query.set("nix", "highlights", "")
						pcall(vim.treesitter.start)
						vim.bo.syntax = "nix"
					else
						pcall(vim.treesitter.start)
					end
					if vim.bo.filetype == "rust" then
						vim.bo.indentexpr = "v:lua.require'config.rust_indent'.indentexpr()"
					else
						vim.bo.indentexpr = treesitter.indentexpr
							and "v:lua.require'nvim-treesitter'.indentexpr()"
							or "nvim_treesitter#indent()"
					end
				end,
			})
		end,
	},
	{
		"windwp/nvim-ts-autotag",
		event = { "BufReadPost", "BufNewFile" },
		config = function(_, opts)
			require("nvim-ts-autotag").setup({
				opts = {
					-- Defaults
					enable_close = true,      -- Auto close tags
					enable_rename = true,     -- Auto rename pairs of tags
					enable_close_on_slash = false, -- Auto close on trailing </
				},
				-- Also override individual filetype configs, these take priority.
				-- Empty by default, useful if one of the "opts" global settings
				-- doesn't work well in a specific filetype
				aliases = {
					["template"] = "html",
				},
			})
		end,
	},
}
