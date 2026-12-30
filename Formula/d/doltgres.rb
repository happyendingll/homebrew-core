class Doltgres < Formula
  desc "Dolt for Postgres"
  homepage "https://github.com/dolthub/doltgresql"
  url "https://github.com/dolthub/doltgresql/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "ceb927fdbbe07f5800f4effb87c4c3b8a87da38dcbf2e1b842886233b8ef73c0"
  license "Apache-2.0"
  head "https://github.com/dolthub/doltgresql.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "860a5bbcf645fc02f917b4c0bcefbd86a4d05164d0f203b3d0d53a05e26d1f26"
  end

  depends_on "go" => :build
  depends_on "libpq" => :test
  depends_on "icu4c@79"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "./postgres/parser/build.sh"
    system "go", "build", *std_go_args, "./cmd/doltgres"
  end

  test do
    port = free_port

    (testpath/"config.yaml").write <<~YAML
      log_level: debug

      behavior:
        read_only: false
        disable_client_multi_statements: false
        dolt_transaction_commit: false

      listener:
        host: localhost
        port: #{port}
        read_timeout_millis: 28800000
        write_timeout_millis: 28800000
    YAML

    with_test_process(bin/"doltgres", "--config", testpath/"config.yaml") do
      sleep 5

      psql = formula_opt_bin("libpq")/"psql"
      connection_string = "postgresql://postgres:password@localhost:#{port}"
      output = shell_output("#{psql} #{connection_string} -c 'SELECT DATABASE()' 2>&1")
      assert_match "database \n----------\n postgres\n(1 row)", output
    end
  end
end
