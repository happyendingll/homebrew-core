class GnustepMake < Formula
  desc "Basic GNUstep Makefiles"
  homepage "https://www.gnustep.org/"
  url "https://github.com/gnustep/tools-make/releases/download/make-2_9_4/gnustep-make-2.9.4.tar.gz"
  sha256 "b956b89d1c1f7aac57da8a20058058b112ed8cf929807ea9f71a47163010e5dd"
  license "GPL-3.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^make[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :github_latest do |json, regex|
      json["tag_name"]&.scan(regex)&.map { |match| match[0].tr("_", ".") }
    end
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "3935c1f518ef5c830e202097e8836779615e8bdf476cdbd439b3507e28b96058"
  end

  deny_network_access!

  def install
    system "./configure", *std_configure_args,
                          "--with-config-file=#{prefix}/etc/GNUstep.conf",
                          "--enable-native-objc-exceptions"
    system "make", "install", "tooldir=#{libexec}"
  end

  test do
    require "shellwords"

    cc = File.basename(Shellwords.split(shell_output("#{libexec}/gnustep-config --variable=CC")).first)
    assert_match(/\A#{Regexp.escape(cc)}(?:-\d+(?:\.\d+)*)?\z/, File.basename(ENV.cc))
  end
end
