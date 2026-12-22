class Lakekeeper < Formula
  desc "Apache Iceberg REST Catalog"
  homepage "https://docs.lakekeeper.io"
  url "https://github.com/lakekeeper/lakekeeper/archive/refs/tags/v0.15.3.tar.gz"
  sha256 "57c97268ee65e7ff88ac0f98ddd536c10c221e67f89d880c3d12b6bb1939c455"
  license "Apache-2.0"
  head "https://github.com/lakekeeper/lakekeeper.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any, sequoia: "68ca8686b41a7cc5be5e2eab61bf4915154f4fbed241d7cb153a1f16a45f74d5"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build
  depends_on "postgresql@19" => :test
  depends_on "openssl@4"

  uses_from_macos "llvm" => :build # for libclang

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args(path: "crates/lakekeeper-bin")
  end

  test do
    ENV["LC_ALL"] = "C"
    ENV["PGDATA"] = testpath/"test"

    postgresql = dep("postgresql").name
    pg_ctl = formula_opt_bin(postgresql)/"pg_ctl"
    port = free_port

    system pg_ctl, "initdb", "--options=-E UTF-8 -U postgres -c port=#{port}"
    system pg_ctl, "start", "--log=#{testpath}/log"

    with_env(LAKEKEEPER__PG_DATABASE_URL_WRITE: "postgres://postgres@localhost:#{port}/postgres") do
      assert_match "Database migration complete", shell_output("#{bin}/lakekeeper migrate")
    ensure
      system pg_ctl, "stop"
    end
  end
end
