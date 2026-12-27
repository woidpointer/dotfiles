local M = {}

M.snacks = {
	{
		"<leader>hl",
		function()
			local normalize_list = function(t)
				local normalized = {}
				for _, v in pairs(t) do
					if v ~= nil then
						table.insert(normalized, v)
					end
				end
				return normalized
			end
			local harpoon = require("harpoon")
			-- Move the item in the harpoon list by delta (-1 = up, 1 = down); the cursor follows
			local move_item = function(picker, item, delta)
				if not item then
					return
				end
				local list = harpoon:list()
				local items = normalize_list(list.items)
				for i, entry in ipairs(items) do
					if entry.value == item.text then
						local target = i + delta
						if target < 1 or target > #items then
							return
						end
						items[i], items[target] = items[target], items[i]
						list.items = items
						picker:find({
							refresh = true,
							on_done = function()
								for idx = 1, picker.list:count() do
									if picker.list:get(idx).text == item.text then
										picker.list:view(idx)
										return
									end
								end
							end,
						})
						return
					end
				end
			end
			local keys = {
				["dd"] = { "harpoon_delete", mode = { "n", "x" } },
				["J"] = "harpoon_move_down",
				["K"] = "harpoon_move_up",
			}
			Snacks.picker({
				finder = function()
					local file_paths = {}
					local list = normalize_list(harpoon:list().items)
					for i, item in ipairs(list) do
						table.insert(file_paths, { text = item.value, file = item.value })
					end
					return file_paths
				end,
				win = {
					input = { keys = keys },
					list = { keys = keys },
				},
				actions = {
					harpoon_delete = function(picker, item)
						local to_remove = item or picker:selected()
						harpoon:list():remove({ value = to_remove.text })
						harpoon:list().items = normalize_list(harpoon:list().items)
						picker:find({ refresh = true })
					end,
					harpoon_move_down = function(picker, item)
						move_item(picker, item, 1)
					end,
					harpoon_move_up = function(picker, item)
						move_item(picker, item, -1)
					end,
				},
			})
		end,
	},
	{
		"<leader>ff",
		function()
			Snacks.picker.git_files({ show_untracked = true })
		end,
		desc = "Find git files in project directory",
	},
	{
		"<leader>fg",
		function()
			Snacks.picker.grep({
				layout = {
					-- preset = "default",
				},
			})
		end,
		desc = "Find by grep in project directory",
	},
	{
		"<leader>fa",
		function()
			Snacks.picker.files()
		end,
		desc = "Find all files in project directory",
	},
	{
		"<leader>fi",
		function()
			Snacks.picker.files({ cwd = vim.fn.expand("%:p:h") })
		end,
		desc = "Find files in current file's directory",
	},
	{
		"<leader>se",
		function()
			-- Fixed list: Snacks keeps the digraph source of <leader>su until restart
			Snacks.picker.icons({ icon_sources = { "nerd_fonts", "emoji" } })
		end,
		desc = "Icons/Emojis",
	},
	{
		"<leader>su",
		function()
			local function category(cp)
				if cp >= 0x2190 and cp <= 0x21FF then
					return "Arrow"
				elseif cp >= 0x2200 and cp <= 0x22FF then
					return "Math"
				elseif cp >= 0x2500 and cp <= 0x257F then
					return "Box"
				elseif cp >= 0x2580 and cp <= 0x259F then
					return "Block"
				elseif cp >= 0x25A0 and cp <= 0x25FF then
					return "Shape"
				end
				return "Other"
			end
			-- Same data as :digraphs, without ASCII and control characters
			local items = {}
			for _, d in ipairs(vim.fn.digraph_getlist(true)) do
				local cp = vim.fn.char2nr(d[2])
				if cp > 0xA0 then
					items[#items + 1] = {
						icon = d[2],
						name = ("%s U+%04X"):format(d[1], cp),
						category = category(cp),
					}
				end
			end
			-- custom_sources only accepts a file path or URL
			local file = vim.fn.tempname()
			vim.fn.writefile({ vim.json.encode(items) }, file)
			Snacks.picker.icons({
				title = "Unicode Symbols",
				icon_sources = { "digraph" },
				custom_sources = { digraph = file },
			})
		end,
		desc = "Unicode symbols (digraphs)",
	},
	{
		"<leader>fgd",
		function()
			Snacks.picker.git_diff()
		end,
		desc = "Find in Git Diff to head",
	},
}

M.fzf = {
	{
		"<leader>fG",
		function()
			require("fzf-lua").fzf_live(
				"git rev-list --all | xargs git grep --line-number --column --color=always <query>",
				{
					fzf_opts = {
						["--delimiter"] = ":",
						["--preview-window"] = "nohidden,down,60%,border-top,+{3}+3/3,~3",
					},
					preview = "git show {1}:{2} | "
						.. "bat --style=default --color=always --file-name={2} --highlight-line={3}",
				}
			)
		end,
		desc = "Live git grep (entire history)",
	},
	{
		"<leader>fc",
		function()
			require("fzf-lua").files({ cwd = vim.fn.stdpath("config") })
		end,
		desc = "Find in neovim configuration",
	},
	{
		"<leader>fh",
		function()
			require("fzf-lua").helptags()
		end,
		desc = "[F]ind [H]elp",
	},
	{
		"<leader>fk",
		function()
			require("fzf-lua").keymaps()
		end,
		desc = "[F]ind [K]eymaps",
	},
	{
		"<leader>fb",
		function()
			require("fzf-lua").builtin()
		end,
		desc = "[F]ind [B]uiltin FZF",
	},
	{
		"<leader>fw",
		function()
			require("fzf-lua").grep_cword()
		end,
		desc = "[F]ind current [W]ord",
	},
	{
		"<leader>fW",
		function()
			require("fzf-lua").grep_cWORD()
		end,
		desc = "[F]ind current [W]ORD",
	},
	{
		"<leader>fd",
		function()
			require("fzf-lua").diagnostics_document()
		end,
		desc = "[F]ind [D]iagnostics",
	},
	{
		"<leader>fr",
		function()
			require("fzf-lua").resume()
		end,
		desc = "[F]ind [R]esume",
	},
	{
		"<leader>fo",
		function()
			require("fzf-lua").oldfiles()
		end,
		desc = "[F]ind [O]ld Files",
	},
	{
		"<leader><leader>",
		function()
			require("fzf-lua").buffers()
		end,
		desc = "Find existing buffers",
	},
	{
		"<leader>/",
		function()
			require("fzf-lua").lgrep_curbuf()
		end,
		desc = "[/] Live grep the current buffer",
	},
	{
		"<leader>sc",
		function()
			require("fzf-lua").spellcheck()
		end,
		desc = "Misspelled words in buffer",
	},
	{
		"<leader>sg",
		function()
			require("fzf-lua").spell_suggest()
		end,
		desc = "Spelling Suggesting",
	},
	{
		"gd",
		function()
			require("fzf-lua").lsp_definitions()
		end,
		desc = "Goto Definition",
	},
	{
		"gD",
		function()
			require("fzf-lua").lsp_declarations()
		end,
		desc = "Goto Declaration",
	},
	{
		"<leader>lr",
		function()
			require("fzf-lua").lsp_references()
		end,
		desc = "List References",
	},
	{
		"gI",
		function()
			require("fzf-lua").lsp_implementations()
		end,
		desc = "Goto Implementation",
	},
	{
		"<leader>D",
		function()
			require("fzf-lua").lsp_typedefs()
		end,
		desc = "LSP Type Definitions",
	},
	{
		"<leader>ca",
		function()
			require("fzf-lua").lsp_code_actions()
		end,
		desc = "Code Actions",
	},
	{
		"<leader>li",
		function()
			require("fzf-lua").lsp_incoming_calls()
		end,
		desc = "List Incoming calls",
	},
	{
		"<leader>lo",
		function()
			require("fzf-lua").lsp_outgoing_calls()
		end,
		desc = "List Outgoing calls",
	},
	{
		"<leader>co",
		function()
			require("fzf-lua").lsp_document_symbols({
				winopts = {
					preview = { layout = "horizontal", horizontal = "down:50%" },
				},
			})
		end,
		desc = "[c]ode [s]symbols",
	},
	{
		"<leader>fm",
		function()
			require("fzf-lua").marks()
		end,
		desc = "[f]ind [m]arks",
	},
}

return M
