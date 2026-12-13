class Cdrdao < Formula
  desc "Record CDs in Disk-At-Once mode"
  homepage "https://cdrdao.sourceforge.net/"
  url "https://github.com/cdrdao/cdrdao/archive/refs/tags/rel_1_3_0.tar.gz"
  sha256 "dfd0ad53ddc2c16f4e68ac34357ab0205c2f5a121cefac392601700fdc4054c8"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^rel[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 sequoia: "1de024acb678de132ad5d76494162c32761d45ccebc5536d7688ff9f47d72cab"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "lame"
  depends_on "libao"
  depends_on "libvorbis"
  depends_on "mad"

  deny_network_access!

  def install
    # Older Apple Clang rejects narrowing a 1-bit bit-field to `bool` in `dao/cdrdao.cc`
    ENV.append_to_cflags "-Wno-c++11-narrowing" if OS.mac? && DevelopmentTools.clang_build_version < 2100

    system "./autogen.sh"
    system "./configure", "--mandir=#{man}", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "ERROR: No device specified, no default device found.",
     shell_output("#{bin}/cdrdao drive-info 2>&1", 1)
  end
end
