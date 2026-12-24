class Udp2rawMultiplatform < Formula
  desc "Multi-platform(cross-platform) version of udp2raw-tunnel client"
  homepage "https://github.com/wangyu-/udp2raw-multiplatform"
  url "https://github.com/wangyu-/udp2raw/archive/refs/tags/20261129.0.tar.gz"
  sha256 "fc36e331a859e6b7d033d7f568d63eae8b59104723ccc8abd81ff45b20ebce71"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "12cce63dba484267387f837469256fa38d65bd35011fb64a74706bcc236b6fda"
  end

  uses_from_macos "libpcap"

  allow_network_access! :test

  def install
    os = OS.linux? ? "linux" : "mac"
    system "make", os

    bin.install "udp2raw_#{os}" => "udp2raw_mp"
    etc.install "example.conf" => "udp2raw_client.conf"
  end

  service do
    run [opt_bin/"udp2raw_mp", "--conf-file", etc/"udp2raw_client.conf"]
    keep_alive true
    require_root true
    log_path var/"log/udp2raw.log"
    error_log_path var/"log/udp2raw.log"
  end

  test do
    assert_match("pcap_activate failed",
      shell_output(
        "#{bin}/udp2raw_mp -c -r 127.0.0.1:#{free_port} -l 127.0.0.1:#{free_port} --log-level 1 --disable-color", 255
      ))
  end
end
