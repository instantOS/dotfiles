return {
	"paperbenni/paperwiki",
	dependencies = { "ibhagwan/fzf-lua" },
	lazy = false,
	opts = {
		wiki_root = "~/wiki/vimwiki",
		daily = {
			dir = "diary",
			range = 14,
		},
		tags = {
			usage_path = vim.fn.stdpath("state") .. "/paperwiki-tags.json",
			half_life_days = 14,
			ranking = {
				usage = 2.5,
				notes = 1.0,
			},
			preview = {
				context = 2,
				max_files = 25,
				max_matches = 40,
				max_per_file = 5,
				max_bytes = 2 * 1024 * 1024,
				max_line = 400,
			},
		},
	},
	config = function(_, opts)
		require("paperwiki").setup(opts)
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "markdown", "vimwiki" },
			callback = function(args)
				vim.keymap.set({ "n", "v" }, "<C-Space>", function()
					local visual = vim.fn.mode():find("^[vV\22]") ~= nil
					require("paperwiki").toggle_list_item(
						visual and vim.fn.line("v") or nil,
						visual and vim.fn.line(".") or nil
					)
				end, { buffer = args.buf, desc = "Toggle list item" })
			end,
		})
	end,
}
