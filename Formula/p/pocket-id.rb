class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "6f4e86c9920fa4955217a375a1e0d0f1ecbacca5c14f3a233ae4fa236d2ef9c8"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "1ad9af75d56b1c5ca9c9ec773c86456fe4861f6544b9d2b360aff37e28cc4356"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  allow_network_access! :test

  def fetch
    system "pnpm", "with", "current", "--dir", "frontend", "install", "--frozen-lockfile", "--ignore-scripts"
    system "go", "mod", "download", "-C", "backend/cmd"
  end

  def install
    system "pnpm", "with", "current", "--dir", "frontend", "run", "build"

    ldflags = "-X github.com/pocket-id/pocket-id/backend/internal/version.Current=#{version}"
    system "go", "build", "-C", "backend/cmd", *std_go_args(ldflags:)
  end

  service do
    run [opt_bin/"pocket-id"]
    keep_alive true
    working_dir var/"pocket-id"
    log_path var/"log/pocket-id.log"
    error_log_path var/"log/pocket-id.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pocket-id version")

    port = free_port
    (testpath/"pocket-id.db").write ""
    (testpath/".env").write <<~ENV
      APP_URL=http://localhost:#{port}
      ENCRYPTION_KEY=test-key-for-ci-123456789012345678901234
      DB_CONNECTION_STRING=#{testpath}
      PORT=#{port}
    ENV

    with_test_process(bin/"pocket-id") do
      sleep 5

      system "curl", "-s", "--fail", "http://127.0.0.1:#{port}/health"
    end
  end
end
