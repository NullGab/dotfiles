return {
	"mfussenegger/nvim-jdtls",
	ft = "java",
	config = function()
		local function attach()
			require("jdtls").start_or_attach({
				cmd = { "jdtls" },
				root_dir = vim.fs.root(0, { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }),
			})
		end

		-- lazy runs `config` once, so attach every later Java buffer via FileType
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("JdtlsAttach", { clear = true }),
			pattern = "java",
			callback = attach,
		})
		attach() -- the buffer that triggered loading
	end,
}
