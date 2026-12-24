class Codec2 < Formula
  desc "Open source speech codec"
  homepage "https://github.com/drowe67/codec2"
  # Linked from https://freedv.org/
  url "https://github.com/drowe67/codec2/archive/refs/tags/1.3.0.tar.gz"
  sha256 "dce41072b0ae047c2037bdbeb5237e9ca7a7ac2738723a20f8f872f052123ff5"
  license "LGPL-2.1-only"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :git do |tags, regex|
      malformed_tags = ["v1.03"].freeze
      tags.map do |tag|
        next if malformed_tags.include?(tag)

        tag[regex, 1]
      end
    end
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "4e94d548840cb59b2215d5c200e825b4000936c1206052554f79969e821cd68a"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args,
                    "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-rpath,#{rpath}"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    bin.install "build/demo/c2demo"
    bin.install Dir["build/src/c2*"]
  end

  test do
    # 8 bytes of raw audio data (silence).
    (testpath/"test.raw").write([0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00].pack("C*"))
    system bin/"c2enc", "2400", "test.raw", "test.c2"

    (testpath/"test.c").write <<~C
      #include <codec2.h>
      int main(void) {
        struct CODEC2 *c2 = codec2_create(CODEC2_MODE_3200);
        if (!c2) return 1;
        codec2_destroy(c2);
        return 0;
      }
    C
    flags = shell_output("pkgconf --cflags --libs codec2").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
