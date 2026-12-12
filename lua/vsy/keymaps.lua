-- Y yank until the end of line  (note: this is now a default on master)
vim.keymap.set("n", "Y", "y$", { noremap = true })
-- Re-center on next term
vim.keymap.set("n", "n", "nzz", { noremap = true })
vim.keymap.set("n", "N", "Nzz", { noremap = true })

local function cmd(text, lua)
	if lua then
		return ":lua " .. text .. "<CR>"
	else
		return "<Cmd>" .. text .. "<CR>"
	end
end

local function key_binding(key, command, description, mode, lua)
	if mode == nil then
		mode = "n"
	end
	vim.keymap.set(mode, "<leader>" .. key, cmd(command, lua), { desc = description })
end

local wk = require("which-key")
local function group(prefix, name)
	wk.add({ { "<leader>" .. prefix, group = name } })
end

-- Fundamentals
key_binding("n", "noh", "Clear highlights")
key_binding("q", "wqa", "Quit")
key_binding("Q", "qa!", "Quit without saving")

-- Git
--key_binding("g", "Neogit kind=floating", "Neogit")
key_binding("g", "Neogit", "Neogit")

-- Git hunks (gitsigns)
local gs = "require('gitsigns')"
-- <Space>h : show change inline, in place, without a diff view (main)
key_binding("h", gs .. ".preview_hunk_inline()", "Preview hunk (inline)", nil, true)
-- <Space>H… : other hunk operations
group("H", "Git hunks")
key_binding("Hp", gs .. ".preview_hunk()", "Preview hunk (popup)", nil, true)
key_binding("Hn", gs .. ".nav_hunk('next')", "Next hunk", nil, true)
key_binding("HN", gs .. ".nav_hunk('prev')", "Prev hunk", nil, true)
key_binding("Hs", gs .. ".stage_hunk()", "Stage hunk", nil, true)
key_binding("Hr", gs .. ".reset_hunk()", "Reset hunk", nil, true)
key_binding("Hu", gs .. ".undo_stage_hunk()", "Undo stage hunk", nil, true)
key_binding("Hd", gs .. ".toggle_deleted()", "Toggle deleted lines", nil, true)
key_binding("Hb", gs .. ".blame_line({ full = true })", "Blame line", nil, true)

-- LSP bindings
group("l", "LSP")
key_binding("lr", "vim.lsp.buf.rename()", "Rename", nil, true)
key_binding("lR", "vim.lsp.buf.references()", "Find References", nil, true)
key_binding("ld", "vim.lsp.buf.definition()", "Go to Definition", nil, true)
key_binding("la", "vim.lsp.buf.code_action()", "Code Action", nil, true)
-- conform formatter if one is set for the filetype, otherwise the LSP (e.g. jdtls for Java)
key_binding("lf", "require('conform').format({ lsp_format = 'fallback' })", "Format", nil, true)
key_binding("le", "vim.lsp.diagnostic.get_line_diagnostics()", "Diagnostics", nil, true)
key_binding("li", "vim.lsp.buf.incoming_calls()", "Incoming Calls", nil, true)
key_binding("lo", "vim.lsp.buf.outgoing_calls()", "Outgoing Calls", nil, true)

-- Telescope
group("t", "Telescope")
key_binding("tf", "Telescope find_files", "Find Files")
key_binding("tg", "Telescope live_grep", "Grep")
key_binding("tp", "Telescope projects", "Switch project")
key_binding("tS", "require('telescope.builtin').live_grep({cwd = '~/Documents'})", "Search all projects", nil, true)
key_binding("td", "Telescope diagnostics", "Diagnostics")
key_binding("tr", "Telescope oldfiles", "Recent files")
key_binding("tb", "Telescope buffers", "Open buffers")
key_binding("tc", "Telescope command_history", "Command History")

-- Trouble
group("T", "Trouble")
key_binding("Td", "Trouble diagnostics", "Diagnostics")
key_binding("Tt", "Trouble todo", "TO-DO comments")

-- Aerial
key_binding("a", "AerialOpen", "Aerial menu")

-- Oil
key_binding("o", "Oil", "Edit files (oil)")

-- Tasks
group("r", "Run")
key_binding("rt", "TaskRunner", "Run task")

-- Recent work
key_binding("rw", "RecentWorkMyCommits", "Recent work")

-- Images (img-clip)
key_binding("p", "PasteImage", "Paste image")

-- Tabs
-- vim.api.nvim_set_keymap("n", "<leader>ta", ":$tabnew<CR>", { noremap = true })
key_binding("tta", ":$tabnew<CR>", "New Tab")

-- Cloak (secret masking)
key_binding("tc", "CloakToggle", "Cloak toggle")
key_binding("tl", "CloakPreviewLine", "Cloak preview line")

-- LuaSnip
group("s", "Snippets")
key_binding("sr", "source ~/.config/nvim/after/plugin/luasnip.lua", "Reload")
