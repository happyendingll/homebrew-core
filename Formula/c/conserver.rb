class Conserver < Formula
  desc "Allows multiple users to watch a serial console at the same time"
  homepage "https://www.conserver.com/"
  url "https://github.com/bstansell/conserver/releases/download/v8.4.0/conserver-8.4.0.tar.gz"
  sha256 "7ca0ecb8d290ef019495071d4567da7f7a8193e634e9feb1127e6b4afd6da70d"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "64aba7e6f2db9e3d2b9e8f25bbb84d8b3e551a207a1c7bb225425d9c473169c1"
  end

  depends_on "openssl@4"

  uses_from_macos "krb5"
  uses_from_macos "libxcrypt"

  conflicts_with "uffizzi", because: "both install `console` binaries"

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}", "--with-openssl", "--with-ipv6", "--with-gssapi", "--with-striprealm"
    system "make"
    system "make", "install"
  end

  test do
    with_test_process(bin/"console", "-n", "-p", "8000", "test") do
      sleep 1
    end
  end
end
