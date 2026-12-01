class Opensaml < Formula
  desc "Library for Security Assertion Markup Language"
  homepage "https://wiki.shibboleth.net/confluence/display/OpenSAML/Home"
  url "https://shibboleth.net/downloads/c++-opensaml/3.3.2/opensaml-3.3.2.tar.bz2"
  sha256 "632a9cc9dea72479a3d8be539875457d12fb5ea2b63a3204272da3380eca5d1f"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url "https://shibboleth.net/downloads/c++-opensaml/latest/"
    regex(/href=.*?opensaml[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 cellar: :any, sequoia: "2b4d73905dd856c67de59583ee9e582eac2dd9a248cb43e71acea25507de7926"
  end

  depends_on "pkgconf" => :build
  depends_on "log4shib"
  depends_on "xerces-c"
  depends_on "xml-security-c"
  depends_on "xml-tooling-c"

  deny_network_access!

  def install
    ENV.cxx11

    system "./configure", *std_configure_args
    system "make", "install"

    inreplace lib/"pkgconfig/opensaml.pc", prefix, opt_prefix
  end

  test do
    assert_match "see documentation for usage", shell_output("#{bin}/samlsign 2>&1", 255)
  end
end
