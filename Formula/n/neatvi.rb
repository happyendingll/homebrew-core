class Neatvi < Formula
  desc "Clone of ex/vi for editing bidirectional utf-8 text"
  homepage "https://repo.or.cz/neatvi.git"
  url "https://repo.or.cz/neatvi.git",
      tag:      "21",
      revision: "c45f9d5898fb39cc6d6e7795f90b2e8a4e5840d8"
  license "ISC"
  head "https://repo.or.cz/neatvi.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "1f749c124028b42256800b0d82b2259de3b5e7b20212f6fb997f644c2c98022c"
  end

  deny_network_access!

  def install
    system "make"
    bin.install "vi" => "neatvi"
  end

  test do
    pipe_output(bin/"neatvi", ":q\n")
  end
end
