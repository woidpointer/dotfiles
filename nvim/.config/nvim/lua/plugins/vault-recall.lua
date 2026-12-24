return {
	"woidpointer/vault-recall.nvim",
	-- Local checkout for testing; remove `dir` to install from GitHub.
	dir = "~/develop/github/woidpointer/vault-recall.nvim",
	cmd = "VaultRecall",
	keys = {
		-- Not <leader>vr: venn.nvim maps <leader>v.
		{ "<leader>or", "<cmd>VaultRecall<cr>", desc = "Obsidian flashcard recall" },
	},
	opts = {
		-- The vault ends "?" cards with a "+++" line, so a card can contain empty lines.
		multiline_end_marker = "+++",
		-- vault = "~/.vaults/work", -- leave out to use the vault of obsidian.nvim
	},
}
