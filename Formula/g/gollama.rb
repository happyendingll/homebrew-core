class Gollama < Formula
  desc "Go manage your Ollama models"
  homepage "https://smcleod.net"
  url "https://github.com/sammcj/gollama/archive/refs/tags/v2.0.8.tar.gz"
  sha256 "6230b029e60960c66463b2c8afdfaf4a8ec06d94d71cfb782f9230d2dff27d1f"
  license "MIT"
  head "https://github.com/sammcj/gollama.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "f1b528525591b03ffa7af0c0a7f02f1c41ea5a690ce3322aaa4ea4c9f09c031a"
  end

  deprecate! date: "2026-12-14", because: :repo_archived
  disable! date: "2027-12-14", because: :repo_archived

  depends_on "go" => :build
  depends_on "ollama" => :test

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gollama -v")

    port = free_port
    ENV["OLLAMA_HOST"] = "localhost:#{port}"

    with_test_process(formula_opt_bin("ollama")/"ollama", "serve") do
      sleep 3
      output = shell_output("#{bin}/gollama -h http://localhost:#{port} -s chatgpt")
      assert_match "No matching models found.", output
    end
  end
end
