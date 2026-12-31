# Homebrew formula template for the lbo command. packaging/homebrew/bump.sh fills in the version and
# checksums and writes Formula/lbo.rb into a tap clone (github.com/alponitnatsoc/homebrew-tap).
class Lbo < Formula
  desc "Quota-budgeted agent loops for Claude Code and Codex"
  homepage "https://github.com/alponitnatsoc/lbo"
  url "https://github.com/alponitnatsoc/lbo/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "44ee2f778150f9637c0a34de2f598d0c0111cb31a410345b1b8244ff0ac62dbb"
  license "PolyForm-Noncommercial-1.0.0"

  depends_on "jq"
  depends_on "uv" # `lbo setup` installs graphify (a Python tool) with it

  # The Rust part of lbo, built by the Release workflow, so installing needs no Rust
  on_macos do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.1/lbo-core-0.9.1-aarch64-apple-darwin.tar.gz"
        sha256 "4a4e71337677fa324a66fae34e9be18a35f4ded12bbae1d4e92c40d8539e5907"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.1/lbo-core-0.9.1-x86_64-apple-darwin.tar.gz"
        sha256 "e3c225d4730b5c9d471921c9335ade0828dfa3e47d5ab563e69806a7d3b1b284"
      end
    end
  end

  on_linux do
    on_arm do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.1/lbo-core-0.9.1-aarch64-unknown-linux-musl.tar.gz"
        sha256 "97a36bf6d73208fb46cd35386242044c5725aaf8e03f835bd81e29265ba9d1e0"
      end
    end
    on_intel do
      resource "core" do
        url "https://github.com/alponitnatsoc/lbo/releases/download/v0.9.1/lbo-core-0.9.1-x86_64-unknown-linux-musl.tar.gz"
        sha256 "99d9dafd506b9cb7068f62c10cbfc811aae957e330f04491fb49dd3b455169a0"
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
