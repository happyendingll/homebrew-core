class OsvScanner < Formula
  desc "Vulnerability scanner which uses the OSV database"
  homepage "https://google.github.io/osv-scanner/"
  url "https://github.com/google/osv-scanner/archive/refs/tags/v2.8.1.tar.gz"
  sha256 "eba6c3a264d1ef8e663cce858ce38374738f25b96251a0bcf93b1bfafc0c389d"
  license "Apache-2.0"
  head "https://github.com/google/osv-scanner.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "ca02de998aebe8fe9fddc344dee32dde5ba83e07f0f3d2362716966a41455b5d"
  end

  depends_on "go" => :build

  # `test do` block queries api.osv.dev
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args, "./cmd/osv-scanner"
  end

  test do
    (testpath/"go.mod").write <<~GOMOD
      module my-library

      require (
        github.com/BurntSushi/toml v1.0.0
      )
    GOMOD

    output = shell_output("#{bin}/osv-scanner scan source --no-call-analysis=go --format=json " \
                          "--all-packages --lockfile=#{testpath}/go.mod")
    packages = JSON.parse(output).fetch("results").flat_map { |result| result.fetch("packages") }
    assert_equal [{ "name" => "github.com/BurntSushi/toml", "version" => "1.0.0", "ecosystem" => "Go" }],
                 packages.map { |package| package.fetch("package").slice("name", "version", "ecosystem") }
  end
end
