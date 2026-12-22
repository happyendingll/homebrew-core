class Glow < Formula
  desc "Render markdown on the CLI"
  homepage "https://github.com/charmbracelet/glow"
  url "https://github.com/charmbracelet/glow/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "84e681f919fdbc0d004d4b8bf04bf9ea270de849763f324220264f97ce98e4d6"
  license "MIT"
  compatibility_version 1

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "52a761ccb3d9af61e75b30330a0a53220c7cef39f1ef6b1b2412aad4d72b3fcc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"glow", shell_parameter_format: :cobra)
    (man1/"glow.1").write Utils.safe_popen_read(bin/"glow", "man")
  end

  test do
    test_file = testpath/"test.md"
    test_file.write <<~MARKDOWN
      # header

      **bold**

      ```
      code
      ```
    MARKDOWN

    # failed with Linux CI run, but works with local run
    # https://github.com/charmbracelet/glow/issues/454
    if OS.linux?
      system bin/"glow", test_file
    else
      assert_match "# header", shell_output("#{bin}/glow #{test_file}")
    end
  end
end
