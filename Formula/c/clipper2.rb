class Clipper2 < Formula
  desc "Polygon clipping and offsetting library"
  homepage "https://github.com/PolyClipping/Clipper2"
  url "https://github.com/PolyClipping/Clipper2/archive/refs/tags/Clipper2_3.0.0.tar.gz"
  sha256 "034896ab4df4d89d925ef7c2a0acf17647f31987b7d3924df9d2dfe5f0a834ad"
  license "BSL-1.0"
  compatibility_version 2
  head "https://github.com/PolyClipping/Clipper2.git", branch: "main"

  livecheck do
    url :stable
    regex(/^Clipper2[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "c5045e0131fbdc967807149d2f07ac212d3401f9ccd1085259f2585bd2529008"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DCLIPPER2_EXAMPLES=OFF
      -DCLIPPER2_TESTS=OFF
      -DBUILD_SHARED_LIBS=ON
    ]
    system "cmake", "-S", "CPP", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    inreplace "CPP/Examples/SimpleClipping/SimpleClipping.cpp" do |s|
      s.gsub! "\"../../Utils/clipper.svg.h\"", "\"clipper.svg.h\""
      s.gsub! "\"../../Utils/clipper.svg.utils.h\"", "\"clipper.svg.utils.h\""
    end

    pkgshare.install "CPP/Examples/SimpleClipping/SimpleClipping.cpp",
                     "CPP/Utils/clipper.svg.cpp",
                     "CPP/Utils/clipper.svg.h",
                     "CPP/Utils/clipper.svg.utils.h"
  end

  test do
    system ENV.cxx, pkgshare/"SimpleClipping.cpp", pkgshare/"clipper.svg.cpp",
                    "-std=c++17", "-I#{include}", "-L#{lib}", "-lClipper2",
                    "-o", "test"
    system "./test"
    refute_empty (testpath/"Intersect Paths.SVG").read
  end
end
