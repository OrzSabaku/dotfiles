# frozen_string_literal: true

require_relative "test_helper"

class NvimFcitxTest < RepositoryTest
  def test_focus_loss_cancels_pending_switches_until_focus_returns
    nvim = resolve_command("nvim")
    skip "Neovim is required" unless nvim
    @env["SSH_CONNECTION"] = nil
    tool("fcitx5-remote", "")
    script = write(@root / "focus.lua", <<~'LUA')
      local events = {}
      vim.system = function()
        table.insert(events, "start")
        return {
          is_closing = function() return false end,
          kill = function() table.insert(events, "cancel") end,
        }
      end
      dofile("home/dot_config/nvim/lua/config/autocmds.lua")
      local function edit()
        vim.api.nvim_feedkeys(vim.keycode("ix<Esc>"), "nx", false)
      end
      edit()
      vim.cmd("doautocmd FocusLost")
      edit()
      vim.cmd("doautocmd FocusGained")
      edit()
      vim.fn.writefile(events, vim.env.HOME .. "/events")
    LUA
    checked_command(nvim, "--headless", "-u", "NONE", "-i", "NONE", "-l", script.to_s)

    assert_equal ["start", "cancel", "start"], (@home / "events").read.lines(chomp: true)
  end

  def test_returning_from_text_input_disables_ime_but_deleting_does_not
    nvim = resolve_command("nvim")
    skip "Neovim is required" unless nvim
    @env["SSH_CONNECTION"] = nil
    tool("fcitx5-remote", 'File.open(File.join(Dir.home, "calls"), "a") { |f| f.puts ARGV.join(" ") }')
    script = write(@root / "input.lua", <<~'LUA')
      dofile("home/dot_config/nvim/lua/config/autocmds.lua")
      vim.api.nvim_feedkeys(vim.keycode("iabc<Esc>Rz<Esc>/abc<Esc>dd"), "nx", false)
      vim.wait(2000, function()
        local path = vim.env.HOME .. "/calls"
        return vim.fn.filereadable(path) == 1 and #vim.fn.readfile(path) >= 3
      end)
    LUA
    checked_command(nvim, "--headless", "-u", "NONE", "-i", "NONE", "-l", script.to_s)

    assert_equal ["-c", "-c", "-c"], (@home / "calls").read.lines(chomp: true)
  end
end
