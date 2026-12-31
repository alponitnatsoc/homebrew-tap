# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksums and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "88a5c3cee7b88cfbd519be8165ee0e340378f38fd8ced29432ef39cbf570481c"
  license "PolyForm-Noncommercial-1.0.0"

  depends_on "jq"
  depends_on "uv" # `lbo setup` installs graphify (a Python tool) with it

  # The Rust part of lbo, built by the Release workflow, so installing needs no Rust
  on_macos do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.0/lbo-core-0.9.0-aarch64-apple-darwin.tar.gz"
        sha256 "0e61ccfaa3841b7de8030274fcc32048dea58e7b920614c32a7b0cb90406550c"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.0/lbo-core-0.9.0-x86_64-apple-darwin.tar.gz"
        sha256 "c012a0e2f737ebe09cb325a98f649307f82299319a9a9f1a7e89a4dc242c312a"
      end
    end
  end

  on_linux do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.0/lbo-core-0.9.0-aarch64-unknown-linux-musl.tar.gz"
        sha256 "a413cf76841b915369add8cc16f6d15d8fca8b9e63fe9f252e87d965e287ff23"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.0/lbo-core-0.9.0-x86_64-unknown-linux-musl.tar.gz"
        sha256 "486170404cc7072f50acebf09f1addacec0f3a4f33abd6b79cc42f7503b7aa9a"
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
