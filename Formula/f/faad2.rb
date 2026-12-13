class Faad2 < Formula
  desc "ISO AAC audio decoder compatibility shim"
  homepage "https://freewareadvancedaudio.github.io"
  url "https://github.com/FreewareAdvancedAudio/faad2/archive/refs/tags/2.12.0.tar.gz"
  sha256 "69e4f048c6aec5a099b2b8ca318dcb1c224d1056be0b320e8f7d11706016b1ec"
  license "GPL-2.0-or-later"
  compatibility_version 2

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "54b6d0ec46bde2b69a14bc70c96ab28f496aee696946ea273ee486fdcc422a23"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "faac"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DFAAC_USE_BUNDLED_SOURCE=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_path_exists lib/shared_library("libfaad_drm", 2)

    (testpath/"test.c").write <<~C
      #include <neaacdec.h>

      int main(void)
      {
        NeAACDecHandle h = NeAACDecOpen();
        if (!h) return 1;
        NeAACDecClose(h);
        return 0;
      }
    C
    ENV.prepend_path "PKG_CONFIG_PATH", lib/"pkgconfig"
    flags = shell_output("pkgconf --cflags --libs faad2").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags, "-Wl,-rpath,#{lib}"
    system "./test"
  end
end
