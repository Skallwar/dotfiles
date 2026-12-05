return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },

  {
  	"nvim-treesitter/nvim-treesitter",
    -- event = { "BufReadPost", "BufWritePost", "BufNewFile" },
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require("nvim-treesitter").install({
        "c", "rust", "cpp", "lua", "python", "toml", "nix", "perl", "ruby",
        "html", "css", "bash", "devicetree", "vim", "vimdoc", "bitbake", "markdown"
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-context",
    -- event = { "BufReadPost", "BufWritePost", "BufNewFile" },
  },

  {
    "tpope/vim-fugitive",
    cmd = { "G", "Git" },
  },

  {
    "axelf4/vim-strip-trailing-whitespace",
    lazy = false,
    cmd = { "StripTrailingWhitespace" },
  },

  {
    "mfussenegger/nvim-dap",
    event = "VeryLazy",
    dependencies = {
        "rcarriga/nvim-dap-ui",
        "nvim-neotest/nvim-nio",
        "jay-babu/mason-nvim-dap.nvim",
        "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
      require "configs.dap-config"
    end,
  },

  {
    "yetone/avante.nvim",
    -- if you want to build from source then do `make BUILD_FROM_SOURCE=true`
    -- ⚠️  must add this setting! ! !
    build = vim.fn.has("win32") ~= 0
        and "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false"
        or "make",
    event = "VeryLazy",
    version = false, -- Never set this value to "*"! Never!
    ---@module 'avante'
    ---@type avante.Config
    opts = {
      -- add any opts here
      -- this file can contain specific instructions for your project
      instructions_file = "avante.md",
      -- for example
      provider = "openai",
      providers = {
        openai = {
          endpoint = os.getenv("OPENAI_API_ENDPOINT"),
          model = "gpt-5.2",
          api_key_name = "OPENAI_API_KEY",
        },
      },
    },
    dependencies = {
      "MunifTanjim/nui.nvim",
      { "ColinKennedy/mega.cmdparse", dependencies = { "ColinKennedy/mega.logging" } },
      --- The below dependencies are optional,
      "nvim-mini/mini.pick", -- for file_selector provider mini.pick
      "nvim-telescope/telescope.nvim", -- for file_selector provider telescope
      "hrsh7th/nvim-cmp", -- autocompletion for avante commands and mentions
      "Kaiser-Yang/blink-cmp-avante", -- autocompletion for blink.cmp
      "ibhagwan/fzf-lua", -- for file_selector provider fzf
      "folke/snacks.nvim", -- for input provider snacks
      "nvim-tree/nvim-web-devicons", -- or echasnovski/mini.icons
      {
        -- support for image pasting
        "HakonHarnes/img-clip.nvim",
        event = "VeryLazy",
        opts = {
          -- recommended settings
          default = {
            embed_image_as_base64 = false,
            prompt_for_file_name = false,
            drag_and_drop = {
              insert_mode = true,
            },
            -- required for Windows users
            use_absolute_path = true,
          },
        },
      },
      {
        -- Make sure to set this up properly if you have lazy=true
        'MeanderingProgrammer/render-markdown.nvim',
        opts = {
          file_types = {
            "markdown",
            "markdown.Avante" -- until a fix for https://github.com/MeanderingProgrammer/render-markdown.nvim/issues/715 is found
          },
        },
        ft = { "markdown", "Avante" },
      },
    },
  }
}
