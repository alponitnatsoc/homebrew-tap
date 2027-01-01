# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksums and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "a0faabe714202831a0d7457965ef17f777638173024dd1175ef3e86df80def11"
  license "PolyForm-Noncommercial-1.0.0"

  # The program of lbo, built by the Release workflow, so installing needs no Rust
  on_macos do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.12.0/lbo-core-0.12.0-aarch64-apple-darwin.tar.gz"
        sha256 "a2af24f725d961ce7f0053d1df299177aa04ec2e13dba56b85c30e5e63571c27"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.12.0/lbo-core-0.12.0-x86_64-apple-darwin.tar.gz"
        sha256 "27932184382b79459b4506bed22694e1adee133dd46f001c00ec618b10043014"
      end
    end
  end

  on_linux do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.12.0/lbo-core-0.12.0-aarch64-unknown-linux-musl.tar.gz"
        sha256 "072570cc654db1b1b9120575d77e181835302167daeeea3bf50b0953bdfcd07a"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.12.0/lbo-core-0.12.0-x86_64-unknown-linux-musl.tar.gz"
        sha256 "217c9f6d4782313354effe7c318027d1cb33e6a2ec821773938b7ef2c2f49614"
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
