class Goshs < Formula
  desc "Simple, yet feature-rich web server written in Go"
  homepage "https://goshs.de"
  url "https://github.com/goshs-labs/goshs/archive/refs/tags/v2.1.9.tar.gz"
  sha256 "081b47c3f5dbe8bc06633e3ad2ea3d9faef7b89cb9abbce0c6cf060b0de58e20"
  license "MIT"
  head "https://github.com/goshs-labs/goshs.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "7a4fc59e12427da3771d14dc8ad0411aa72552f2c9c0506465ed701070868a16"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goshs -v")

    (testpath/"test.txt").write "Hello, Goshs!"

    port = free_port
    with_test_process(bin/"goshs", "-p", port.to_s, "-d", testpath, "-si") do
      output = shell_output("curl --retry 5 --retry-connrefused -s http://localhost:#{port}/test.txt")
      assert_match "Hello, Goshs!", output
    end
  end
end
