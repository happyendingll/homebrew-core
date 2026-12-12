class Mmark < Formula
  desc "Powerful markdown processor in Go geared towards the IETF"
  homepage "https://github.com/mmarkdown/mmark"
  url "https://github.com/mmarkdown/mmark/archive/refs/tags/v2.2.49.tar.gz"
  sha256 "7c1cf2610963589284550ac5f7b9f4be83c2f43a84fee20288e4f1a6e35e193c"
  license "BSD-2-Clause"
  head "https://github.com/mmarkdown/mmark.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "27d3cb549ee4481de1269e7405a0d8a6d9601510b29745d73ec3418cb181ce67"
  end

  depends_on "go" => :build

  resource "homebrew-test", :test do
    url "https://raw.githubusercontent.com/mmarkdown/mmark/v2.2.19/rfc/2100.md"
    sha256 "0e12576b4506addc5aa9589b459bcc02ed92b936ff58f87129385d661b400c41"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    man1.install "mmark.1"
  end

  test do
    resource("homebrew-test").stage do
      assert_match "The Naming of Hosts", shell_output("#{bin}/mmark -ast 2100.md")
    end
  end
end
