local map = vim.keymap.set

-- Insert mode navigation
map("i", "<C-h>", "<Left>", { desc = "Move cursor left" })
map("i", "<C-j>", "<Down>", { desc = "Move cursor down" })
map("i", "<C-k>", "<Up>", { desc = "Move cursor up" })
map("i", "<C-l>", "<Right>", { desc = "Move cursor right" })
map("i", "<C-a>", "<Home>", { desc = "Move cursor to beginning of line" })
map("i", "<C-e>", "<End>", { desc = "Move cursor to end of line" })

-- Insert Mode deleting
map("i", "<C-BS>", "<C-W>", { desc = "Delete word behind cursor" })
map("i", "<C-Del>", "<Esc>dwi", { desc = "Delete word after cursor" })

-- Markdown Link Pasting
local function paste_url_as_link()
	local url = vim.fn.getreg("+"):gsub("%s+", "")
	if url:match("^https?://") or url:match("^www%.") then
		vim.snippet.expand(string.format("[$1](%s)$0", url))
	else
		vim.api.nvim_feedkeys("p", "n", false)
	end
end

map("n", "<leader>ml", paste_url_as_link, { desc = "Paste URL as Markdown Link" })
map("v", "<leader>ml", function()
	local url = vim.fn.getreg("+"):gsub("%s+", "")
	if url:match("^https?://") or url:match("^www%.") then
		-- Exit visual mode to set the marks '< and '>
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "x", true)
		
		vim.schedule(function()
			-- Get the selected text accurately
			local start_pos = vim.fn.getpos("'<")
			local end_pos = vim.fn.getpos("'>")
			local lines = vim.api.nvim_buf_get_text(0, start_pos[2]-1, start_pos[3]-1, end_pos[2]-1, end_pos[3], {})
			local selected_text = table.concat(lines, "\n"):gsub("\n$", "") -- Trim trailing newline from Shift+V
			
			-- Expand snippet with the selected text as placeholder
			vim.snippet.expand(string.format("[${1:%s}](%s)$0", selected_text, url))
		end)
	else
		-- Just paste if it's not a URL
		vim.api.nvim_feedkeys("p", "n", false)
	end
end, { desc = "Wrap Selection in URL" })
