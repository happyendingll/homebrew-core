class Libdnet < Formula
  desc "Portable low-level networking library"
  homepage "https://github.com/ofalk/libdnet"
  url "https://github.com/ofalk/libdnet/archive/refs/tags/libdnet-1.18.3.tar.gz"
  sha256 "b5c730b607ffd304e14bf73b5472e7bc317d55d7c2a5c89e704ee141b4b645c6"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/^libdnet[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any, sequoia: "b29c5969956e6bc705a050493239a965eb31f6c60f7e1ea83004b93b4c6a2ecc"
  end

  depends_on "pkgconf" => :build

  deny_network_access!

  def install
    system "./configure", "--disable-check", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"dnet-config", "--version"
  end
end
