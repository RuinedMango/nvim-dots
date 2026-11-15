local capabilities = require("blink.cmp").get_lsp_capabilities()

-- Lets servers ask for a lens refresh after edits instead of leaving counts stale.
capabilities.textDocument = capabilities.textDocument or {}
capabilities.workspace = capabilities.workspace or {}
capabilities.workspace.codeLens = vim.tbl_extend("force", capabilities.workspace.codeLens or {}, {
	refreshSupport = true,
})
capabilities.workspace.inlayHint = vim.tbl_extend("force", capabilities.workspace.inlayHint or {}, {
	refreshSupport = true,
})

vim.lsp.config("*", {
	capabilities = capabilities,
})
require("mason").setup({ ---@since 1.0.0
	install_root_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "mason"),

	PATH = "prepend",

	log_level = vim.log.levels.INFO,

	max_concurrent_installers = 4,

	registries = {
		"github:mason-org/mason-registry",
	},

	providers = {
		"mason.providers.registry-api",
		"mason.providers.client",
	},

	github = {
		download_url_template = "https://github.com/%s/releases/download/%s/%s",
	},

	pip = {
		upgrade_pip = false,

		install_args = {},
	},

	ui = {
		check_outdated_packages_on_open = true,

		border = nil,

		backdrop = 60,

		width = 0.8,

		height = 0.9,

		icons = {
			package_installed = "◍",
			package_pending = "◍",
			package_uninstalled = "◍",
		},

		keymaps = {
			toggle_package_expand = "<CR>",
			install_package = "i",
			update_package = "u",
			check_package_version = "c",
			update_all_packages = "U",
			check_outdated_packages = "C",
			uninstall_package = "X",
			cancel_installation = "<C-c>",
			apply_language_filter = "<C-f>",
			toggle_package_install_log = "<CR>",
			toggle_help = "g?",
		},
	},
})
require("mason-lspconfig").setup({
	ensure_installed = {
		"jdtls",
		"kotlin_lsp",
		"groovyls",
		"gradle_ls",
		"roslyn_ls",
	},

	automatic_enable = true,
})
require("mason-nvim-dap").setup({
	automatic_installation = false,
	ensure_installed = { "delve", "javadbg", "javatest", "coreclr" },
	-- coreclr is installed for its netcoredbg binary; the C# IDE mode registers its own
	-- adapter and configs so the toggle can turn them off.
	handlers = { coreclr = function() end },
})
