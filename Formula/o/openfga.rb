class Openfga < Formula
  desc "High performance and flexible authorization/permission engine"
  homepage "https://openfga.dev/"
  url "https://github.com/openfga/openfga/archive/refs/tags/v1.23.1.tar.gz"
  sha256 "269340955d60fc18a8d6f0fb0cc5bc49d0d72b35ee3ea65044dee1301eed3719"
  license "Apache-2.0"
  head "https://github.com/openfga/openfga.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "762b8a6850d9c63ac790c928171426d8c341367dfba228b3ecc4ad30be246c95"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/openfga/openfga/internal/build.Version=#{version}
      -X github.com/openfga/openfga/internal/build.Commit=#{tap.user}
      -X github.com/openfga/openfga/internal/build.Date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/openfga"

    generate_completions_from_executable(bin/"openfga", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openfga version 2>&1")

    port = free_port
    with_test_process(bin/"openfga", "run", "--playground-enabled", "--playground-port", port.to_s) do
      sleep 3
      output = shell_output("curl -s http://localhost:#{port}/playground")
      assert_match "title=\"Embedded Playground\"", output
    end
  end
end
