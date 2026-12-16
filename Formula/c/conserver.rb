class Conserver < Formula
  desc "Allows multiple users to watch a serial console at the same time"
  homepage "https://www.conserver.com/"
  url "https://github.com/bstansell/conserver/releases/download/v8.4.2/conserver-8.4.2.tar.gz"
  sha256 "5cb66b607e4755c6d4ae59bf87d7ed6b79c08486d031c3d0f46f9460c3b3c23b"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "c6738fa0cef9935bae13a5a0091d670d249a80d4d7419698d99c88e266cb7a6f"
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
