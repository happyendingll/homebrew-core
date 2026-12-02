class Atf < Formula
  desc "Automated testing framework"
  homepage "https://github.com/freebsd/atf"
  url "https://github.com/freebsd/atf/archive/refs/tags/atf-0.27.0.tar.gz"
  sha256 "0aba628d822f5d87e7cad174a1c7b5cb719eaa65b9b31e6d0ce113028de67908"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/freebsd/atf.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 sequoia: "13de3ad45da18d30e060a3445b3b7d517d0299a3877033639bef839d2a77075c"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  deny_network_access!

  def install
    system "glibtoolize", "--force", "--install"
    system "autoreconf", "--force", "--install", "--verbose"

    system "./configure", "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--sysconfdir=#{etc}"
    system "make"
    ENV.deparallelize
    system "make", "install"
  end

  test do
    (testpath/"test.sh").write <<~SH
      #!/usr/bin/env atf-sh
      echo test
      exit 0
    SH
    system "bash", "test.sh"
  end
end
