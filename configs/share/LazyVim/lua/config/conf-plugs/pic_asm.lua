-- LSP propio para ensamblador PIC14: /opt/tools-pic/pic-asm-lsp
-- Se registra con la API nativa de Neovim (0.11+), sin Mason.
-- Funciona igual al abrir el .asm desde picas o directamente con `nvim archivo.asm`.

local server = "/opt/tools-pic/pic-asm-lsp"

if vim.fn.executable(server) ~= 1 or not (vim.lsp and vim.lsp.config and vim.lsp.enable) then
  return
end

local config = {
  cmd = { server },
  filetypes = { "pic14asm" },
  root_dir = function(bufnr, on_dir)
    local name = vim.api.nvim_buf_get_name(bufnr)
    on_dir(name ~= "" and vim.fs.dirname(name) or nil)
  end,
  single_file_support = true,
}

vim.lsp.config("pic14asm", config)

-- vim.lsp.enable() se encarga de adjuntar el cliente cada vez que un buffer
-- toma el filetype pic14asm, sin importar si el archivo se abrió con
-- `nvim archivo.asm`, con `:e archivo.asm` o desde el menú picas.
vim.lsp.enable("pic14asm")

-- Comando manual para archivos que la detección automática no reconoce
-- (por ejemplo un .asm nuevo y vacío): fuerza el filetype y arranca el LSP.
vim.api.nvim_create_user_command("PicAsmLsp", function()
  local bufnr = vim.api.nvim_get_current_buf()
  vim.bo[bufnr].filetype = "pic14asm"
  vim.defer_fn(function()
    if not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end
    if #vim.lsp.get_clients({ bufnr = bufnr, name = "pic14asm" }) > 0 then
      vim.notify("pic-asm-lsp activo en este buffer", vim.log.levels.INFO)
      return
    end
    pcall(vim.lsp.start, config, { bufnr = bufnr })
    if #vim.lsp.get_clients({ bufnr = bufnr, name = "pic14asm" }) > 0 then
      vim.notify("pic-asm-lsp activo en este buffer", vim.log.levels.INFO)
    else
      vim.notify("No pude iniciar pic-asm-lsp (revisa " .. server .. ")", vim.log.levels.ERROR)
    end
  end, 300)
end, { desc = "Forzar filetype PIC14 y activar el LSP en este buffer" })
