-- ════════════════════════════════════════════════════════════
-- Java LSP via nvim-jdtls
-- jdtls is started here per buffer, NOT via vim.lsp.enable (lsp.lua).
-- Server binary: `:MasonInstall jdtls` (needs Java 21+).
-- ════════════════════════════════════════════════════════════
local root_markers = {
	"gradlew",
	"mvnw",
	"settings.gradle",
	"settings.gradle.kts",
	"pom.xml",
	"build.gradle",
	"build.gradle.kts",
	".git",
}

local function jdtls_cmd()
	local mason_bin = vim.fn.stdpath("data") .. "/mason/bin/jdtls"
	if vim.fn.executable(mason_bin) == 1 then
		return mason_bin
	end
	if vim.fn.executable("jdtls") == 1 then
		return "jdtls"
	end
end

local function start()
	local bin = jdtls_cmd()
	if not bin then
		vim.notify("jdtls not found — run :MasonInstall jdtls", vim.log.levels.WARN)
		return
	end

	local root = vim.fs.root(0, root_markers) or vim.fn.getcwd()
	-- one workspace dir per project (name + path hash avoids collisions)
	local workspace = vim.fn.stdpath("cache")
		.. "/jdtls/"
		.. vim.fn.fnamemodify(root, ":t")
		.. "-"
		.. vim.fn.sha256(root):sub(1, 8)

	local jdtls = require("jdtls")
	jdtls.start_or_attach({
		cmd = { bin, "-data", workspace },
		root_dir = root,
		capabilities = require("blink.cmp").get_lsp_capabilities(),
	})

	-- Java-only refactor keymaps (<leader>j…)
	local function map(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { buffer = true, desc = desc })
	end
	require("which-key").add({ { "<leader>j", group = "Java", buffer = 0 } })
	map("n", "<leader>jo", jdtls.organize_imports, "Organize imports")
	map({ "n", "x" }, "<leader>jv", jdtls.extract_variable, "Extract variable")
	map({ "n", "x" }, "<leader>jc", jdtls.extract_constant, "Extract constant")
	map("x", "<leader>jm", function()
		jdtls.extract_method(true)
	end, "Extract method")
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("vsy_java", { clear = true }),
	pattern = "java",
	callback = start,
})
