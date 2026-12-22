class Rustqc < Formula
  desc "Fast genomics quality control tools for sequencing data"
  homepage "https://seqeralabs.github.io/RustQC/"
  url "https://github.com/seqeralabs/rustqc/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "2a7000e419093a74293eeb85ee3c22d59a3c10099a1bc744c77f40fc761c460b"
  license "GPL-3.0-or-later"
  head "https://github.com/seqeralabs/rustqc.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "27a221b2220a9d9e5fbc2a75d63f7aa1e53c36bf15a1c4e359cd88536433d971"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "xz" => :build
  uses_from_macos "bzip2"
  uses_from_macos "curl"

  on_linux do
    depends_on "fontconfig" # `dlopen`ed by `plotters` to render QC plots
    depends_on "freetype"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"reads.sam").write <<~SAM
      @HD\tVN:1.6\tSO:coordinate
      @SQ\tSN:chr1\tLN:2000
      r1\t0\tchr1\t100\t60\t50M\t*\t0\t0\t#{"ACGT" * 12}AC\t#{"I" * 50}
      r2\t0\tchr1\t120\t60\t50M\t*\t0\t0\t#{"ACGT" * 12}AC\t#{"I" * 50}
      r3\t1024\tchr1\t120\t60\t50M\t*\t0\t0\t#{"ACGT" * 12}AC\t#{"I" * 50}
    SAM
    (testpath/"genes.gtf").write <<~GTF
      chr1\ttest\texon\t50\t500\t.\t+\t.\tgene_id "g1"; transcript_id "t1";
    GTF

    system bin/"rustqc", "rna", "--gtf", "genes.gtf", "reads.sam", "-o", "qc"

    # All three reads overlap the single annotated gene.
    counts = (testpath/"qc/featurecounts/reads.featureCounts.tsv").read
    assert_match(/^g1\tchr1\t50\t500\t\+\t451\t3$/, counts)

    assert_match "3 + 0 in total", (testpath/"qc/samtools/reads.flagstat").read
  end
end
