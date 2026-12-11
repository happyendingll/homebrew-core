class Meilisearch < Formula
  desc "Ultra relevant, instant and typo-tolerant full-text search API"
  homepage "https://docs.meilisearch.com/"
  url "https://github.com/meilisearch/meilisearch/archive/refs/tags/v1.60.1.tar.gz"
  sha256 "fa241ec8da9530a0e76173ef7b7f69f721d9025d82ee091422f65997a47e25ce"
  license "MIT"
  head "https://github.com/meilisearch/meilisearch.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "2c2584b4760d229cb2b17de77edbdbabf05157ecf4e7d3348baeeac3cc38c435"
  end

  depends_on "rust" => :build

  # `:build` phase needs network access because of `lindera-ko-dic` crate
  deny_network_access! :postinstall

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/meilisearch")
  end

  service do
    run [opt_bin/"meilisearch", "--db-path", "#{var}/meilisearch/data.ms"]
    keep_alive false
    working_dir var
    log_path var/"log/meilisearch.log"
    error_log_path var/"log/meilisearch.log"
  end

  test do
    port = free_port
    with_test_process(bin/"meilisearch", "--http-addr", "127.0.0.1:#{port}") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused 127.0.0.1:#{port}/version")
      assert_match version.to_s, output
    end
  end
end
