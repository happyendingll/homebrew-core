class Scnlib < Formula
  desc "Scanf for modern C++"
  homepage "https://www.scnlib.dev/"
  license "Apache-2.0"
  revision 2
  compatibility_version 1
  head "https://github.com/eliaskosunen/scnlib.git", branch: "master"

  stable do
    url "https://github.com/eliaskosunen/scnlib/archive/refs/tags/v4.0.1.tar.gz"
    sha256 "ece17b26840894cc57a7127138fe4540929adcb297524dec02c490c233ff46a7"

    # Backport for newer fast_float
    patch do
      url "https://github.com/eliaskosunen/scnlib/commit/144a590f6c7861101579069e89dfb1db0ddfec25.patch?full_index=1"
      sha256 "338fcb084445bc14de6bd24d4ee6f979be7581af723cd50b3545b5a9b2952be0"
      type :backport
    end
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 cellar: :any, sequoia: "5530d73f4ef05387690c415fc824da405af3fab0735836ea9e71c85e6abddabd"
  end

  depends_on "cmake" => :build
  depends_on "fast_float" => :build

  deny_network_access!

  def install
    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DSCN_TESTS=OFF
      -DSCN_DOCS=OFF
      -DSCN_EXAMPLES=OFF
      -DSCN_BENCHMARKS=OFF
      -DSCN_BENCHMARKS_BUILDTIME=OFF
      -DSCN_BENCHMARKS_BINARYSIZE=OFF
      -DSCN_USE_EXTERNAL_FAST_FLOAT=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <scn/scan.h>
      #include <cstdlib>
      #include <string>

      int main()
      {
        constexpr int expected = 123456;
        auto [result] = scn::scan<int>(std::to_string(expected), "{}")->values();
        return result == expected ? EXIT_SUCCESS : EXIT_FAILURE;
      }
    CPP

    system ENV.cxx, "-std=c++17", "test.cpp", "-o", "test", "-I#{include}", "-L#{lib}", "-lscn"
    system "./test"
  end
end
