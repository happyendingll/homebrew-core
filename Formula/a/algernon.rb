class Algernon < Formula
  desc "Pure Go web server with Lua, Markdown, HTTP/2 and template support"
  homepage "https://algernon.roboticoverlords.org"
  url "https://github.com/xyproto/algernon/archive/refs/tags/v1.19.2.tar.gz"
  sha256 "484ab91b7fcbff4b6ea24e1e9ce013270937481965f80fc7b5897291b3e9316c"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/xyproto/algernon.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "b7758c4619b6be37fed0718bf92df37ee79ae9a3c8d35c710aff16990a163094"
  end

  depends_on "go" => :build

  # `test do` block runs a local HTTP server
  allow_network_access! :test

  def install
    system "go", "build", *std_go_args, "-mod=vendor"

    bin.install "desktop/mdview"
  end

  test do
    port = free_port
    with_test_process(bin/"algernon", "-s", "-q", "--httponly", "--boltdb", "tmp.db", "--addr", ":#{port}",
                      signal: "HUP") do
      sleep 20
      output = shell_output("curl -sIm3 -o- http://localhost:#{port}")
      assert_match(/200 OK.*Server: Algernon/m, output)
    end
  end
end
