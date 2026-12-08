class Tile38 < Formula
  desc "In-memory geolocation data store, spatial index, and realtime geofence"
  homepage "https://tile38.com/"
  url "https://github.com/tidwall/tile38.git",
      tag:      "1.39.0",
      revision: "091dd6b27af600b071538180155ed708619bb4fb"
  license "MIT"
  head "https://github.com/tidwall/tile38.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "32f99f85b45c6f2265e4b26b2cdaae70efd6faf90db668f7d1e8716f437dc5af"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/tidwall/tile38/core.Version=#{version}
      -X github.com/tidwall/tile38/core.GitSHA=#{Utils.git_short_head}
    ]

    system "go", "build", *std_go_args(ldflags:, output: bin/"tile38-server"), "./cmd/tile38-server"
    system "go", "build", *std_go_args(ldflags:, output: bin/"tile38-cli"), "./cmd/tile38-cli"

    # Make sure the data directory exists
    (var/"tile38/data").mkpath
  end

  service do
    run [opt_bin/"tile38-server", "-d", var/"tile38/data"]
    keep_alive true
    working_dir var
    log_path var/"log/tile38.log"
    error_log_path var/"log/tile38.log"
  end

  test do
    port = free_port
    with_test_process(bin/"tile38-server", "-q", "-p", port.to_s, signal: "HUP") do
      sleep 2
      # remove `$408` in the first line output
      json_output = shell_output("#{bin}/tile38-cli -p #{port} server")
      tile38_server = JSON.parse(json_output)

      assert_equal tile38_server["ok"], true
      assert_path_exists testpath/"data"
    end
  end
end
