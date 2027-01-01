# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksums and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "9bfc082911ca053669f5b928c5e33933424676862a3a62f3179a905755110199"
  license "PolyForm-Noncommercial-1.0.0"

  depends_on "jq"
  uses_from_macos "perl"

  # The Rust part of lbo, built by the Release workflow, so installing needs no Rust
  on_macos do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.11.0/lbo-core-0.11.0-aarch64-apple-darwin.tar.gz"
        sha256 "db33516d9299551f94fb94384c03e06511d437c37af35ccd3a5ccc045b303e35"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.11.0/lbo-core-0.11.0-x86_64-apple-darwin.tar.gz"
        sha256 "97c94ba02cc4f2e4f3ce104ae8ef4c0ccce2562e4d054eecd089821fd658e5fc"
      end
    end
  end

  on_linux do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.11.0/lbo-core-0.11.0-aarch64-unknown-linux-musl.tar.gz"
        sha256 "d96dc2fc5c247fc127fbb4d52d6b8d5c9b50631f76d4616dafff5ba734326697"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.11.0/lbo-core-0.11.0-x86_64-unknown-linux-musl.tar.gz"
        sha256 "db409b41998d250c732996efcaf94bb260f9108722d8484869c701a4ad61c3c9"
      end
    end
  end

  def install
    libexec.install Dir["*"]
    resource("core").stage do
      (libexec/"bin").install "lbo-core"
      libexec.install "licenses"
    end
    # opt_libexec stays the same across upgrades, so skill links, agent files and permission rules keep working
    (bin/"lbo").write_env_script libexec/"scripts/lbo.sh", LBO_SKILL_DIR: opt_libexec
    (bin/"lbo-loop").write_env_script libexec/"scripts/loop.sh", LBO_SKILL_DIR: opt_libexec
  end

  def caveats
    <<~EOS
      Run `lbo setup` for the first installation. After an upgrade, open a new agent session.
      Graphify is optional. Normal search works without it.
    EOS
  end

  test do
    assert_match "Get started", shell_output("#{bin}/lbo help")
    assert_match version.to_s, shell_output("#{bin}/lbo --version")
    assert_path_exists libexec/"bin/lbo-core"
    system "git", "init", "-q", "repo" # not in the test's home folder: lbo keeps its state there, outside any repo
    cd("repo") { assert_match "not initialized", shell_output("#{bin}/lbo status") }
  end
end
