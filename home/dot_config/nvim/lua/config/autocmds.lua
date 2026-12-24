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
  local group = vim.api.nvim_create_augroup("fcitx_normal", { clear = true })
  local focused = true
  local pending = {}

  -- Fcitx5 は処理時点の入力先を使うため，別アプリに移ったら未完了の要求を止める．
  vim.api.nvim_create_autocmd({ "FocusLost", "FocusGained" }, {
    group = group,
    callback = function(event)
      focused = event.event == "FocusGained"
      if not focused then
        for job in pairs(pending) do
          if not job:is_closing() then
            job:kill("sigterm")
          end
        end
      end
    end,
  })

  vim.api.nvim_create_autocmd("ModeChanged", {
    group = group,
    pattern = { "i*:n", "R*:n", "c*:n" },
    callback = function()
      if focused then
        local job
        job = vim.system({ "fcitx5-remote", "-c" }, {}, function()
          pending[job] = nil
        end)
        pending[job] = true
      end
    end,
  })
end
