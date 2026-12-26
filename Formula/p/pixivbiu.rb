class Pixivbiu < Formula
  desc "Pixiv client. Easy to search, browse, and download artworks"
  homepage "https://github.com/txperl/PixivBiu"
  url "https://github.com/txperl/PixivBiu/archive/refs/tags/v3.2.3.tar.gz"
  sha256 "ec7613bb6ccff66645947fe42b52fc02d196dfcdfa497a0151980124354ef495"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "ddb7676b194c00543bc49940a8795c8cbde158e4f3e9863935d14976d5226d2d"
  end

  depends_on "bun" => :build
  depends_on "go" => :build

  # `test do` block queries the health API of a local pixivbiu server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    cd "frontend" do
      system "bun", "install", "--frozen-lockfile"
    end
  end

  def install
    system "make", "dist", "VERSION=#{version}"
    bin.install "bin/pixivbiu"
  end

  test do
    port = free_port
    data_dir = testpath/"data"
    data_dir.mkdir
    ENV["PIXIVBIU_DATA_DIR"] = data_dir
    ENV["PIXIVBIU_SERVER_PORT"] = port.to_s

    with_test_process(bin/"pixivbiu", "open=false", signal: "SIGINT") do
      assert_match '"status":"ok"', shell_output("curl -fsS --retry 10 --retry-connrefused --retry-delay 1 'http://127.0.0.1:#{port}/api/v1/health'")
    end
  end
end
