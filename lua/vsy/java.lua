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

	local cmd = {
		bin,
		"-data",
		workspace,
		-- keep .classpath/.project/.settings/.factorypath out of the project root
		-- (jdtls reads this as a JVM system property, like vscode-java passes it)
		"--jvm-arg=-Djava.import.generatesMetadataFilesAtProjectRoot=false",
	}
	-- Lombok: jdtls must load lombok as a javaagent, or @Getter/@Setter etc. look missing
	local lombok = vim.fn.stdpath("data") .. "/lombok.jar"
	if vim.fn.filereadable(lombok) == 1 then
		table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok)
	else
		vim.notify("lombok.jar not found at " .. lombok .. " — Lombok code will show errors", vim.log.levels.WARN)
	end

	local settings = {
		java = {
			-- keep .classpath/.project/.settings/.factorypath in the jdtls workspace, not the project root
			import = { generatesMetadataFilesAtProjectRoot = false },
		},
	}

	local jdtls = require("jdtls")
	jdtls.start_or_attach({
		cmd = cmd,
		root_dir = root,
		capabilities = require("blink.cmp").get_lsp_capabilities(),
		settings = settings,
		-- also send at initialize: project import runs before didChangeConfiguration arrives
		init_options = { settings = settings },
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

-- ════════════════════════════════════════════════════════════
-- New/empty .java file → fill in package + class skeleton
-- (package from the path after src/<set>/java/, class from the file name)
-- ════════════════════════════════════════════════════════════
local function fill_skeleton(args)
	local buf = args.buf
	local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	if #lines > 1 or (lines[1] or "") ~= "" then
		return -- only touch empty files
	end

	local path = vim.api.nvim_buf_get_name(buf)
	local class = vim.fn.fnamemodify(path, ":t:r")
	if class == "" or class == "package-info" or class == "module-info" then
		return
	end

	local skeleton = {}
	local dir = vim.fn.fnamemodify(path, ":h")
	local pkg = dir:match("/src/[^/]+/java/(.+)$")
	if pkg then
		vim.list_extend(skeleton, { "package " .. pkg:gsub("/", ".") .. ";", "" })
	end
	vim.list_extend(skeleton, { "public class " .. class .. " {", "}" })

	vim.api.nvim_buf_set_lines(buf, 0, -1, false, skeleton)
	-- cursor on the class line: press `o` to start the body
	if vim.api.nvim_get_current_buf() == buf then
		vim.api.nvim_win_set_cursor(0, { #skeleton - 1, 0 })
	end
end

vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
	group = vim.api.nvim_create_augroup("vsy_java_skeleton", { clear = true }),
	pattern = "*.java",
	callback = fill_skeleton,
})
