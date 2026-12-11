class Fluxcd < Formula
  desc "Open and extensible continuous delivery solution for Kubernetes"
  homepage "https://fluxcd.io"
  url "https://github.com/fluxcd/flux2/archive/refs/tags/v2.10.2.tar.gz"
  sha256 "8c849ca21236e588f848e0b6d57006723f831ce0773fc66246dd9f2694ecc27a"
  license "Apache-2.0"
  head "https://github.com/fluxcd/flux2.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "9a5fe52c3b1e83471fcb463bf1860f6006b18818a8cfab9d5674980dc1d185b5"
  end

  depends_on "go" => :build
  depends_on "kustomize" => :build

  conflicts_with "fantom", because: "both install `flux` binaries"
  conflicts_with "flux", because: "both install `flux` binaries"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    system "make", "cmd/flux/.manifests.done"
  end

  def install
    system "make", "build", "VERSION=#{version}"
    bin.install "bin/flux"
    generate_completions_from_executable(bin/"flux", "completion")
  end

  test do
    assert_match "connection refused",
      shell_output("#{bin}/flux reconcile source git test 2>&1", 1)
  end
end
