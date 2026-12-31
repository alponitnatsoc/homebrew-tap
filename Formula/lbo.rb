# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksums and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "c2840dce8d63e25e91ba6f39dfbded498fcd2665b0ba7fad09cc531841e2cd86"
  license "PolyForm-Noncommercial-1.0.0"

  depends_on "jq"
  uses_from_macos "perl"

  # The Rust part of lbo, built by the Release workflow, so installing needs no Rust
  on_macos do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.0/lbo-core-0.10.0-aarch64-apple-darwin.tar.gz"
        sha256 "ccb884f90c82e95eecc84901e6fad4c04feb0bf3fcff563b38876da254f34864"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.0/lbo-core-0.10.0-x86_64-apple-darwin.tar.gz"
        sha256 "5d79d0253729554416daea88d65020abf53a03f7e6169655c5f0f3195b546722"
      end
    end
  end

  on_linux do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.0/lbo-core-0.10.0-aarch64-unknown-linux-musl.tar.gz"
        sha256 "d5012496324541f205268efe8820c1e7f985e8ff63cfc8edd4c9eb75c639973d"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.10.0/lbo-core-0.10.0-x86_64-unknown-linux-musl.tar.gz"
        sha256 "4939082fdf1f7166b643d17a59c4063140c26a3a7f1a3f666fc337e94ccb002b"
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
    assert_path_exists libexec/"bin/lbo-core"
    system "git", "init", "-q", "repo" # not in the test's home folder: lbo keeps its state there, outside any repo
    cd("repo") { assert_match "not initialized", shell_output("#{bin}/lbo status") }
  end
end
