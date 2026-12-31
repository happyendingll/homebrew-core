class Darkice < Formula
  desc "Live audio streamer"
  homepage "http://www.darkice.org/"
  url "https://github.com/rafael2k/darkice/releases/download/v1.8/darkice-1.8.tar.gz"
  sha256 "386ff6acceadfb338716a3239fbd6bcad510cd5db44dc730db2b012f0e6233d1"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "bcdd9aee2d8878805fb3cae5636af2cccb1ccc94de9f82753b8037758d0d24a2"
  end

  depends_on "pkgconf" => :build

  depends_on "faac"
  depends_on "jack"
  depends_on "lame"
  depends_on "libogg"
  depends_on "libsamplerate"
  depends_on "libvorbis"
  depends_on "openssl@4"
  depends_on "two-lame"

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def install
    system "./configure", "--sysconfdir=#{etc}",
                          "--with-lame-prefix=#{formula_opt_prefix("lame")}",
                          "--with-faac-prefix=#{formula_opt_prefix("faac")}",
                          "--without-fdkaac",
                          "--with-twolame",
                          "--with-jack",
                          "--with-vorbis",
                          "--with-samplerate",
                          "--without-opus",
                          *std_configure_args
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darkice -h", 1)
  end
end
