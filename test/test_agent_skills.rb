# frozen_string_literal: true

require_relative "chezmoi_helper"

# 共通Skillsが管理外Skillsを保ったまま配置され，複数エージェントから重複なく認識・更新・削除できることを確かめる．
class AgentSkillsTest < ChezmoiTestCase
  CODEX = resolve_command("codex")
  OPENCODE = resolve_command("opencode")

  def test_shared_skill_deploys_on_omarchy_and_preserves_unmanaged_skills
    initialize_encrypted_profile("omarchy")
    unmanaged = seed_unmanaged_skills
    chezmoi("apply")

    assert_shared_skill_deployed
    assert_unmanaged_skills_preserved(unmanaged)
    assert_empty chezmoi("diff")
    chezmoi("verify")
  end

  def test_shared_skill_deploys_on_fedora_and_preserves_unmanaged_skills
    initialize_encrypted_profile("fedora")
    unmanaged = seed_unmanaged_skills
    chezmoi("apply")

    assert_shared_skill_deployed
    assert_unmanaged_skills_preserved(unmanaged)
    assert_empty chezmoi("diff")
    chezmoi("verify")
  end

  def test_skill_update_revert_and_destroy_sync_without_touching_unmanaged_skills
    initialize_encrypted_profile("omarchy")
    unmanaged = seed_unmanaged_skills
    chezmoi("apply")

    source_skill = @source / "dot_agents/skills/chezmoi-dotfiles/SKILL.md"
    original = source_skill.read
    source_skill.write(original.sub("Safely edit, preview, test, and apply", "Updated workflow for"))
    chezmoi("apply")

    assert_includes (@home / ".agents/skills/chezmoi-dotfiles/SKILL.md").read, "Updated workflow for"
    assert_includes (@home / ".claude/skills/chezmoi-dotfiles/SKILL.md").read, "Updated workflow for"

    source_skill.write(original)
    chezmoi("apply")

    assert_equal original, (@home / ".claude/skills/chezmoi-dotfiles/SKILL.md").read

    chezmoi("destroy", "--force", "--recursive",
      (@home / ".agents/skills/chezmoi-dotfiles").to_s,
      (@home / ".claude/skills/chezmoi-dotfiles").to_s)

    refute_predicate @home / ".agents/skills/chezmoi-dotfiles", :exist?
    refute_predicate @home / ".claude/skills/chezmoi-dotfiles", :exist?
    refute_predicate @home / ".claude/skills/chezmoi-dotfiles", :symlink?
    assert_unmanaged_skills_preserved(unmanaged)
  end

  def test_codex_and_opencode_recognize_managed_skill_once_and_reflect_updates_and_removal
    skip "codex is required" unless CODEX
    skip "opencode is required" unless OPENCODE

    tool("mise", "exit 0")
    initialize_encrypted_profile("omarchy")
    unmanaged = seed_unmanaged_skills
    chezmoi("apply")
    project = @root / "project"
    project.mkpath

    with_opencode_server(project) do |url|
      initial = wait_for_opencode_skill(url, project) { |list| list.find { |s| s["id"] == "chezmoi-dotfiles" } }

      assert_equal 1, opencode_skills(url, project).count { |s| s["id"] == "chezmoi-dotfiles" }
      assert_equal (@home / ".agents/skills/chezmoi-dotfiles/SKILL.md").to_s, initial.fetch("path")
      assert_equal 1, codex_skill_lines(project, "chezmoi-dotfiles").size

      source_skill = @source / "dot_agents/skills/chezmoi-dotfiles/SKILL.md"
      source_skill.write(source_skill.read.sub("Safely edit, preview, test, and apply", "Updated workflow for"))
      chezmoi("apply")

      updated = wait_for_opencode_skill(url, project) do |list|
        list.find { |s| s["id"] == "chezmoi-dotfiles" && s["description"].include?("Updated workflow for") }
      end

      updated_codex = codex_skill_lines(project, "chezmoi-dotfiles")

      assert_includes updated.fetch("description"), "Updated workflow for"
      assert_equal 1, updated_codex.size
      assert_includes updated_codex.first, "Updated workflow for"

      chezmoi("destroy", "--force", "--recursive",
        (@home / ".agents/skills/chezmoi-dotfiles").to_s,
        (@home / ".claude/skills/chezmoi-dotfiles").to_s)
      wait_for_opencode_skill(url, project) { |list| list.none? { |s| s["id"] == "chezmoi-dotfiles" } }

      assert_empty codex_skill_lines(project, "chezmoi-dotfiles")
      refute_predicate @home / ".claude/skills/chezmoi-dotfiles", :exist?
      refute_predicate @home / ".claude/skills/chezmoi-dotfiles", :symlink?
      assert_unmanaged_skills_preserved(unmanaged)
    end
  end

  private

  def assert_shared_skill_deployed
    agent_skill = @home / ".agents/skills/chezmoi-dotfiles/SKILL.md"
    claude_skill = @home / ".claude/skills/chezmoi-dotfiles"

    assert_predicate agent_skill, :file?
    refute_predicate agent_skill, :symlink?
    assert_predicate claude_skill, :symlink?
    assert_equal (@home / ".agents/skills/chezmoi-dotfiles").to_s, claude_skill.readlink.to_s
    assert_equal agent_skill.read, (claude_skill / "SKILL.md").read
    refute_predicate @home / ".codex/skills/chezmoi-dotfiles", :exist?
    refute_predicate @home / ".config/opencode/skills/chezmoi-dotfiles", :exist?
  end

  def assert_unmanaged_skills_preserved(unmanaged)
    unmanaged.each do |path, content|
      assert_equal content, path.read, "unmanaged skill #{path} should remain unchanged"
    end
  end

  def seed_unmanaged_skills
    fixtures = {
      @home / ".agents/skills/unmanaged-agent/SKILL.md" => "---\nname: unmanaged-agent\ndescription: keep\n---\n",
      @home / ".claude/skills/unmanaged-claude/SKILL.md" => "---\nname: unmanaged-claude\ndescription: keep\n---\n",
      @home / ".claude/skills/synced/example/SKILL.md" => "---\nname: synced-example\ndescription: keep\n---\n",
      @home / ".codex/skills/unmanaged-codex/SKILL.md" => "---\nname: unmanaged-codex\ndescription: keep\n---\n",
      @home / ".config/opencode/skills/unmanaged-opencode/SKILL.md" =>
        "---\nname: unmanaged-opencode\ndescription: keep\n---\n"
    }
    fixtures.each { |path, content| write(path, content) }
    fixtures
  end

  def codex_skill_lines(project, skill_name)
    env = @env.merge("CODEX_HOME" => (@home / ".codex").to_s)
    stdout, stderr, status = Open3.capture3(
      env, CODEX, "debug", "-c", "features.omit_skill_descriptions=false", "prompt-input", chdir: project
    )

    assert_predicate status, :success?, stderr
    section = JSON.parse(stdout).flat_map { |item| item.fetch("content", []) }
      .map { |entry| entry["text"].to_s }
      .find { |text| text.include?("<skills_instructions>") }

    assert section, "skills_instructions not found in codex output"
    section.lines(chomp: true).select { |line| line.start_with?("- #{skill_name}:") }
  end

  def with_opencode_server(project)
    [@root / "data", @root / "state", @root / "cache"].each(&:mkpath)
    log_path = @root / "opencode-serve.log"
    env = @env.merge("OPENCODE_SERVER_PASSWORD" => "testpw", "MISE_OFFLINE" => "1", "MISE_AUTO_INSTALL" => "0")
    pid = Process.spawn(
      env, OPENCODE, "serve", "--port", "0",
      pgroup: true, chdir: project.to_s, out: log_path.to_s, err: [:child, :out]
    )
    url = wait_for_server_url(log_path)
    yield url
  ensure
    terminate_process_group(pid) if pid
  end

  def terminate_process_group(pid)
    Process.kill("TERM", -pid)
    Process.wait(pid)
  rescue Errno::ESRCH, Errno::ECHILD
    nil
  end

  def wait_for_server_url(log_path)
    100.times do
      if log_path.exist? && (match = log_path.read.match(/^server listening on (http:\/\/\S+)/))
        return match[1]
      end

      sleep 0.1
    end

    flunk "OpenCode server did not start:\n#{log_path.exist? ? log_path.read : ''}"
  end

  def opencode_skills(url, project)
    env = @env.merge("OPENCODE_PASSWORD" => "testpw")
    stdout = checked_command(OPENCODE, "api", "--server", url, "skill.list", env: env, directory: project)
    JSON.parse(stdout).fetch("data")
  end

  def wait_for_opencode_skill(url, project)
    100.times do
      result = yield opencode_skills(url, project)
      return result if result

      sleep 0.1
    end

    flunk "Timed out waiting for OpenCode skill state; got #{opencode_skills(url, project).inspect}"
  end
end
