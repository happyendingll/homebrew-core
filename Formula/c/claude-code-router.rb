class ClaudeCodeRouter < Formula
  desc "Tool to route Claude Code requests to different models and customize any request"
  homepage "https://musistudio.github.io/claude-code-router/"
  url "https://registry.npmjs.org/@musistudio/claude-code-router/-/claude-code-router-3.1.6.tgz"
  sha256 "5fcf5ce431d450aee7fad5296da8007b517668b92f1a1dcaf7c4d28f08e2ec52"
  license "MIT"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-7"
    sha256 cellar: :any_skip_relocation, sequoia: "d6b2eb03ad9fad38719a3923344d64b4192e189dd37e531416aabfa24fffcc83"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args

    # better-sqlite3's prebuilt binary is skipped by the sandbox, so build it via node-gyp.
    cd libexec/"lib/node_modules/@musistudio/claude-code-router/node_modules/better-sqlite3" do
      system "npm", "run", "build-release"
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/".claude-code-router/config.json").write <<~JSON
      {
        "Providers": [
          {
            "name": "test",
            "api_base_url": "https://api.test.local/v1/chat/completions",
            "api_key": "sk-test",
            "models": ["test-model"]
          }
        ],
        "Router": { "default": "test,test-model" }
      }
    JSON

    output_log = testpath/"output.log"
    with_test_process(bin/"ccr", "start", "--port", free_port.to_s, "--no-gateway",
                      [:out, :err] => output_log.to_s) do
      30.times do
        break if output_log.exist? && output_log.read.include?("CCR service started")

        sleep 1
      end

      assert_match "CCR service stopped", shell_output("#{bin}/ccr stop")
    end
  end
end
