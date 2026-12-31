class Sngrep < Formula
  desc "Command-line tool for displaying SIP calls message flows"
  homepage "https://github.com/irontec/sngrep"
  url "https://github.com/irontec/sngrep/releases/download/v1.10.1/sngrep-1.10.1.tar.gz"
  sha256 "ea7c0d19a9a9bc43f475483680142cd63696cc387130a3edbe47e725c112487f"
  license "GPL-3.0-or-later" => { with: "cryptsetup-OpenSSL-exception" }
  revision 1

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 sequoia: "baf47c5395557547b7cdeddb82304bca1614100cde9c2d2ca65a4464043a99ca"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build

  depends_on "ncurses"
  depends_on "openssl@4"

  uses_from_macos "libpcap"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV.append_to_cflags "-I#{formula_opt_include("ncurses")}/ncursesw" if OS.linux?

    system "./bootstrap.sh"
    system "./configure", "--disable-silent-rules",
                          "--with-openssl",
                          "--with-zlib",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"sngrep", "-NI", test_fixtures("test.pcap")

    cp test_fixtures("test.pcap"), testpath
    system "gzip", "test.pcap"
    system bin/"sngrep", "-NI", "test.pcap.gz"
  end
end
