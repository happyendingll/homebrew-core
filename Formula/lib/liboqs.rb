class Liboqs < Formula
  desc "Library for quantum-safe cryptography"
  homepage "https://openquantumsafe.org/"
  url "https://github.com/open-quantum-safe/liboqs/archive/refs/tags/0.17.0.tar.gz"
  sha256 "1f80061524a1db057e18197492cb5dc7aeea6210d24050fb314e2c94c22e11e7"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "a1a31f9a70f32a7e15215b4a062bb1d9b75f200092d1ea01933ff29c6a8aa2b2"
  end

  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "ninja" => :build
  depends_on "openssl@4"

  deny_network_access!

  def openssl = dep("openssl")

  def install
    # Preserve per-target `-march` flags for code selected by runtime CPU detection (`OQS_DIST_BUILD`)
    ENV.runtime_cpu_detection

    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DOQS_USE_OPENSSL=ON
      -DOPENSSL_ROOT_DIR=#{openssl.opt_prefix}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "tests"
  end

  test do
    cp pkgshare/"tests/example_kem.c", "test.c"
    system ENV.cc, "test.c",
                  "-I#{openssl.opt_include}", "-I#{include}",
                  "-L#{openssl.opt_lib}", "-L#{lib}",
                  "-loqs", "-lssl", "-lcrypto", "-o", "test"
    assert_match "operations completed", shell_output("./test")
  end
end
