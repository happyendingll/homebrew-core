class Flow < Formula
  desc "Static type checker for JavaScript"
  homepage "https://flow.org/"
  url "https://github.com/meta/flow/archive/refs/tags/v0.347.0.tar.gz"
  sha256 "43fbd9cabd0f122a83aa683345cca5ecdc881e45c301c948a3234f5ea05a558f"
  license "MIT"
  head "https://github.com/meta/flow.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "633ca304d850d35e9956e9b77c53cec5fc43b8577575ca008a1dc637b14141c7"
  end

  depends_on "rust" => :build

  conflicts_with "flow-cli", "flow-control", because: "both install `flow` binaries"

  allow_network_access! :test

  def fetch
    # TODO: Try removing generate-lockfile in next release. cargo fails with current Cargo.lock.
    system "cargo", "generate-lockfile", "--manifest-path", "rust_port/crates/flow_cli/Cargo.toml"
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "rust_port/crates/flow_cli/Cargo.toml"
  end

  def install
    ENV["RUSTC_BOOTSTRAP"] = "1"
    system "cargo", "install", *std_cargo_args(path: "rust_port/crates/flow_cli")

    # Resulting binary name is `flow_cli` but in the release artifacts it is renamed to `flow`
    # https://github.com/meta/flow/blob/main/.github/workflows/build_and_test.yml
    mv bin/"flow_cli", bin/"flow"

    bash_completion.install "resources/shell/bash-completion" => "flow-completion.bash"
    zsh_completion.install_symlink bash_completion/"flow-completion.bash" => "_flow"
  end

  test do
    system bin/"flow", "init", testpath
    (testpath/"test.js").write <<~JS
      /* @flow */
      var x: string = 123;
    JS
    expected = /Found 1 error/
    assert_match expected, shell_output("#{bin}/flow check #{testpath}", 2)
  end
end
