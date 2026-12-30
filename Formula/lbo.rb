# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksum and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "2446db69c7a9b336c187401f320e9b2e78e4b71d4dca1f44e20873f5998bcbaf"
  license "PolyForm-Noncommercial-1.0.0"

  depends_on "jq"
  depends_on "uv" # `lbo setup` installs graphify (a Python tool) with it

  def install
    libexec.install Dir["*"]
    # opt_libexec stays the same across upgrades, so skill links, agent files and permission rules keep working
    (bin/"lbo").write_env_script libexec/"scripts/lbo.sh", LBO_SKILL_DIR: opt_libexec
    (bin/"lbo-loop").write_env_script libexec/"scripts/loop.sh", LBO_SKILL_DIR: opt_libexec
  end

  def caveats
    <<~EOS
      Run `lbo setup` now and after every `brew upgrade lbo`, so Claude Code and Codex use this version.
      `lbo setup` also installs graphify, the local code graph, with uv.
    EOS
  end

  test do
    assert_match "Get started", shell_output("#{bin}/lbo help")
  end
end
