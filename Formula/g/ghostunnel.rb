class Ghostunnel < Formula
  desc "Simple SSL/TLS proxy with mutual authentication"
  homepage "https://ghostunnel.dev/"
  url "https://github.com/ghostunnel/ghostunnel/archive/refs/tags/v1.11.5.tar.gz"
  sha256 "4e422caf02e8fc2082f749f56b37dd64133da0e288cebdfdde52be8537ead69a"
  license "Apache-2.0"
  head "https://github.com/ghostunnel/ghostunnel.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-3"
    sha256 cellar: :any_skip_relocation, sequoia: "abaf23391c1f7c8e64b6a06af46f7e54e12020568427343b69451d78c64d37d9"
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
