local keymap = require("api.keymap")

local M = {
  keymap.set_lazily(
    { "n", "x" },
    "<leader>gl",
    "<cmd>GitLink<cr>",
    { desc = "Copy git permlink to clipboard" }
  ),
  keymap.set_lazily(
    { "n", "x" },
    "<leader>gL",
    "<cmd>GitLink!<cr>",
    { desc = "Open git permlink in browser" }
  ),
  keymap.set_lazily(
    { "n", "x" },
    "<leader>go",
    "<cmd>GitLink local nogit=1<cr>",
    { desc = "Copy local file location to clipboard" }
  ),
}

return M
