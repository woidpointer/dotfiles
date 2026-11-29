return {
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "mason.nvim" },
		config = function()
			require("mason-tool-installer").setup({
				--[[
        -- Add here additional tools to be installed
        --]]
				ensure_installed = {
					"lua_ls",
					"clangd",
					"rubocop",
					"neocmake",
					"gersemi",
					"black",
					"ruff",
					"clang-format",
					"stylua",
					"codespell",
					"jsonlint",
					"mypy",
					"hadolint",
					"markdownlint",
					"prettier",
					{ "rumdl", version = "v0.3.8" },
					"yamllint",
					"cpptools",
				},
			})
		end,
	},
}
