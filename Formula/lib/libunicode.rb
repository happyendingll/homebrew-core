class Libunicode < Formula
  desc "Modern C++20 Unicode library"
  homepage "https://github.com/contour-terminal/libunicode"
  url "https://github.com/contour-terminal/libunicode/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "4e464495bd399fda956c5649c92157ef3d4591fbd194b4499a000f1c02386c2f"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-10"
    sha256 cellar: :any, sequoia: "de2015eb0ffd3712afa31ac53af059dfa04853ffd69abaf1578516db0d7656c9"
  end

  depends_on "cmake" => :build

  uses_from_macos "python" => :build

  on_macos do
    depends_on "llvm" if DevelopmentTools.clang_build_version <= 1500
  end

  fails_with :clang do
    build 1500
    cause "Requires C++20"
  end

  fails_with :gcc do
    version "12"
    cause "Requires C++20 std::format, https://gcc.gnu.org/gcc-13/changes.html#libstdcxx"
  end

  resource "ucd" do
    url "https://www.unicode.org/Public/17.0.0/ucd/UCD.zip"
    sha256 "2066d1909b2ea93916ce092da1c0ee4808ea3ef8407c94b4f14f5b7eb263d28e"

    livecheck do
      url "https://raw.githubusercontent.com/contour-terminal/libunicode/refs/tags/v#{LATEST_VERSION}/CMakeLists.txt"
      regex(/LIBUNICODE_UCD_VERSION "v?(\d+(?:\.\d+)+)"/i)
    end
  end

  resource "idna-mapping-table" do
    url "https://www.unicode.org/Public/17.0.0/idna/IdnaMappingTable.txt"
    sha256 "87f05505dc026fdb2bff16132bdc68a8014675836882a9a2b1844540ad3be382"

    livecheck do
      url "https://raw.githubusercontent.com/contour-terminal/libunicode/refs/tags/v#{LATEST_VERSION}/CMakeLists.txt"
      regex(/LIBUNICODE_UCD_VERSION "v?(\d+(?:\.\d+)+)"/i)
    end
  end

  deny_network_access!

  def install
    ucd = resource("ucd")
    ucd.stage("_ucd/ucd-#{ucd.version}")
    resource("idna-mapping-table").stage("_ucd/idna-#{ucd.version}")

    args = %W[
      -DLIBUNICODE_EXAMPLES=OFF
      -DLIBUNICODE_TESTING=OFF
      -DLIBUNICODE_BENCHMARK=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <libunicode/capi.h>

      int main() {
          u32_char_t u32_codepoints[] = { 'h', 'e', 'l', 'l', 'o', ' ', 0x1F30D };
          int gc_count = u32_gc_count(u32_codepoints, 7);
          std::cout << "Grapheme cluster count: " << gc_count << "\\n";

          return 0;
      }
    CPP

    system ENV.cxx, "-std=c++20", "-o", "test", "test.cpp", "-I#{include}", "-L#{lib}", "-lunicode"
    assert_match "Grapheme cluster count: 7", shell_output("./test")

    assert_match "HYPHEN", shell_output("#{bin}/unicode-query U+2D")
  end
end
