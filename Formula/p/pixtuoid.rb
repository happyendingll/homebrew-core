class Pixtuoid < Formula
  desc "Terminal pixel-art office for AI coding agents"
  homepage "https://github.com/pixtuoid/pixtuoid"
  url "https://github.com/pixtuoid/pixtuoid/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "8b761c22c4639e53e0df3c439bc8c0d8e42e0bd1b78154df3eede7348bb67d6b"
  license "MIT"
  head "https://github.com/pixtuoid/pixtuoid.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "71423fd7ed12b489b0e0f621da4b1bf60afc058df12bd0791e0b5c8ef565ab18"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", "--locked", "--target", "host-tuple"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/pixtuoid")
    system "cargo", "install", *std_cargo_args(path: "crates/pixtuoid-hook")

    (man1/"pixtuoid.1").write Utils.safe_popen_read(bin/"pixtuoid", "man")
    generate_completions_from_executable(bin/"pixtuoid", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pixtuoid --version")

    # The test sandbox denies binding the default endpoint under /tmp
    ENV["XDG_RUNTIME_DIR"] = testpath
    assert_match "delivered a test event", shell_output("#{bin}/pixtuoid doctor")
  end
end
