class Tnef < Formula
  desc "Microsoft MS-TNEF attachment unpacker"
  homepage "https://github.com/verdammelt/tnef"
  url "https://github.com/verdammelt/tnef/archive/refs/tags/1.5.0.tar.gz"
  sha256 "f148885bf3282845fe110575cc8dbb73983ed83c07b40a44bf5a8ac629b14378"
  license "GPL-2.0-or-later"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any, sequoia: "9dbe3b73fb50cc90b04dff347dfb9e942fb46999923a495cf2ff9bfdef4e826a"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"tnef", "--version"
  end
end
