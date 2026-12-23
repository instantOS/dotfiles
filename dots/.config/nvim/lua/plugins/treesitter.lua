return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	build = ":TSUpdate",
	lazy = false,
	config = function()
		-- Register Blood's parser so :TSInstall / :TSUpdate can manage it.
		-- nvim-treesitter re-fires this event whenever it reloads its parser table.
		vim.api.nvim_create_autocmd("User", {
			group = vim.api.nvim_create_augroup("UserTreesitterBlood", { clear = true }),
			pattern = "TSUpdate",
			callback = function()
				require("nvim-treesitter.parsers").blood = {
					install_info = {
						url = "https://github.com/anomalyco/tree-sitter-blood",
						queries = "queries",
					},
					tier = 2,
				}
			end,
		})

		require("nvim-treesitter").setup()

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
			pattern = "*",
			callback = function(args)
				local ft = vim.bo[args.buf].filetype
				local lang = vim.treesitter.language.get_lang(ft) or ft
				if lang == "latex" then
					return
				end

				pcall(vim.treesitter.start, args.buf)
				vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
				vim.wo.foldmethod = "expr"
			end,
		})
	end,
}
