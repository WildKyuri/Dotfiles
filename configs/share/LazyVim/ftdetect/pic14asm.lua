-- Detección del filetype para fuentes PIC14 (MPASM / gpasm).
-- Si el archivo no muestra señales de PIC, se deja como "asm" (x86 y otros).

local MAX_LINES = 400

-- Mnemónicos y registros que no existen en otros ensambladores habituales.
-- Con dos coincidencias basta para considerar el archivo PIC14.
local PIC_TOKENS = {
  "movwf",
  "movf",
  "movlw",
  "btfsc",
  "btfss",
  "banksel",
  "pagesel",
  "clrf",
  "setf",
  "sublw",
  "addlw",
  "iorlw",
  "andlw",
  "xorlw",
  "retlw",
  "clrwdt",
  "retfie",
  "subwf",
  "addwf",
  "andwf",
  "iorwf",
  "xorwf",
  "comf",
  "swapf",
  "decfsz",
  "incfsz",
  "trisa",
  "trisb",
  "trisc",
  "trisd",
  "porta",
  "portb",
  "portc",
  "portd",
  "porte",
  "pclath",
  "intcon",
  "option_reg",
  "fsr",
  "indf",
}

local function buffer_text(bufnr)
  if bufnr and bufnr > 0 and vim.api.nvim_buf_is_valid(bufnr) then
    local loaded = vim.api.nvim_buf_get_lines(bufnr, 0, MAX_LINES, false)
    if #loaded > 0 then
      return table.concat(loaded, "\n")
    end
  end
  return nil
end

local function read_text(path)
  local fd = io.open(path, "r")
  if not fd then
    return nil
  end
  local lines = {}
  for i = 1, MAX_LINES do
    local line = fd:read("*l")
    if not line then
      break
    end
    lines[i] = line
  end
  fd:close()
  return table.concat(lines, "\n")
end

local function looks_like_pic14(path, bufnr)
  local text = buffer_text(bufnr) or read_text(path)
  if not text or text == "" then
    return false
  end

  text = text:lower()

  -- LIST P=16F877A (también con espacios y otros parámetros detrás)
  if text:match("%f[%w_]list%f[^%w_][^\n]*%f[%w_]p%s*=%s*[%a]*%d") then
    return true
  end
  -- PROCESSOR 16F877A o PROCESSOR PIC16F877A
  if text:match("%f[%w_]processor%f[^%w_]%s+[%a]*%d") then
    return true
  end
  -- #include <p16f877a.inc>, #include "p16f877a.inc", include p16f84a.inc
  if text:match("%f[%w_]include%f[^%w_]%s*[<\"]?%a*p%d+%w*%.inc") then
    return true
  end
  -- Directivas propias de MPASM
  if text:match("__%s*config") or text:match("__%s*idloc") then
    return true
  end
  if text:match("%f[%w_]cblock%f[^%w_]") and text:match("%f[%w_]endc%f[^%w_]") then
    return true
  end

  -- Red de seguridad: dos mnemónicos o registros exclusivos de PIC
  local hits = 0
  for _, token in ipairs(PIC_TOKENS) do
    if text:match("%f[%w_]" .. token .. "%f[^%w_]") then
      hits = hits + 1
      if hits >= 2 then
        return true
      end
    end
  end

  return false
end

vim.filetype.add({
  pattern = {
    [".*%.asm"] = function(path, bufnr)
      if looks_like_pic14(path, bufnr) then
        return "pic14asm"
      end
      return nil
    end,
    -- Headers oficiales de gputils: /usr/share/gputils/header/p16f877a.inc
    [".*%.inc"] = function(path, _)
      if path:match("/gputils/header/p%d+%w*%.inc$") then
        return "pic14asm"
      end
      return nil
    end,
  },
})
