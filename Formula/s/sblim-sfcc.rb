class SblimSfcc < Formula
  desc "Project to enhance the manageability of GNU/Linux system"
  homepage "https://sourceforge.net/projects/sblim/"
  url "https://downloads.sourceforge.net/project/sblim/sblim-sfcc/sblim-sfcc-2.2.8.tar.bz2"
  sha256 "1b8f187583bc6c6b0a63aae0165ca37892a2a3bd4bb0682cd76b56268b42c3d6"
  license "EPL-1.0"
  revision 1

  livecheck do
    url :stable
    regex(%r{url=.*?/sblim-sfcc[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any, sequoia: "85cfbeda5c31ec018e3f5539aba0915bdd422ab7b5f00d08814abc5e35697d1f"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  uses_from_macos "curl"

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-pre-0.4.2.418-big_sur.diff"
    type :unofficial
  end

  deny_network_access!

  def install
    if DevelopmentTools.clang_build_version >= 1500
      # Work around "backend/cimxml/grammar.c:305:9: error: call to undeclared function 'guessType'"
      # Ref: https://sourceforge.net/p/sblim/bugs/2767/
      ENV.append_to_cflags "-Wno-implicit-function-declaration"

      # Work around "ld: unknown file type in '.../cimc/libcimcclient.Versions'"
      # due to ELF symbol version files. Upstream is no longer actively maintained
      inreplace "Makefile.in", /\\\n\s*@HOST_LDFLAGS@,\$\(srcdir\)\S+\.Versions\n/, "\n"
    end

    args = []
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <cimc/cimc.h>
      int main()
      {
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-L#{lib}", "-lcimcclient", "-o", "test"
    system "./test"
  end
end
