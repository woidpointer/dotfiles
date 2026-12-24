local function find_clang_format()
	-- Prüfe verschiedene Versionen in Reihenfolge
	local versions = { "clang-format-15", "clang-format" }
	for _, cmd in ipairs(versions) do
		if vim.fn.executable(cmd) == 1 then
			return cmd
		end
	end
	return "clang-format" -- Fallback
end

return {
	{
		"stevearc/conform.nvim",
		lazy = false,
		keys = {
			{
				"<leader>tf",
				function()
					-- If autoformat is currently disabled for this buffer,
					-- then enable it, otherwise disable it
					if vim.b.disable_autoformat then
						vim.cmd("FormatEnable")
						vim.notify("Enabled autoformat for current buffer")
					else
						vim.cmd("FormatDisable!")
						vim.notify("Disabled autoformat for current buffer")
					end
				end,
				desc = "Toggle autoformat for current buffer",
			},
			{
				"<leader>tF",
				function()
					-- If autoformat is currently disabled globally,
					-- then enable it globally, otherwise disable it globally
					if vim.g.disable_autoformat then
						vim.cmd("FormatEnable")
						vim.notify("Enabled autoformat globally")
					else
						vim.cmd("FormatDisable")
						vim.notify("Disabled autoformat globally")
					end
				end,
				desc = "Toggle autoformat globally",
			},
		},

		opts = {},

		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					-- Conform will run multiple formatters sequentially
					python = { "ruff_fix", "ruff_format" },
					cpp = { "clang_format" },
					-- Use the "*" filetype to run formatters on all filetypes.
					["*"] = { "codespell" },
					-- Use the "_" filetype to run formatters on filetypes that don't
					-- have other formatters configured.
					["_"] = { "trim_whitespace" },
					json = { "prettier" },
					yaml = { "prettier" },
					markdown = { "rumdl", "prettier", stop_after_first = true },
					ruby = { "rubocop" },
					cmake = { "gersemi" },
				},
				formatters = {
					rumdl = {
						-- the file name lets rumdl find the .rumdl.toml of the project
						args = { "fmt", "--stdin-filename", "$FILENAME", "-" },
						-- only in projects with a .rumdl.toml, otherwise prettier
						condition = function(_, ctx)
							return vim.fs.find(".rumdl.toml", { upward = true, path = ctx.dirname })[1] ~= nil
						end,
					},
					clang_format = {
						command = find_clang_format(),
					},
					codespell = {
						args = function()
							local xdg_config = os.getenv("XDG_CONFIG_HOME") or vim.fn.expand("~/.config")
							local config_path = xdg_config .. "/codespell/config"

							if vim.fn.filereadable(config_path) == 1 then
								return {
									"--config",
									config_path,
									"--write-changes",
									"$FILENAME",
								}
							else
								return {
									"--write-changes",
									"$FILENAME",
								}
							end
						end,
					},
				},
				format_after_save = function(bufnr)
					-- Disable with a global or buffer-local variable
					if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
						return
					end
					return { async = true, timeout_ms = 2500, lsp_format = "fallback" }
				end,
			})

			vim.api.nvim_create_user_command("FormatDisable", function(args)
				if args.bang then
					-- :FormatDisable! disables autoformat for this buffer only
					vim.b.disable_autoformat = true
				else
					-- :FormatDisable disables autoformat globally
					vim.g.disable_autoformat = true
				end
			end, {
				desc = "Disable autoformat-on-save",
				bang = true, -- allows the ! variant
			})

			vim.api.nvim_create_user_command("FormatEnable", function()
				vim.b.disable_autoformat = false
				vim.g.disable_autoformat = false
			end, {
				desc = "Re-enable autoformat-on-save",
			})
		end,
	},
}
