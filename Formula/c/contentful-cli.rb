class ContentfulCli < Formula
  desc "Contentful command-line tools"
  homepage "https://github.com/contentful/contentful-cli"
  url "https://registry.npmjs.org/contentful-cli/-/contentful-cli-4.0.18.tgz"
  sha256 "8fb06e228a53b5370bd325cb31ab91e08e7cbacdc938cc607d539c530d1999e7"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-8"
    sha256 cellar: :any_skip_relocation, sequoia: "e5a7f0ecba01e80021aa0ee6dee64d6d9b4bd3b00b0e80922b3b8a8bc03d4197"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    # The npm release is already transpiled; do not install its native build-only compiler.
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.fetch("dependencies").delete("typescript")
    (buildpath/"package.json").atomic_write(JSON.generate(package_json))

    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output = shell_output("#{bin}/contentful space list 2>&1", 1)
    assert_match "🚨  Error: You have to be logged in to do this.", output
    assert_match "You can log in via contentful login", output
    assert_match "Or provide a management token via --management-token argument", output
  end
end
