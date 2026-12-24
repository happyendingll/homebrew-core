class VultrCli < Formula
  desc "Command-line tool for Vultr services"
  homepage "https://github.com/vultr/vultr-cli"
  url "https://github.com/vultr/vultr-cli/archive/refs/tags/v3.12.0.tar.gz"
  sha256 "de56ebe5d5b33a43e3199449e48d2f86910d183e1c61fb77bb924280552fb9a1"
  license "Apache-2.0"
  head "https://github.com/vultr/vultr-cli.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "900616535939c0decb2437efdfdfadedd817a7f2e668a1c5ff2f553b6bd93546"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"vultr-cli", shell_parameter_format: :cobra)

    # TODO: consider deprecating old name and then remove after a couple releases
    bin.install_symlink "vultr-cli" => "vultr"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vultr-cli version")
    assert_match "Custom", shell_output("#{bin}/vultr-cli os list")
    assert_match "-F __start_vultr-cli",
                 shell_output("bash -c \"source #{bash_completion}/vultr-cli && complete -p vultr-cli\"")
  end
end
