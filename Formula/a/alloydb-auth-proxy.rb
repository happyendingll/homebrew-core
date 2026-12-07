class AlloydbAuthProxy < Formula
  desc "Utility for connecting securely to your AlloyDB instances"
  homepage "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy"
  url "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "2efd44c227a0a725cc2f38de129c8a82bb4c88d5f61bdc1250650aab56e253ff"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "9f8aee4b60331087229f8f6af732ec84723aaac9198ce5be533bad8f4995314b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"alloydb-auth-proxy", shell_parameter_format: :cobra)
  end

  test do
    health_port = free_port
    instance = "projects/test-project/locations/test-region/clusters/test-cluster/instances/test-instance"
    with_test_process(bin/"alloydb-auth-proxy", "--token", "test-token", "--lazy-refresh",
                      "--port", "0", "--health-check", "--http-port", health_port.to_s, instance) do
      shell_output("curl --fail --retry 5 --retry-connrefused http://localhost:#{health_port}/startup")
    end
  end
end
