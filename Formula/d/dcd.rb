class Dcd < Formula
  desc "Auto-complete program for the D programming language"
  homepage "https://github.com/dlang-community/DCD"
  url "https://github.com/dlang-community/DCD.git",
      tag:      "v0.19.6",
      revision: "48d671d79b718389373a7d456f66b93a2c129e9b"
  license "GPL-3.0-or-later"
  head "https://github.com/dlang-community/dcd.git", branch: "master"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 sequoia: "c62efb141738b31bb868a163d932be24d8eb366411d1417d6fdda5abe9369ad3"
  end

  depends_on "ldc" => :build

  allow_network_access! :test

  def install
    system "make", "ldc"
    bin.install "bin/dcd-client", "bin/dcd-server"
  end

  test do
    port = free_port

    # spawn a server, using a non-default port to avoid
    # clashes with pre-existing dcd-server instances
    with_test_process(bin/"dcd-server", "-p", port.to_s) do
      # Give it generous time to load
      sleep 0.5
      # query the server from a client
      system bin/"dcd-client", "-q", "-p", port.to_s
    end
  end
end
