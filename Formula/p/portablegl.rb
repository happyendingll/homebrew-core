class Portablegl < Formula
  desc "Implementation of OpenGL 3.x-ish in clean C"
  homepage "https://github.com/rswinkle/PortableGL"
  url "https://github.com/rswinkle/PortableGL.git",
      tag:      "0.101.0",
      revision: "8dd9b247da2c8dae8b31e8a02833f56bb78a84b8"
  license "MIT"
  head "https://github.com/rswinkle/PortableGL.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "0400422723c6835571f49bbb14035b5ac7676f5a22ef3cc6c38fdc53efb4811f"
  end

  depends_on "sdl2-compat" => :test

  deny_network_access!

  def install
    include.install "portablegl.h"
    if Hardware::CPU.arm?
      # Remove incompatible `-m64` flags from Makefiles.
      inreplace (buildpath/"testing").glob("*.make"),
                /(?<!\w)-m64\b/, "", audit_result: false
    end
    (pkgshare/"tests").install %w[glcommon media testing]
  end

  test do
    # Tests require PNG image outputs to be pixel-identical.
    # Such exactness may be broken by -march=native.
    ENV.remove_from_cflags "-march=native"

    cp_r Dir["#{pkgshare}/tests/*"], testpath
    cd "testing" do
      system "make", "run_tests", "config=release"
      assert_match(/All \d+ tests run passed/, shell_output("./run_tests"))
    end
  end
end
