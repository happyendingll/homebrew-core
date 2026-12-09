class DuoUnix < Formula
  desc "Two-factor authentication for SSH"
  homepage "https://www.duosecurity.com/docs/duounix"
  url "https://github.com/duosecurity/duo_unix/archive/refs/tags/duo_unix-2.5.0.tar.gz"
  sha256 "0200538aa115bae172d7b045601d301d60bf01852de5229b8ec52f35028be066"
  license "GPL-2.0-or-later"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "e7eb8208851c0a42c3e59dbde1be7a5b4db2155eceaf538d0efb91af256e7354"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "linux-pam"
  end

  deny_network_access!

  def install
    # Darwin declares `strftime_l` in <xlocale.h> rather than <time.h>
    ENV.append_to_cflags "-include xlocale.h" if OS.mac?
    # OpenSSL 4 removed `ASN1_STRING_data`; https://github.com/duosecurity/duo_unix/pull/410 no longer applies
    ENV.append_to_cflags "-DASN1_STRING_data=ASN1_STRING_get0_data"

    File.write("build-date", time.to_i)
    system "./bootstrap"
    openssl_prefix = dep("openssl").opt_prefix
    system "./configure", "--disable-silent-rules",
                          "--sysconfdir=#{etc}",
                          "--includedir=#{include}/duo",
                          "--with-openssl=#{openssl_prefix}",
                          "--with-pam=#{lib}/pam/",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system sbin/"login_duo", "-d", "-c", "#{etc}/login_duo.conf",
                             "-f", "foobar", "echo", "SUCCESS"
  end
end
