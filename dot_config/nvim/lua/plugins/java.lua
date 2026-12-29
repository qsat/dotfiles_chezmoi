-- Java の LSP（jdtls）・Lombok・Spring Boot・テスト・デバッグ一式。
-- 必要な JDK や jdtls は、初めて Java ファイルを開いたときに nvim-java が自分でダウンロードする。
return {
	"nvim-java/nvim-java",
	ft = "java",
	config = function()
		require("java").setup()
		vim.lsp.enable("jdtls")
	end,
}
