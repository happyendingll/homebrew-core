class Martin < Formula
  desc "Blazing fast tile server, tile generation, and mbtiles tooling"
  homepage "https://martin.maplibre.org"
  url "https://github.com/maplibre/martin/archive/refs/tags/martin-v2.0.0.tar.gz"
  sha256 "f1db204f2428bf035368ae5f48635b482b3c809e6c6b522e19e0fa8d9d620845"
  license any_of: ["Apache-2.0", "MIT"]

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    regex(/^martin[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "906f34bf9bbcd4bb7e2305dfcddfdb559d6152854ab2b984b336118fdca3fd47"
  end

  depends_on "node" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite" => :test

  deny_network_access! :build

  def fetch
    cd "crates/martin-ui" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Embed the web UI instead of the placeholder page
    cd "crates/martin-ui" do
      system "npm", "run", "build"
    end

    system "cargo", "install", *std_cargo_args(path: "crates/martin")
    system "cargo", "install", *std_cargo_args(path: "crates/mbtiles")
    pkgshare.install "tests/fixtures/mbtiles"
  end

  test do
    sqlfile = pkgshare/"mbtiles/world_cities.sql"
    mbtiles = testpath/"world_cities.mbtiles"
    system "sqlite3 #{mbtiles} < #{sqlfile}"

    port = free_port
    with_test_process(bin/"martin", mbtiles, "-l", "127.0.0.1:#{port}") do
      sleep 3
      assert_match "Martin Tileserver Dashboard", shell_output("curl -s 127.0.0.1:#{port}")
      assert_match "world_cities", shell_output("curl -s 127.0.0.1:#{port}/catalog")
    end

    system bin/"mbtiles", "summary", mbtiles
  end
end
