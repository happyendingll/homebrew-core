class Libks < Formula
  desc "Foundational support for signalwire C products"
  homepage "https://github.com/signalwire/libks"
  url "https://github.com/signalwire/libks/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "1e40d565e6a240eb3e767a50a759432ae1464ce1caa0116825d5d824e9a840ed"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # src/ks_hash.c
    "HPND",         # src/ks_pool.c
    :public_domain, # src/ks_utf8.c, src/ks_printf.c
  ]
  compatibility_version 1
  head "https://github.com/signalwire/libks.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-4"
    sha256 cellar: :any, sequoia: "9812d6c793325207c677a1b1e5f0340f4c059582e561dffcc09702ac1cbdcc9b"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "util-linux"
  end

  deny_network_access!

  def install
    args = ["-DWITH_PACKAGING=OFF"]
    if OS.mac?
      sdk_path = MacOS.sdk_for_formula(self).path
      args << "-DUUID_ABS_LIB_PATH=#{sdk_path}/usr/lib/libSystem.tbd"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # Part of https://github.com/signalwire/libks/blob/master/tests/testrealloc.c
    (testpath/"test.c").write <<~C
      #include <libks/ks.h>
      #include <assert.h>

      int main(void) {
        ks_pool_t *pool;
        uint32_t *buf = NULL;
        ks_init();
        ks_pool_open(&pool);
        buf = (uint32_t *)ks_pool_alloc(pool, sizeof(uint32_t) * 1);
        assert(buf != NULL);
        ks_pool_free(&buf);
        ks_pool_close(&pool);
        ks_shutdown();
        return 0;
      }
    C

    openssl = dep("openssl")
    system ENV.cc, "test.c", "-o", "test",
           "-I#{include}/libks2", "-I#{openssl.opt_include}",
           "-L#{lib}", "-L#{openssl.opt_lib}", "-lks2"
    system "./test"
  end
end
