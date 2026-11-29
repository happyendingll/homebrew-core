class Loki < Formula
  desc "Horizontally-scalable, highly-available log aggregation system"
  homepage "https://grafana.com/oss/loki"
  url "https://github.com/grafana/loki/archive/refs/tags/v3.7.11.tar.gz"
  sha256 "f4aba5fa2867d60e77f08b0d9e7d65bfae79502bb85c8b56aa22206b2d3cc3d8"
  license "AGPL-3.0-only"
  compatibility_version 1
  head "https://github.com/grafana/loki.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 cellar: :any_skip_relocation, sequoia: "a46a4e3c014110f1d155aaffe4d9c617ca815b1e0dc1494d444d2f07bf0f0e46"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    cd "cmd/loki" do
      system "go", "build", *std_go_args
      inreplace "loki-local-config.yaml", "/tmp", var
      etc.install "loki-local-config.yaml"
    end
  end

  service do
    run [opt_bin/"loki", "-config.file=#{etc}/loki-local-config.yaml"]
    keep_alive true
    working_dir var
    log_path var/"log/loki.log"
    error_log_path var/"log/loki.log"
  end

  test do
    port = free_port

    cp etc/"loki-local-config.yaml", testpath
    inreplace "loki-local-config.yaml" do |s|
      s.gsub! "3100", port.to_s
      s.gsub! var, testpath
    end

    with_test_process(bin/"loki", "-config.file=loki-local-config.yaml") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused localhost:#{port}/metrics")
      assert_match "log_messages_total", output
    end
  end
end
