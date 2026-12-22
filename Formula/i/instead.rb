class Instead < Formula
  desc "Interpreter of simple text adventures"
  homepage "https://instead.hugeping.ru/"
  url "https://github.com/instead-hub/instead/releases/download/3.6.1/instead_3.6.1.tar.gz"
  sha256 "6b3a52d25acf1d912c88d010552bc860bd90f056fed33dc25ed71be4db4e1223"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 sequoia: "bc01bd1bf9ae57a56f14ea3bdbe4f27226a08e6f17cbb55a620c644235b8f523"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "luajit"
  depends_on "sdl3"
  depends_on "sdl3_image"
  depends_on "sdl3_mixer"
  depends_on "sdl3_ttf"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DWITH_LUAJIT=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/instead -h 2>&1")
  end
end
