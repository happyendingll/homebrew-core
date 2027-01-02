class Papilo < Formula
  desc "Parallel Presolve for Integer and Linear Optimization"
  homepage "https://www.scipopt.org", browsed: "2026-09-18"
  url "https://github.com/scipopt/papilo/archive/refs/tags/v3.0.3.tar.gz"
  sha256 "562ef8ad2a5d015f9634a18e441589060e798ecce046401873adedf07c740d13"
  license "Apache-2.0"
  revision 1
  version_scheme 1
  compatibility_version 1

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-10"
    sha256 cellar: :any, sequoia: "b95fbddb55632ad92c435ba2f456d75392930a3eb11abfa49fb5f4cc4dba1d05"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "gcc" # for gfortran
  depends_on "gmp"
  depends_on "openblas"
  depends_on "tbb"

  deny_network_access!

  def install
    args = %w[
      -DBOOST=ON
      -DGMP=ON
      -DLUSOL=ON
      -DQUADMATH=ON
      -DTBB=ON
      -DBLA_VENDOR=OpenBLAS
    ]
    # Reduce overlinking to xz and zstd
    args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-B", "papilo-build", "-S", ".", *args, *std_cmake_args
    system "cmake", "--build", "papilo-build"
    system "cmake", "--install", "papilo-build"

    pkgshare.install "test/instances/test.mps"
  end

  test do
    output = shell_output("#{bin}/papilo presolve -f #{pkgshare}/test.mps")
    assert_match "presolving finished after", output
  end
end
