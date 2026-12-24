class Triangle < Formula
  desc "Convert images to computer generated art using Delaunay triangulation"
  homepage "https://github.com/esimov/triangle"
  url "https://github.com/esimov/triangle/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "b06e908410d6ca05150bf1790ffa636c52549c64f6854f6b4163c16a9c020da9"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "7dbeb27e6c2570dc44e57ce314eeff8ea88b571ba643b7852caadb67672fa6aa"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", "-mod=vendor", *std_go_args, "./cmd/triangle"
  end

  test do
    system bin/"triangle", "-in", test_fixtures("test.png"), "-out", "out.png"
    assert_path_exists testpath/"out.png"
  end
end
