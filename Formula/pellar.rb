class Pellar < Formula
  desc "App Store Connect release workflows for agents and developers"
  homepage "https://github.com/bayesianhunter/pellar"
  url "https://github.com/bayesianhunter/pellar/releases/download/v0.66.0/pellar-0.66.0-darwin-arm64.tar.gz"
  version "0.66.0"
  sha256 "22449a125fb376f7a6dd196834b846265496902d3993c0851c189551489c8662"
  license "Apache-2.0"

  depends_on :macos
  on_macos do
    depends_on macos: :ventura
  end
  depends_on arch: :arm64

  def install
    bin.install "pellar"
    pkgshare.install "Skills", "Examples", "docs", "THIRD_PARTY_LICENSES"
    pkgshare.install "README.md", "README.zh-Hans.md", "INSTALL.md", "SECURITY.md", "CHANGELOG.md"
    pkgshare.install "LICENSE", "NOTICE", "THIRD_PARTY_NOTICES.md"
    prefix.install_symlink pkgshare/"LICENSE", pkgshare/"NOTICE", pkgshare/"THIRD_PARTY_NOTICES.md"
    doc.install_symlink pkgshare.children
  end

  test do
    require "json"
    isolated_home = testpath/"home"
    isolated_home.mkpath
    ENV["HOME"] = isolated_home.to_s
    ENV["CFFIXED_USER_HOME"] = isolated_home.to_s
    ENV["PELLAR_CONFIG"] = (isolated_home/".config/pellar/config.json").to_s
    ENV.delete_if { |key, _| key.start_with?("ASC_", "APP_STORE_CONNECT_", "API_PRIVATE_KEYS_") }
    assert_equal "0.66.0", JSON.parse(shell_output("#{bin}/pellar version --json")).fetch("data").fetch("version")
    summary = JSON.parse(shell_output("#{bin}/pellar api summary --json")).fetch("data")
    assert_equal false, summary.fetch("credentialAccess")
    assert_equal false, summary.fetch("networkRequests")
    data = JSON.parse(shell_output("#{bin}/pellar init --no-probe --json --non-interactive")).fetch("data")
    assert_equal false, data.fetch("configurationWritten")
    assert_equal false, data.fetch("secretsWritten")
    setup = data.fetch("setup")
    assert_equal "configure", setup.fetch("goal")
    assert_equal "credentials", setup.fetch("stage")
    assert_equal "needs_answer", setup.fetch("status")
    action = setup.fetch("nextAction")
    assert_equal "answer", action.fetch("kind")
    refute_empty action.fetch("questions")
    assert_equal ["pellar", "init"], action.fetch("command").first(2)
    assert_includes action.fetch("command"), "--no-probe"
    assert_includes setup.fetch("notValidated"), "mutation_permissions"
    %w[complete keySetupComplete projectSetup questions nextCommand].each { |field| refute data.key?(field) }
    refute_path_exists isolated_home/".config/pellar/config.json"
    skill = JSON.parse(shell_output("#{bin}/pellar skill --json")).fetch("data").fetch("path")
    assert_equal (pkgshare/"Skills/pellar/SKILL.md").realpath.to_s, skill
    assert_path_exists pkgshare/"Skills/pellar/SKILL.md"
    assert_path_exists doc/"Skills/pellar/SKILL.md"
    assert_path_exists doc/"docs/contract.md"
    assert_path_exists doc/"docs/engine.md"
  end
end
