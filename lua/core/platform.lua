local M = {}

M.is_nixos = vim.env.NVIM_ON_NIXOS == "1"

return M
