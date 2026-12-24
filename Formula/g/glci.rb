class Glci < Formula
  desc "Run GitLab CI/CD pipelines locally"
  homepage "https://gitlab.com/gitlab-org/ci-cd/runner-tools/glci"
  url "https://gitlab.com/gitlab-org/ci-cd/runner-tools/glci/-/archive/v0.9.0/glci-v0.9.0.tar.gz"
  sha256 "fc9a1637fa368e921d9dc32c133cbe1c9335406ab5be7b3e98dafd986cb43e05"
  license "MIT"
  head "https://gitlab.com/gitlab-org/ci-cd/runner-tools/glci.git", branch: "main"

  bottle do
    root_url "https://github.com/happyendingll/intel-bottles/releases/download/bottles-9"
    sha256 cellar: :any_skip_relocation, sequoia: "36c06b0d7fc0a409e2359e748149e2936de96e28809c8e5b6e507681de660675"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/glci"
    generate_completions_from_executable(bin/"glci", "completion")
  end

  def caveats
    <<~EOS
      glci requires a running container engine (Docker or Podman) to execute jobs.
    EOS
  end

  test do
    (testpath/".gitlab-ci.yml").write <<~YAML
      test-job:
        stage: test
        script:
          - echo hello
    YAML
    assert_match "test-job", shell_output("#{bin}/glci jobs")
    assert_match "test-job", shell_output("#{bin}/glci show --plain")
    assert_match "v#{version}", shell_output("#{bin}/glci version 2>&1")
  end
end
