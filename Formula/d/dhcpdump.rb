class Dhcpdump < Formula
  desc "Monitor DHCP traffic for debugging purposes"
  homepage "https://github.com/dhcpdump-org/dhcpdump"
  url "https://github.com/dhcpdump-org/dhcpdump/releases/download/v2.02/dhcpdump-2.02.tar.xz"
  sha256 "1ebf9e83258a3d4b2d32f6a58957efd2c1044a8bde90baed88eb7d65975aa6d7"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 cellar: :any_skip_relocation, sequoia: "9304d8d352bfa51f4b9cc884b9370d09b4a152da6d5de2b7dc5e12a53d5eb273"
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
