class Numpy < Formula
  desc "Package for scientific computing with Python"
  homepage "https://www.numpy.org/"
  url "https://files.pythonhosted.org/packages/fd/66/434d5e79011b6858131da5fe68ec436187e4524c5448d8b070ecfa4b7088/numpy-2.6.0.tar.gz"
  sha256 "6fcc9ec1756182441386a98badcdda90f3f4146b80732bbb8dd0f46e2e5ac42f"
  # TODO: Remove Zlib from license when release includes
  # https://github.com/numpy/numpy/commit/3d065710eee404a34788deb8f05f977a88879b20
  license all_of: ["BSD-3-Clause", "0BSD", "MIT", "Zlib", "CC0-1.0"]
  compatibility_version 1
  head "https://github.com/numpy/numpy.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any, sequoia: "280006176ad6b48da2e9501345eb4a9aea8d79491d750b47e50d66c399e19d39"
  end

  depends_on "gcc" => :build # for gfortran
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "python@3.14" => [:build, :test]
  depends_on "python@3.15" => [:build, :test]
  depends_on "openblas"

  on_linux do
    depends_on "patchelf" => :build
  end

  def pythons
    deps(/\Apython@3\.\d+\z/).map(&:to_formula)
                             .sort_by(&:version) # so scripts like `bin/f2py` use newest python
  end

  allow_network_access! :build

  def install
    pythons.each do |python|
      python3 = python.opt_libexec/"bin/python"
      system python3, "-m", "pip", "install", "-Csetup-args=-Dblas=openblas",
                                              "-Csetup-args=-Dlapack=openblas",
                                              *std_pip_args(build_isolation: true), "."
    end
  end

  def caveats
    <<~EOS
      To run `f2py`, you may need to `brew install #{pythons.last}`
    EOS
  end

  test do
    pythons.each do |python|
      python3 = python.opt_libexec/"bin/python"
      system python3, "-c", <<~PYTHON
        import numpy as np
        t = np.ones((3,3), int)
        assert t.sum() == 9
        assert np.dot(t, t).sum() == 27
      PYTHON
    end
  end
end
