class Nanoarrow < Formula
  desc "Helpers for Arrow C Data & Arrow C Stream interfaces"
  homepage "https://arrow.apache.org/nanoarrow"
  url "https://github.com/apache/arrow-nanoarrow/releases/download/apache-arrow-nanoarrow-0.10.0/apache-arrow-nanoarrow-0.10.0.tar.gz"
  sha256 "3320e2d5f03408d84626e386fd3265a6f318e897c25a2ebae2c7aebf2f80a2c8"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "30ae64f1084fafb1b2fa4e4971d10ee95aae3a05382ca76e9963cbe851e55b7e"
  end

  depends_on "cmake" => :build
  depends_on "flatcc"

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DNANOARROW_FLATCC_ROOT_DIR=#{formula_opt_prefix("flatcc")}
      -DNANOARROW_IPC=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <nanoarrow/nanoarrow.h>

      int main() {
        ArrowBufferAllocatorDefault();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lnanoarrow_shared", "-o", "test"
    system "./test"

    # Test IPC functionality
    (testpath/"test_ipc.c").write <<~C
      #include <nanoarrow/nanoarrow.h>
      #include <nanoarrow/nanoarrow_ipc.h>

      int main() {
        struct ArrowIpcInputStream input;
        input.release = NULL;
        return 0;
      }
    C
    system ENV.cc, "test_ipc.c", "-L#{lib}", "-lnanoarrow_shared", "-lnanoarrow_ipc_shared", "-o", "test_ipc"
    system "./test_ipc"
  end
end
