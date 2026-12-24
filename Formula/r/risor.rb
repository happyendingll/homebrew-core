class Risor < Formula
  desc "Fast and flexible scripting for Go developers and DevOps"
  homepage "https://risor.io/"
  url "https://github.com/deepnoodle-ai/risor/archive/refs/tags/go/v3.0.0.tar.gz"
  sha256 "d8fdd899fd176bf9ad95475df547628af62aa34dc59406e74c3550fa2129eec4"
  license "Apache-2.0"
  head "https://github.com/deepnoodle-ai/risor.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "1e45919e1b619305584cb9f6e96a8c62520136ec5155ed984a099de55f554921"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "go/cmd/risor" do
      system "go", "mod", "download"
    end
  end

  def install
    cd "go/cmd/risor" do
      system "go", "build", *std_go_args
      generate_completions_from_executable(bin/"risor", shell_parameter_format: :cobra,
                                                        shells:                 [:bash, :zsh, :fish])
    end
  end

  test do
    output = pipe_output("#{bin}/risor", "len([1, 2, 3])", 0)
    assert_equal "3\n", output

    assert_match "_risor_completion", shell_output("#{bin}/risor completion bash")
    assert_match "unsupported shell: powershell",
                 shell_output("#{bin}/risor completion powershell 2>&1", 1)
  end
end
