class Ipapatch < Formula
  desc "CLI tool to patch iOS IPA files and their plugins"
  homepage "https://github.com/asdfzxcvbn/ipapatch"
  url "https://github.com/asdfzxcvbn/ipapatch/archive/refs/tags/v2.1.4.tar.gz"
  sha256 "027ff6ebfdb14db7f7a3dc62eef01b15265ad9655c1f41bd1f9c027a166434b4"
  license "MIT"
  head "https://github.com/asdfzxcvbn/ipapatch.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-warm-3"
    sha256 cellar: :any_skip_relocation, sequoia: "7d6a245b4a4c7316157e197e575703567de1841d8c05a7e4f5ab7b22b3595394"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"fake.ipa").write "not a real ipa"
    output = shell_output("#{bin}/ipapatch --input #{testpath}/fake.ipa --inplace --noconfirm 2>&1", 1)
    assert_match "not a valid zip file", output
  end
end
