class Pkgsite < Formula
  desc "Documentation server for Go packages"
  homepage "https://pkg.go.dev/golang.org/x/pkgsite"
  url "https://github.com/golang/pkgsite/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "8982b7d644e5c78323d5543eaeb8cc6d1bf7057d4822ec9c6bcdfd9881ec8f8e"
  license "BSD-3-Clause"
  head "https://go.googlesource.com/pkgsite.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "7ccfe0aac7f0d26da46fcd2ed015660d0c5ea277190325733507c226e958c2d8"
  end

  depends_on "go" => [:build, :test]

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/pkgsite"
  end

  test do
    require "socket"
    require "timeout"

    port = free_port

    testmod_path = testpath/"testmod"
    testmod_path.mkpath

    (testmod_path/"go.mod").write <<~MOD
      module example.com/testmod

      go 1.26
    MOD

    (testmod_path/"main.go").write <<~GO
      package main

      func Hello() string { return "hi" }
    GO

    with_test_process(bin/"pkgsite", "-http", "127.0.0.1:#{port}", "-cache", testmod_path) do |pid|
      Timeout.timeout(60) do
        loop do
          TCPSocket.new("127.0.0.1", port).close
          break
        rescue Errno::ECONNREFUSED
          sleep 0.2
        end
      end

      raise "pkgsite exited unexpectedly" if Process.waitpid(pid, Process::WNOHANG)

      package_output = shell_output("curl -s http://127.0.0.1:#{port}/v1/package/example.com/testmod")
      assert_match '"modulePath":"example.com/testmod"', package_output

      symbols_output = shell_output("curl -s http://127.0.0.1:#{port}/v1/symbols/example.com/testmod")
      assert_match '"name":"Hello"', symbols_output
      assert_match '"kind":"Function"', symbols_output
      assert_match "func Hello() string", symbols_output
    end
  end
end
