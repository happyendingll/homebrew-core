class ShibbolethSp < Formula
  desc "Shibboleth 2 Service Provider daemon"
  homepage "https://wiki.shibboleth.net/confluence/display/SHIB2"
  url "https://shibboleth.net/downloads/service-provider/3.6.1/shibboleth-sp-3.6.1.tar.bz2"
  sha256 "e5d1095194e4059b4a941fb59f78a0f94624c9273639fd6a04854f0381dc2714"
  license "Apache-2.0"

  livecheck do
    url "https://shibboleth.net/downloads/service-provider/latest/"
    regex(/href=.*?shibboleth-sp[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 sequoia: "ddb3c4371fb4fd84445c10caf947e339993a8943600fc92f512d02e1d3a129b6"
  end

  depends_on "pkgconf" => :build

  depends_on "apr"
  depends_on "apr-util"
  depends_on "boost" => :no_linkage
  depends_on "httpd"
  depends_on "log4shib"
  depends_on "opensaml"
  depends_on "unixodbc"
  depends_on "xerces-c"
  depends_on "xml-security-c"
  depends_on "xml-tooling-c"

  uses_from_macos "krb5"

  # Apply FreeBSD patch to fix build with Clang 19
  patch :p0 do
    url "https://raw.githubusercontent.com/freebsd/freebsd-ports/319b9c0cd3556550f107a1b4d8f083b0eba665b9/security/shibboleth-sp/files/patch-shibsp_util_IPRange.cpp"
    sha256 "fb1585b6e2e2ff44bf4460dcf6388d9657804f3938c1ead728864482d7537f06"
    type :unofficial
  end

  deny_network_access!

  def install
    ENV.cxx11

    args = %W[
      --disable-silent-rules
      --localstatedir=#{var}
      --sysconfdir=#{etc}
      --with-xmltooling=#{formula_opt_prefix("xml-tooling-c")}
      --with-saml=#{formula_opt_prefix("opensaml")}
      --enable-apache-24
      --with-apxs24=#{formula_opt_bin("httpd")}/apxs
      DYLD_LIBRARY_PATH=#{lib}
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"

    (var/"run/shibboleth").mkpath
    (var/"cache/shibboleth").mkpath
  end

  service do
    run [opt_sbin/"shibd", "-F", "-f", "-p", var/"run/shibboleth/shibd.pid"]
    keep_alive true
    require_root true
  end

  test do
    system sbin/"shibd", "-t"
  end
end
