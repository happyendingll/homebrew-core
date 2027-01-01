class Mq < Formula
  desc "Jq-like command-line tool for markdown processing"
  homepage "https://mqlang.org/"
  license "MIT"
  head "https://github.com/harehare/mq.git", branch: "main"

  stable do
    url "https://github.com/harehare/mq/archive/refs/tags/v0.12.0.tar.gz"
    sha256 "35c0fcbc7115fabb9f04fb80eb04fd40027e7a6b16aa49c77e0d94caca65a55f"

    # Update `Cargo.lock` file
    patch do
      url "https://github.com/harehare/mq/commit/0d7114b051c33e6126a685a188f465c3fb9d21c2.patch?full_index=1"
      sha256 "70a51126b53378896716041f09c866204e2bd9dbdbd3e1070e5340a17cf4b866"
      type :backport
      resolves "https://github.com/harehare/mq/pull/3282"
    end
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-10"
    sha256 cellar: :any_skip_relocation, sequoia: "c946fc87ebfb17e1b7feaca1d34473212990f76fdca9491bc15a00c76332df97"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/mq-run")
    system "cargo", "install", *std_cargo_args(path: "crates/mq-lsp")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mq --version")

    (testpath/"test.md").write("# Hello World\n\nThis is a test.")
    output = shell_output("#{bin}/mq '.h' #{testpath}/test.md")
    assert_equal "# Hello World\n", output
  end
end
