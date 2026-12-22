class Immudb < Formula
  desc "Lightweight, high-speed immutable database"
  homepage "https://immudb.io/"
  url "https://github.com/codenotary/immudb/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "f7ce7bfa0d941b8d3c98a36a3374af3fef42ed563678b17a94e0c3c6fdc248cf"
  license "Apache-2.0"
  head "https://github.com/codenotary/immudb.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "f61ee089247a83814bed2ac1f15b86b590244d112d0942f8f043ea6d48624e01"
  end

  depends_on "go" => :build

  resource "webconsole" do
    url "https://github.com/codenotary/immudb-webconsole/releases/download/v1.0.18/immudb-webconsole.tar.gz"
    sha256 "a32f6ee96b24d1d6d8b189d513887a2b1632df698c5ba4ae9b0c46b67cc7b6b3"

    livecheck do
      url "https://raw.githubusercontent.com/codenotary/immudb/refs/tags/v#{LATEST_VERSION}/Makefile"
      regex(/^DEFAULT_WEBCONSOLE_VERSION=v?(\d+(?:\.\d+)+)$/i)
    end
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    (buildpath/"webconsole/dist").install resource("webconsole")

    ENV["WEBCONSOLE"] = "default"
    system "make", "all"

    %w[immudb immuclient immuadmin].each do |binary|
      bin.install binary
      generate_completions_from_executable(bin/binary, shell_parameter_format: :cobra)
    end
  end

  service do
    run opt_bin/"immudb"
    keep_alive true
    error_log_path var/"log/immudb.log"
    log_path var/"log/immudb.log"
    working_dir var/"immudb"
  end

  test do
    port = free_port

    with_test_process(bin/"immudb", "--port=#{port}") do
      sleep 3

      assert_match "immuclient", shell_output("#{bin}/immuclient version")
      assert_match "immuadmin", shell_output("#{bin}/immuadmin version")
    end
  end
end
