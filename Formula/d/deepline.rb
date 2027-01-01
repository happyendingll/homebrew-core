class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.226.tgz"
  sha256 "8713c58132ca8292c3976ae9f67b45121899e64a7750545469489affd5235ab9"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-10"
    sha256 cellar: :any_skip_relocation, sequoia: "39da1072f11a2ed00ae2f3ed6c90a7f616042b5e17ca555510a377bdc2d2b428"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
