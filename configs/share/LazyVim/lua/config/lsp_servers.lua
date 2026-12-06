-- ~/.config/nvim/lua/config/lsp_servers.lua
return {
  lsp_servers = {
    "lua_ls",
    "tailwindcss",
    "cssls",
    "html",
    "eslint",
    "jsonls",
    "vtsls",
    "intelephense",
    "emmet_ls",
    "pyright",
    "clangd",
    -- "csharp_ls",
    "jdtls",
    "bashls",
    "arduino_language_server",
  },

  null_servers = {
    -- "stylua",
    "eslint",
    "prettierd",
    "black",
    "clang_format",
    "csharpier",
    "google-java-format",
  },

  -- Mapeo de LSP a DAP (para debugging.lua)
  lsp_to_dap = {
    python3 = "debugpy", -- Python
    csharp = "netcoredbg",
    cpp = "codelldb", -- C/C++
    c = "cpp",
    "js-debug-adapter", -- JavaScript/TypeScript
    "java-debug-adapter", -- Java
  },

  -- Configuraciones especiales para servidores LSP
  special_configs = {
    jdtls = {
      handlers = {
        ["language/status"] = function() end,
        ["$/progress"] = function() end,
      },
    },
    pyright = {
      handlers = {
        ["$/progress"] = function() end,
      },
    },
    emmet_ls = {
      filetypes = {
        "html",
        "css",
        "scss",
        "javascript",
        "javascriptreact",
        "typescriptreact",
        "php", -- activa Emmet en PHP
      },
    },
    arduino_language_server = {
      cmd = {
        "arduino-language-server",
        "-cli-config",
        vim.fn.expand("~/.arduino15/arduino-cli.yaml"),
      },
      -- Arduino Language Server 0.7.7 solo puede leer ediciones con un único rango.
      capabilities = { textDocument = { completion = { completionItem = { insertReplaceSupport = false } } } },
      root_dir = function(bufnr, on_dir)
        local filename = vim.api.nvim_buf_get_name(bufnr)
        if filename == "" then
          return
        end
        local root = vim.fs.dirname(filename)
        local main = vim.fs.joinpath(root, vim.fs.basename(root))
        if vim.fn.filereadable(main .. ".ino") == 0 and vim.fn.filereadable(main .. ".pde") == 0 then
          vim.notify_once("Arduino: falta el archivo principal " .. main .. ".ino", vim.log.levels.WARN)
          return
        end
        -- Arduino CLI lee la placa del sketch; una placa global rompería los demás cores.
        if vim.fn.filereadable(vim.fs.joinpath(root, "sketch.yaml")) == 0 then
          vim.notify_once(
            "Arduino: configura la placa del sketch con arduino-cli board attach: " .. root,
            vim.log.levels.WARN
          )
          return
        end
        on_dir(root)
      end,
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
        client.server_capabilities.documentOnTypeFormattingProvider = nil
      end,
    },
  },
}
