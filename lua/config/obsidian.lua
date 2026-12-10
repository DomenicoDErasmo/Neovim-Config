require("obsidian").setup({
  workspaces = {
    { name = "notes", path = "~/notes/" },
  },

  ui = { enable = false },

  picker = { name = "telescope.nvim" },

  -- Use the title as the filename instead of an auto-generated ID.
  note_id_func = function(title)
    return title or tostring(os.time())
  end,

  legacy_commands = false,

  callbacks = {
    -- Satisfy markdownlint MD041 (first line should be a top-level heading):
    -- if the first content line after the frontmatter isn't an H1, insert
    -- `# <page name>` there.
    pre_write_note = function(note)
      local buf = note.bufnr or vim.api.nvim_get_current_buf()
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

      -- Index (0-based) of the first line after the frontmatter block.
      local start = 0
      if lines[1] == "---" then
        for i = 2, #lines do
          if lines[i] == "---" then
            start = i
            break
          end
        end
      end

      -- Skip blank lines to find the first content line.
      local first = start
      while lines[first + 1] and lines[first + 1]:match("^%s*$") do
        first = first + 1
      end
      if lines[first + 1] and lines[first + 1]:match("^#%s") then
        return
      end

      local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t:r")
      local header = { "# " .. name }
      if lines[first + 1] then
        table.insert(header, "") -- blank line before existing content
      end
      -- Blank line between frontmatter and header (obsidian.nvim inserts the
      -- frontmatter after this callback when the note doesn't have one yet).
      table.insert(header, 1, "")
      vim.api.nvim_buf_set_lines(buf, start, first, false, header)
    end,
  },
})
