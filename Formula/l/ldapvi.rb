class Ldapvi < Formula
  desc "Update LDAP entries with a text editor"
  homepage "http://www.lichteblau.com/ldapvi/"
  url "https://github.com/ldapvi/ldapvi/releases/download/1.9/ldapvi-1.9.tar.gz"
  mirror "http://www.lichteblau.com/download/ldapvi-1.9.tar.gz"
  sha256 "27d805cfbb69ba24fc1d6e3bb38d66da09580cc9d2185d312b793a83646578d4"
  license "GPL-2.0-or-later"
  head "https://github.com/ldapvi/ldapvi.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?ldapvi[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "71e8910ed5d44eaa06bdac07705b5d2ff0b1070544ebf46fb72b0a0e75d7f063"
  end

  depends_on "pkgconf" => :build

  depends_on "glib"
  depends_on "libxcrypt" # for crypt.h
  depends_on "openssl@4"
  depends_on "popt"
  depends_on "readline"

  uses_from_macos "ncurses"
  uses_from_macos "openldap"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    # `--disable-debug` sets `-std=c89`, which hides `strdup` on glibc and truncates its pointer
    ENV.append "CPPFLAGS", "-D_GNU_SOURCE" if OS.linux?
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"ldapvi", "--version"
  end
end
