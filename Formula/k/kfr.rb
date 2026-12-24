class Kfr < Formula
  desc "Fast, modern C++ DSP framework"
  homepage "https://www.kfrlib.com/"
  url "https://github.com/kfrlib/kfr/archive/refs/tags/7.3.0.tar.gz"
  sha256 "4341bb0876816869a4d590ddcc9a21f5100510760f27c969a27fdf20a4afbd1f"
  license "GPL-2.0-or-later"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "a2a6b8e5e6bc617d06d71d2f44a780eae7693783e60ab48683b950a21a5507ee"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build

  on_arm do
    # FIXME: `uses_from_macos` is not allowed in `on_arm` block
    on_linux do
      depends_on "llvm"
    end

    fails_with :gcc do
      cause "ARM builds require Clang compiler"
    end
  end

  deny_network_access!

  def install
    args = ["-DKFR_USE_BOOST=ON"]
    # C API requires some clang extensions.
    if ENV.compiler == :clang
      args += ["-DKFR_ENABLE_CAPI_BUILD=ON", "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <kfr/io.hpp>

      using namespace kfr;

      int main() {
        println("Hello KFR!");
        return 0;
      }
    CPP

    ENV.clang if OS.linux? && Hardware::CPU.arm?
    system ENV.cxx, "test.cpp", "-std=c++20", "-I#{include}", "-L#{lib}", "-lkfr_io",
                    "-o", "test"
    assert_equal "Hello KFR!", shell_output("./test").chomp
  end
end
