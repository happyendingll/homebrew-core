class DirectxHeaders < Formula
  desc "Official DirectX headers available under an open source license"
  homepage "https://devblogs.microsoft.com/directx/"
  url "https://github.com/microsoft/DirectX-Headers/archive/refs/tags/v1.621.0.tar.gz"
  sha256 "fbf062d3ab260a94661bbeb1309701061bb1c0e6017f7708f91a1b9a0812980b"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "50f5147dc970724da4d2434529418154528a31f70cb1df011e70feb9ba21e8f6"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "mingw-w64" => :test

  resource "test.cpp", :test do
    url "https://raw.githubusercontent.com/microsoft/DirectX-Headers/a7d19030b872967c4224607c454273a2e65a5ed4/test/test.cpp"
    sha256 "6ff077a364a5f0f96b675d21aa8f053711fbef75bfdb193b44cc10b8475e2294"
  end

  # Fix MinGW build of `d3dx12.h`
  patch do
    url "https://github.com/microsoft/DirectX-Headers/commit/09e4320d10cc7c14fc3b6034a24b6ab48017315e.patch?full_index=1"
    sha256 "ac6d669e8b0a96a6f3d3477950db15ed2e9ce506bc7f94fbd668b197fb66ed38"
    type :unofficial
    resolves "https://github.com/microsoft/DirectX-Headers/pull/306"
  end

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Dbuild-test=false", *std_meson_args
    system "meson", "compile", "-C", "build"
    system "meson", "install", "-C", "build"
  end

  test do
    resource("test.cpp").stage testpath

    ENV.remove_macosxsdk if OS.mac?

    system formula_opt_bin("mingw-w64")/"x86_64-w64-mingw32-g++", "-I#{include}", "-c", "test.cpp"
  end
end
