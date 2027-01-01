class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "3684980cb491dfc4ac1c958b810842989e222a6769bfbe68f859cec9f853a576"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-10"
    sha256 cellar: :any_skip_relocation, sequoia: "7f10d778bbb2ec0f2ec626d38a54655c90f85d84a34c50cf45b25d20c1ab2cf6"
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
