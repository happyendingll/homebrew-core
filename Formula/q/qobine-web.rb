class QobineWeb < Formula
  desc "Server and web based player for Qobuz"
  homepage "https://github.com/SofusA/qobine"
  license "GPL-3.0-only"
  head "https://github.com/sofusa/qobine.git", branch: "main"

  stable do
    url "https://github.com/SofusA/qobine/archive/refs/tags/v2026-12-03.tar.gz"
    sha256 "6f74b4731ff3f374c2a0521c31dc835f0beac74f1bd204f402fec5bc298455fb"

    # Fix broken `Cargo.lock`
    patch do
      url "https://github.com/SofusA/qobine/commit/868a0e9bd3955a581bc6704afa685d4faf54aaa8.patch?full_index=1"
      sha256 "f8eecf5383781036d9eee8c7111f09228b3be53bcd020633da09ed9f45d787c3"
      type :backport
    end
  end

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._-]\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "6454dff36d20e058c90cd4f6857cb1fc1bfebece2d066cbd823122435762a7de"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "openssl@4"
    depends_on "pipewire"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "web-module")
  end

  test do
    _, stdout, = Open3.popen2("#{bin}/qobine-web login")
    assert_match "Login to Qobuz in browser...", stdout.gets("Login to Qobuz in browser...")
  end
end
