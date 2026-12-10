class Cups < Formula
  desc "Common UNIX Printing System"
  homepage "https://github.com/OpenPrinting/cups"
  # This is the author's fork of CUPS. Debian have switched to this fork:
  # https://lists.debian.org/debian-printing/2020/12/msg00006.html
  url "https://github.com/OpenPrinting/cups/releases/download/v2.4.21/cups-2.4.21-source.tar.gz"
  sha256 "7ec48cf2a818266a31f8c38cb4c986c689f7776605de83b352a55e7281bea70f"
  license "Apache-2.0" => { with: "LLVM-exception" }
  compatibility_version 1
  head "https://github.com/OpenPrinting/cups.git", branch: "master"

  livecheck do
    url :stable
    regex(/^(?:release[._-])?v?(\d+(?:\.\d+)+(?:op\d*)?)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 sequoia: "fb54606ef5905e0170241064929832f8ab8d62f3e6dd1aad6e3eb714612fdbe6"
  end

  keg_only :provided_by_macos

  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "./configure", "--with-components=core",
                          "--with-tls=openssl",
                          *std_configure_args
    system "make", "install"
  end

  test do
    port = free_port.to_s
    with_test_process("#{bin}/ippeveprinter", "-p", port, "Homebrew Test Printer") do
      sleep 2
      assert_match("Homebrew Test Printer", shell_output("curl 127.0.0.1:#{port}"))
    end
  end
end
