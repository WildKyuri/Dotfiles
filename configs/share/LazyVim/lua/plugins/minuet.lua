return {
  {
    "milanglacier/minuet-ai.nvim",
    config = function()
      require("minuet").setup({
        provider = "openai_fim_compatible",
        n_completions = 1,
        context_window = 512,
        throttle = 500,
        debounce = 300,
        provider_options = {
          openai_fim_compatible = {
            api_key = "TERM",
            name = "Ollama",
            end_point = "http://localhost:11434/v1/completions",
            model = "qwen2.5-coder:3b",
            optional = { max_tokens = 56, top_p = 0.9 },
          },
        },
        virtualtext = {
          -- Solo texto fantasma; sin fuentes de blink/nvim-cmp.
          auto_trigger_ft = {
            "lua",
            "python",
            "cs",
            "c",
            "cpp",
            "javascript",
            "javascriptreact",
            "typescript",
            "typescriptreact",
            "bash",
            "sh",
            "php",
            "java",
            "html",
            "css",
            "scss",
            "less",
            "json",
            "jsonc",
            "arduino",
          },
          keymap = {
            accept = "<A-y>",
            accept_line = "<A-u>",
            next = "<A-]>",
            prev = "<A-[>",
            dismiss = "<A-e>",
          },
        },
      })
    end,
  },
}
