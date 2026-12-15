class Parca < Formula
  desc "Continuous profiling for analysis of CPU and memory usage"
  homepage "https://www.parca.dev/"
  url "https://github.com/parca-dev/parca/archive/refs/tags/v0.30.1.tar.gz"
  sha256 "08ca4d664f1149a2b8a9695137d3eb69263e991ecf5e54df8a8219924f0d6b39"
  license "Apache-2.0"
  head "https://github.com/parca-dev/parca.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "22910e68772a51b4f6871e926c4ecad4830664c740cc1850114439b79e9d8e9d"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  deny_network_access!

  def fetch
    system "pnpm", "with", "current", "--dir", "ui", "install", "--frozen-lockfile"
    system "go", "mod", "download"
  end

  def install
    system "pnpm", "with", "current", "--dir", "ui", "run", "build"
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/parca"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/parca --version")

    # server config, https://raw.githubusercontent.com/parca-dev/parca/cbfa19e032ee51fccd6ca9a5842129faeb27c106/parca.yaml
    (testpath/"parca.yaml").write <<~YAML
      object_storage:
        bucket:
          type: "FILESYSTEM"
          config:
            directory: "./data"
    YAML

    output_log = testpath/"output.log"
    with_test_process(bin/"parca", "--config-path=parca.yaml", [:out, :err] => output_log.to_s) do
      sleep 1
      assert_match "starting server", output_log.read
    end
  end
end
