# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksums and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "32ef627cd387d48d5e54d2427d2b0cd9a9d5ae5e3f2f3c02dcd667a31a5c6791"
  license "PolyForm-Noncommercial-1.0.0"

  depends_on "jq"
  uses_from_macos "perl"

  # The Rust part of lbo, built by the Release workflow, so installing needs no Rust
  on_macos do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.1/lbo-core-0.10.1-aarch64-apple-darwin.tar.gz"
        sha256 "4431533ff69745c742d9920db706f857e0a6b1dfe37f322b971b44fffdb33bed"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.1/lbo-core-0.10.1-x86_64-apple-darwin.tar.gz"
        sha256 "92ea1dd32d8adeac895ffb5041d070c0c6204e2a4fa400809528a7207cb28b0b"
      end
    end
  end

  on_linux do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.1/lbo-core-0.10.1-aarch64-unknown-linux-musl.tar.gz"
        sha256 "4bdf79ff9827681f2f7be643c6e0893e75c80b53c87b4f24aee7522d1c92ad02"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.1/lbo-core-0.10.1-x86_64-unknown-linux-musl.tar.gz"
        sha256 "9c41e065e7c6c9c14d9546111eadc1eeeebdcb25ffdcfbdf0b4adad9fc1e1b8a"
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
      Run `lbo setup` now and after every `brew upgrade lbo`, so Claude Code and Codex use this version.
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
