class Fastp < Formula
  desc "Ultra-fast all-in-one FASTQ preprocessor"
  homepage "https://github.com/OpenGene/fastp"
  url "https://github.com/OpenGene/fastp/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "28c0537e9d1f32f5a5c404562e6a282bf373b034a4c3a3610d9aa31d6429b550"
  license "MIT"
  head "https://github.com/OpenGene/fastp.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-2"
    sha256 cellar: :any, sequoia: "e1abc1e83a33cbe26a7d64dff522527ff8515a46fe0dfdb0af640690a605dd67"
  end

  depends_on "highway"
  depends_on "isa-l"
  depends_on "libdeflate"

  deny_network_access!

  def install
    mkdir prefix/"bin"
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
    pkgshare.install "testdata"
  end

  test do
    system bin/"fastp", "-i", pkgshare/"testdata/R1.fq", "-o", "out.fq"
    assert_path_exists testpath/"out.fq"
  end
end
