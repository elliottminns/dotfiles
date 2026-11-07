return {
  "HiPhish/rainbow-delimiters.nvim",
  lazy = false,
  init = function()
    vim.g.rainbow_delimiters = {
      condition = function(bufnr)
        -- Neovim can return nil instead of throwing when no parser exists.
        local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
        return ok and parser ~= nil
      end,
    }
  end,
}
