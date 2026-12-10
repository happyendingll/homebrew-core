class Ghostunnel < Formula
  desc "Simple SSL/TLS proxy with mutual authentication"
  homepage "https://ghostunnel.dev/"
  url "https://github.com/ghostunnel/ghostunnel/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "10689c101dcbfc2acafac87754aa3fabfdc10ae68db97689826690ce4396b391"
  license "Apache-2.0"
  head "https://github.com/ghostunnel/ghostunnel.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "49da36bf874df844f59a9f468fafebd08cf34d8ae643bcef896298d3aeb50f03"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"ghostunnel", shell_parameter_format: "--completion-script-",
                                                           shells:                 [:bash, :zsh])
  end

  test do
    port = free_port
    args = %W[
      --listen=localhost:#{port}
      --target=localhost:4
      --disable-authentication
      --shutdown-timeout=1s
      --connect-timeout=1s
    ]
    with_test_process(bin/"ghostunnel", "client", *args) do
      sleep 1
      shell_output("curl -o /dev/null http://localhost:#{port}/", 56)
    end
  end
end
