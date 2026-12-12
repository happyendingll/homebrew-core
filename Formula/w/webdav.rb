class Webdav < Formula
  desc "Simple and standalone WebDAV server"
  homepage "https://github.com/hacdias/webdav"
  url "https://github.com/hacdias/webdav/archive/refs/tags/v6.0.0.tar.gz"
  sha256 "7a6024c94ab788af63b690cb896270e4e89dea396e3d771dd25f38b4fde6c7c4"
  license "MIT"
  head "https://github.com/hacdias/webdav.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "8f323764990c643df509ce5ca272816873d1972be89e7dbcf5ab08bdcd704a8f"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/hacdias/webdav/v#{version.major}/cmd.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"webdav", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    (testpath/"config.yaml").write <<~YAML
      address: 127.0.0.1
      port: #{port}
      directory: #{testpath}
    YAML

    (testpath/"hello").write "World!"

    with_test_process(bin/"webdav", "--config", testpath/"config.yaml", signal: "INT") do
      sleep 2

      assert_match "World!", shell_output("curl -s --retry 5 --retry-connrefused http://127.0.0.1:#{port}/hello")
      assert_match version.to_s, shell_output("#{bin}/webdav version")
    end
  end
end
