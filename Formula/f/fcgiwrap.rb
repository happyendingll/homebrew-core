class Fcgiwrap < Formula
  desc "CGI support for Nginx"
  homepage "https://www.nginx.com/resources/wiki/start/topics/examples/fcgiwrap/"
  url "https://github.com/gnosek/fcgiwrap/archive/refs/tags/1.1.1.tar.gz"
  sha256 "b71f0dff6513f60ffaa8dd17f0f4f09beb815861df0a724eb03faf339c6bb387"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any, sequoia: "3b077f7d4b1357dc9ef1b01baa4384b2a602ff7d171e8df9c90eb3aac84fe462"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "fcgi"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--mandir=#{man}", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "Invokes CGI scripts as FCGI.", shell_output("#{sbin}/fcgiwrap -h")
  end
end
