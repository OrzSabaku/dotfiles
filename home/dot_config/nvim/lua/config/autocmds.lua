-- 技術用語が多い Markdown では，必要なときだけスペルチェックを使う．
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("markdown_spell", { clear = true }),
  pattern = "markdown",
  callback = function()
    vim.opt_local.spell = false
  end,
})

-- 文字入力から戻ったときだけ英数に切り替え，通常の移動や削除では外部コマンドを呼ばない．
if not vim.env.SSH_CONNECTION and vim.fn.executable("fcitx5-remote") == 1 then
  vim.api.nvim_create_autocmd("ModeChanged", {
    group = vim.api.nvim_create_augroup("fcitx_normal", { clear = true }),
    pattern = { "i*:n", "R*:n", "c*:n" },
    callback = function()
      vim.system({ "fcitx5-remote", "-c" })
    end,
  })
end
