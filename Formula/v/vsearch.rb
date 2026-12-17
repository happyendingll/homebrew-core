class Vsearch < Formula
  desc "Versatile open-source tool for microbiome analysis"
  homepage "https://github.com/torognes/vsearch"
  url "https://github.com/torognes/vsearch/archive/refs/tags/v2.33.0.tar.gz"
  sha256 "1addcc708eb9b2af3f841af20675541bc5ed0f7a3ed3512688bbf8769690a3cf"
  license any_of: ["BSD-2-Clause", "GPL-3.0-or-later"]

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "c44281d419b762035c0f2bb513f16587a881c583ec4b5d60852736f68bc89945"
  end

  uses_from_macos "bzip2"
  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    (testpath/"test.fasta").write <<~FASTA
      >U00096.2:1-70
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC
    FASTA
    system bin/"vsearch", "--rereplicate", "test.fasta", "--output", "output.txt"
    assert_path_exists testpath/"output.txt"

    system "gzip", "-k", "test.fasta"
    system bin/"vsearch", "--fastx_uniques", "test.fasta.gz", "--fastaout", "uniques.fasta"
    assert_match "AGCTTTTCATTCTGACTGCAACGG", (testpath/"uniques.fasta").read

    system "bzip2", "-k", "test.fasta"
    system bin/"vsearch", "--fastx_uniques", "test.fasta.bz2", "--fastaout", "uniques_bz2.fasta"
    assert_match "AGCTTTTCATTCTGACTGCAACGG", (testpath/"uniques_bz2.fasta").read
  end
end
