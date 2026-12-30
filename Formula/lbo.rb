# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksums and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "d69c6373548c6b9bcba3aa0d60e0d9e38ccd79b3c2d1ca942dbd07cbfac3e143"
  license "PolyForm-Noncommercial-1.0.0"

  depends_on "jq"
  depends_on "uv" # `lbo setup` installs graphify (a Python tool) with it

  # The Rust part of lbo, built by the Release workflow, so installing needs no Rust
  on_macos do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.8.1/lbo-core-0.8.1-aarch64-apple-darwin.tar.gz"
        sha256 "041f7da55f89d582a2c2202891a48d3886f38551d4c76e83532253a8d3230a5c"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.8.1/lbo-core-0.8.1-x86_64-apple-darwin.tar.gz"
        sha256 "de56a782526fe6e592c414b3879e33b83d57626e13bd3c42e963824319139f0f"
      end
    end
  end

  on_linux do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.8.1/lbo-core-0.8.1-aarch64-unknown-linux-musl.tar.gz"
        sha256 "e0856508fb77cf3e6250f91a2a25c64893f9ccaf414c291eaf7c593d93bcfb76"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.8.1/lbo-core-0.8.1-x86_64-unknown-linux-musl.tar.gz"
        sha256 "15746cb0a2ab6c3854f59715ac03c0b4658140f62d3b5105b464e3ec65b11b0a"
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
      `lbo setup` also installs graphify, the local code graph, with uv.
    EOS
  end

  test do
    assert_match "Get started", shell_output("#{bin}/lbo help")
    assert_path_exists libexec/"bin/lbo-core"
    system "git", "init", "-q", "repo" # not in the test's home folder: lbo keeps its state there, outside any repo
    cd("repo") { assert_match "loop: RUN", shell_output("#{bin}/lbo status") }
  end
end
