class Tbox < Formula
  desc "Glib-like multi-platform C library"
  homepage "https://tboox.top"
  url "https://github.com/tboox/tbox/archive/refs/tags/v1.8.3.tar.gz"
  sha256 "5c9789729047e80e90b221f9f511004b8647d993793cfb5943550ecd19a2ff23"
  license "Apache-2.0"
  head "https://github.com/tboox/tbox.git", branch: "dev"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "3da302486816ced80cbe6cc2fb99876b36dbb60b138ecb248693199bbaa0098d"
  end

  depends_on "xmake" => :build

  deny_network_access!

  def install
    system "xmake", "config", "--charset=y", "--demo=n", "--small=y", "--xml=y",
           "--cflags=-Wno-error=misleading-indentation"
    system "xmake"
    system "xmake", "install", "-o", prefix
  end

  test do
    (testpath/"test.c").write <<~C
      #include <tbox/tbox.h>
      int main()
      {
        if (tb_init(tb_null, tb_null))
        {
          tb_trace_i("hello tbox!");
          tb_exit();
        }
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-ltbox", "-lm", "-pthread", "-o", "test"
    assert_equal "hello tbox!\n", shell_output("./test")
  end
end
