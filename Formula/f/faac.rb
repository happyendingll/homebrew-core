class Faac < Formula
  desc "ISO AAC audio encoder and decoder suite with MP4 muxer and resampler"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faac/archive/refs/tags/faac-3.2.tar.gz"
  sha256 "19688741d3846f87c0e8a2ad6de78536d392db83bfca6f4b6c1bbe01d3655f3c"
  license "LGPL-2.1-or-later"
  compatibility_version 4
  head "https://github.com/FreewareAdvancedAudio/faac.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-10"
    sha256 cellar: :any, sequoia: "02f333c6c20ea3944475be8424471121c0f0e2638ca38a5644a3255018643a00"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build

  link_overwrite "bin/faad", "share/man/man1/faad.1"

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    cp test_fixtures("test.wav"), testpath/"in.wav"
    system bin/"faac", "-b", "32", "in.wav", "-o", "out.m4a"
    assert_path_exists testpath/"out.m4a"

    system bin/"faad", "-o", "back.wav", "out.m4a"
    assert_path_exists testpath/"back.wav"

    system bin/"faam", "info", "out.m4a"

    system bin/"faar", "-r", "48000", "in.wav", "re.wav"
    assert_path_exists testpath/"re.wav"
  end
end
