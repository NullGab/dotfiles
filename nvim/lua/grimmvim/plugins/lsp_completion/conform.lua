return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	opts = {
		formatters_by_ft = {
			javascript = { "biome" },
			typescript = { "biome" },
			javascriptreact = { "biome" },
			typescriptreact = { "biome" },
			json = { "biome" },
			jsonc = { "biome" },
			svelte = { "prettier" },
			css = { "biome" },
			html = { "prettier" },
			yaml = { "prettier" },
			markdown = { "prettier" },
			graphql = { "prettier" },
			liquid = { "prettier" },
			lua = { "stylua" },
			python = { "isort", "black" },
			rust = { "rustfmt" }, -- installed by rustup, not mason
			sql = { "sql_formatter" },
			mysql = { "sql_formatter" },
			plsql = { "sql_formatter" },
			pgsql = { "sql_formatter" },
		},
		format_on_save = {
			lsp_format = "fallback",
			timeout_ms = 1000,
		},
		formatters = {
			-- edition for loose .rs files; Cargo.toml wins inside a project
			rustfmt = { options = { default_edition = "2024" } },
			-- PostgreSQL dialect, uppercase keywords
			sql_formatter = {
				prepend_args = { "--language", "postgresql", "--config", '{"keywordCase": "upper"}' },
			},
		},
	},
	keys = {
		{
			mode = { "n", "v" },
			"<leader>Fm",
			function()
				require("conform").format({
					lsp_format = "fallback",
					timeout_ms = 1000,
				})
			end,
			desc = "Conform: Format Manually",
		},
	},
}
