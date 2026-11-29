class Plzip < Formula
  desc "Data compressor"
  homepage "https://www.nongnu.org/lzip/plzip.html"
  url "https://download.savannah.gnu.org/releases/lzip/plzip/plzip-1.13.tar.gz"
  mirror "https://download-mirror.savannah.gnu.org/releases/lzip/plzip/plzip-1.13.tar.gz"
  sha256 "64d49dde20daa5fdff2b3ff28e3348082de10dd54eb10df6da7d1bc6c7a6db64"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://download.savannah.gnu.org/releases/lzip/plzip/"
    regex(/href=.*?plzip[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any, sequoia: "ee808181d450c9246350878e1ff314a2f8705ab50dc7b2b55ccc3f677ea20d6e"
  end

  depends_on "lzlib"

  # Apply FreeBSD patch to work around LLVM bug which impacts Apple Clang 1700+
  # Can switch to fails_with DSL once LLVM fixes issue in stable release.
  # Ref: https://github.com/llvm/llvm-project/issues/246281
  # Ref: https://lists.gnu.org/archive/html/lzip-bug/2026-11/msg00011.html
  patch do
    on_sequoia :or_newer do
      url "https://raw.githubusercontent.com/freebsd/freebsd-ports/37f646ddcfe62f48e5641429e8398369a592b211/archivers/plzip/files/patch-dec__stream.cc"
      sha256 "d2738a5a9f221ac35e4eb1ad649b57576711cf1adb4f3c2d8b0d5b9cc054e508"
      type :unofficial
    end
  end

  deny_network_access!

  def install
    # Not an autotools configure script
    system "./configure", "--prefix=#{prefix}"
    system "make"
    system "make", "check"
    ENV.deparallelize
    system "make", "install"
  end

  test do
    text = "Hello Homebrew!"
    compressed = pipe_output("#{bin}/plzip -c", text)
    assert_equal text, pipe_output("#{bin}/plzip -d", compressed)
  end
end
