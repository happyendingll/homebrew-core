class ShibbolethSp < Formula
  desc "Shibboleth Service Provider agent for Apache"
  homepage "https://wiki.shibboleth.net/confluence/display/SHIB2"
  url "https://shibboleth.net/downloads/service-provider/4.0.0/shibboleth-sp-4.0.0.tar.bz2"
  sha256 "a60746ebacdc3bae963be4a4285e365cd16b53451693e86d670a697c068483ee"
  license "Apache-2.0"

  livecheck do
    url "https://shibboleth.net/downloads/service-provider/latest/"
    regex(/href=.*?shibboleth-sp[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-10"
    sha256 sequoia: "7894a1d528a3f0b85a9d6326d8cb684a2812914447c539de3c884ad8ccffb513"
  end

  depends_on "pkgconf" => :build

  depends_on "apr"
  depends_on "apr-util"
  depends_on "boost"
  depends_on "httpd"

  uses_from_macos "curl"

  deny_network_access!

  def install
    args = %W[
      --disable-silent-rules
      --localstatedir=#{var}
      --sysconfdir=#{etc}
      --enable-apache-24
      --with-apxs24=#{formula_opt_bin("httpd")}/apxs
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"httpd.conf").write <<~EOS
      ErrorLog "#{testpath}/error.log"
      LoadModule mpm_prefork_module #{formula_opt_lib("httpd")}/httpd/modules/mod_mpm_prefork.so
      LoadModule shib_module #{lib}/shibboleth-sp/mod_shib4.so
      ShibCompatValidUser Off
    EOS
    output = shell_output("#{formula_opt_bin("httpd")}/httpd -M -f #{testpath}/httpd.conf 2>&1")
    assert_match "shib_module (shared)", output
  end
end
