# frozen_string_literal: true

require_relative "chezmoi_helper"

# 実験用設定の起動引数と環境はダミーのnvimで，chezmoiの原本と配置先のファイル種別は実際のNeovimで検証する．
class NeovimTest < ChezmoiTestCase
  def test_neovim_task_preserves_environment_arguments_directory_and_exit_code
    skip "mise is required" unless MISE
    initialize_profile("omarchy")
    # .chezmoirootとexperiments/を含む実際の作業ツリーから，仮ホームにタスクだけを配置する．
    (@home / ".config/mise/conf.d").mkpath
    chezmoi("apply", (@home / ".config/mise/conf.d/nvim-experiment.toml").to_s, source: REPO)
    tool("nvim", <<~'STUB')
      require "json"
      puts JSON.generate(config: ENV.fetch("XDG_CONFIG_HOME"), app: ENV.fetch("NVIM_APPNAME", "nvim"),
        args: ARGV, directory: Dir.pwd)
      exit 17
    STUB
    @env["MISE_AUTO_INSTALL"] = "0"
    @env["MISE_OFFLINE"] = "1"
    arguments = ["file with spaces.txt", "$(touch should-not-exist)", "--help", "--", "-literal"]
    stdout, stderr, status = Open3.capture3(@env, MISE, "run", "--skip-tools", "nvim-experiment", "--",
      *arguments, chdir: @root)

    assert_equal 17, status.exitstatus, stderr
    data = JSON.parse(stdout)

    assert_equal arguments, data.fetch("args")
    assert_equal (REPO / "experiments").to_s, data.fetch("config")
    assert_equal "nvim-experiment", data.fetch("app")
    assert_predicate Pathname.new(data.fetch("config")) / data.fetch("app") / "init.lua", :file?
    assert_equal @root.to_s, data.fetch("directory")
    refute_predicate (@root / "should-not-exist"), :exist?
  end

  def test_neovim_detects_chezmoi_sources_before_target_filetypes
    nvim = resolve_command("nvim")
    skip "Neovim is required" unless nvim

    %w[omarchy fedora].each do |profile|
      initialize_encrypted_profile(profile)
      chezmoi("apply")
      plain = write(@root / "modify_plain.toml", "enabled = true\n")
      external = write(@root / ".chezmoiexternal.toml", "{{ if true }}\n{{ end }}\n")
      externals = write(@root / ".chezmoiexternals/tools.yaml", "{{ if true }}\n{{ end }}\n")
      remove = write(@root / ".chezmoiremove", "{{ if true }}\n{{ end }}\n")
      symlink = write(@root / "symlink_settings.json", "/tmp/settings.json\n")
      symlink_template = write(@root / "symlink_settings.json.tmpl", "{{ .chezmoi.homeDir }}/settings.json\n")
      go_template = write(@root / "example.gotmpl", "{{ if .enabled }}yes{{ end }}\n")
      cases = [
        [REPO / "home/dot_bashrc", "sh"],
        [REPO / "home/dot_bash_profile", "sh"],
        [REPO / "home/.chezmoitemplates/common/.bashrc", "sh"],
        [REPO / "home/.chezmoitemplates/common/.zshrc", "zsh"],
        [REPO / "home/.chezmoitemplates/omarchy/.zshenv", "zsh"],
        [REPO / "home/.chezmoitemplates/#{profile}/.bashrc.tmpl", "template"],
        [REPO / "home/dot_codex/modify_private_config.toml", "template"],
        [REPO / "home/dot_config/private_amp/modify_private_settings.json", "template"],
        [REPO / "home/dot_config/discord/modify_settings.json", "template"],
        [REPO / "home/dot_config/dotfiles/opencode/opencode.json.tmpl", "template"],
        [REPO / "home/.chezmoiignore", "template"],
        [REPO / "home/.chezmoitemplates/common/config/mise/config.toml", "template"],
        [external, "template"],
        [externals, "template"],
        [remove, "template"],
        [symlink, "text"],
        [symlink_template, "template"],
        [go_template, "template"],
        [@home / ".codex/config.toml", "toml"],
        [@home / ".config/amp/settings.json", "json"],
        [plain, "toml"]
      ].map { |path, type| "{ #{path.to_s.to_json}, #{type.to_json} }" }.join(",\n")
      script = write(@root / "filetypes.lua", <<~LUA)
        vim.opt.rtp:prepend(#{(@home / ".config/nvim").to_s.to_json})
        dofile(#{(@home / ".config/nvim/lua/config/options.lua").to_s.to_json})
        assert(vim.treesitter.language.get_lang("template") == "gotmpl")
        -- 構文強調による後付けのis_bashを検出結果と取り違えないようにする．
        vim.cmd("syntax off")
        local events = {}
        vim.api.nvim_create_autocmd("FileType", {
          callback = function(event)
            if event.match == "sh" then
              assert(vim.b[event.buf].is_bash == 1, event.file)
            end
            table.insert(events, event.match)
          end,
        })
        for _, case in ipairs({ #{cases} }) do
          events = {}
          vim.cmd("edit " .. vim.fn.fnameescape(case[1]))
          assert(vim.bo.filetype == case[2], vim.inspect({ case, vim.bo.filetype }))
          if case[2] == "template" then
            assert(vim.b.autoformat == false, "template must be formatted explicitly")
          end
          assert(vim.deep_equal(events, { case[2] }), vim.inspect(events))
        end
        vim.cmd("qa!")
      LUA
      checked_command(nvim, "--clean", "--headless", "-i", "NONE", "-l", script.to_s)
      reset_home
    end
  end
end
