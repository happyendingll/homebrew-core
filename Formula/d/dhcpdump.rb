class Dhcpdump < Formula
  desc "Monitor DHCP traffic for debugging purposes"
  homepage "https://github.com/dhcpdump-org/dhcpdump"
  url "https://github.com/dhcpdump-org/dhcpdump/releases/download/v2.01/dhcpdump-2.01.tar.xz"
  sha256 "57db400d0d691e24b880692570e908dee0deb60a10f7559b5c41088380c51f1e"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "b944db2182ac940c4215be09f532bed3badfe3bb394e2f65c945f91d2c9cfe46"
  end

  uses_from_macos "libpcap"

  deny_network_access!

  def install
    # the interactive TUI (-t) needs yascreen, which isn't packaged
    system "make", "NO_TUI=1"
    bin.install "dhcpdump"
    man8.install "dhcpdump.8"
  end

  test do
    # live capture needs root; this capture holds no DHCP traffic, so nothing is printed
    assert_empty shell_output("#{bin}/dhcpdump -r #{test_fixtures("test.pcap")} 2>&1")
  end
end
