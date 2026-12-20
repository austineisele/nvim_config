--line setup
vim.o.relativenumber = true

--tab setup
vim.o.expandtab = false
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2

--UI
vim.o.scrolloff = 10
vim.g.mapleader = " "
vim.o.listchars = "space:.,tab:|-"
vim.o.foldlevelstart = 99


vim.keymap.set({ "n", "v"}, "<leader>y", [["+y"]])
vim.keymap.set("n", "<leader>Y", [["+Y]])
vim.keymap.set("n", "<leader>cd", [[:let @+ = expand('%:p:h')]])
-- Wrapped in a function: indexing vim.lsp here would load the whole LSP
-- client at startup (~20 ms). Inlay hints are enabled in lsp-config.lua.
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	pattern = { "*.templ" },
	callback = function() vim.lsp.buf.format() end,
})

--function to deal with editor configs to keep tabs
vim.api.nvim_create_autocmd({"BufEnter", "FileType"}, {
	pattern = "*",
	callback = function ()
		vim.bo.expandtab = false
		vim.bo.softtabstop = 2
		vim.bo.shiftwidth = 2
	end,
})


--make sure retab on paste
vim.api.nvim_create_autocmd("OptionSet", {
	pattern = "paste",
	callback = function ()
		if not vim.o.paste and vim.bo.expandtab == false then
			vim.cmd("silent! retab!")
		end
	end
})



-- Format either the whole buffer (normal) or the visual selection (visual)
local function format_visual_or_buffer()
	local mode = vim.fn.mode()

	-- Visual / Visual Line / Visual Block
	if mode == "v" or mode == "V" or mode == "\22" then
		-- marks: {line, col}; line is 1-indexed, col is 0-indexed
		local start_mark = vim.api.nvim_buf_get_mark(0, "<")
		local end_mark	 = vim.api.nvim_buf_get_mark(0, ">")

		-- Normalize in case selection is reversed
		local srow, scol = start_mark[1], start_mark[2]
		local erow, ecol = end_mark[1], end_mark[2]
		if (srow > erow) or (srow == erow and scol > ecol) then
			srow, erow = erow, srow
			scol, ecol = ecol, scol
		end

		-- LSP range is 0-indexed for lines
		local range = {
			["start"] = { srow - 1, scol },
			["end"]		= { erow - 1, ecol },
		}

		-- Newer Neovim
		if vim.lsp.buf.format then
			vim.lsp.buf.format({ range = range })
		else
			-- Fallback for older versions
			vim.lsp.buf.range_formatting({}, range["start"], range["end"])
		end

		-- Optional: leave visual mode after formatting
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", true)
	else
		vim.lsp.buf.format()
	end
end

-- One mapping that works in both normal + visual
vim.keymap.set({ "n", "v" }, "<leader>gf", format_visual_or_buffer, { desc = "Format (buffer/selection)" })


