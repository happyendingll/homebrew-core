class Eprover < Formula
  desc "Theorem prover for full first-order logic with equality"
  homepage "https://eprover.org/"
  url "https://wwwlehre.dhbw-stuttgart.de/~sschulz/WORK/E_DOWNLOAD/V_3.5/E.tgz"
  version "3.5.16"
  sha256 "d0d0e36716745236ebb0d5f604e18e26b6400b97046ff10c9270299811fd7515"
  license any_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]

  # The tarball in each `V_*` minor version directory is replaced by every patch release
  livecheck do
    url "https://wwwlehre.dhbw-stuttgart.de/~sschulz/E/Download.html"
    regex(/\(E v?(\d+(?:\.\d+)+)\) is the latest release/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "12d202e27ea44d3467dd2d495454ab1383652cf79790d99e02ec8d2069fcc1da"
  end

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}",
                          "--man-prefix=#{man1}"
    system "make"
    system "make", "install"
  end

  test do
    system bin/"eprover", "--help"
  end
end
