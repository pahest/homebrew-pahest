class Pahest < Formula
  desc "See and back up your Claude Code, Codex and Claude desktop app sessions"
  homepage "https://github.com/pahest/pahest"
  url "https://github.com/pahest/pahest/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "1ca312dcf6507db6f68f938673e1a73b0141bb5d4f8dc39ffbc00851a5cfaffb"
  license "MIT"

  depends_on :macos
  depends_on "python@3.15"

  def install
    # Pahest uses only Python's standard library: the package is copied as it is.
    libexec.install "src/pahest"
    (bin/"pahest").write <<~SH
      #!/bin/sh
      PYTHONPATH="#{libexec}" exec "#{formula_opt_bin("python@3.15")}/python3.15" -m pahest "$@"
    SH
  end

  test do
    assert_match "pahest #{version}", shell_output("#{bin}/pahest --version")

    # One short Claude Code session in a test home folder: back it up and look for its page.
    ENV["HOME"] = testpath
    (testpath/".claude/projects/-tmp-demo/s1.jsonl").write <<~JSONL
      {"type":"user","timestamp":"2026-10-24T10:00:00.000Z","cwd":"/tmp/demo","sessionId":"s1","message":{"role":"user","content":"Say hello"}}
      {"type":"assistant","timestamp":"2026-10-24T10:01:00.000Z","cwd":"/tmp/demo","sessionId":"s1","message":{"role":"assistant","content":[{"type":"text","text":"Hello"}]}}
    JSONL
    assert_match "Claude Code        1 session", shell_output("#{bin}/pahest backup #{testpath}/backups")
    page = Dir["#{testpath}/backups/*/pages/claude-code/s1.html"].first
    assert_match "Say hello", File.read(page)
  end
end
