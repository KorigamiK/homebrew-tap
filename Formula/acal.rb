class Acal < Formula
  desc "Fast Apple Calendar CLI for humans and coding agents"
  homepage "https://github.com/KorigamiK/acal"
  url "https://github.com/KorigamiK/acal/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "cc87c68efe349e658b6d07e449eb9171ac0829cc45a62774db34f8e4c47e74d1"
  license "MIT"
  head "https://github.com/KorigamiK/acal.git", branch: "main"

  depends_on macos: :sonoma

  def install
    system "swift", "build", "--disable-sandbox", "--configuration", "release"
    bin.install ".build/release/acal"
    pkgshare.install "skills", "examples"
  end

  def caveats
    <<~EOS
      acal reads and edits calendars through EventKit. The first command that
      touches your calendars asks for Calendars → Full Access for your terminal
      app; run `acal auth` to trigger it. If you denied it earlier, enable it in
      System Settings → Privacy & Security → Calendars.

      Start a daily rhythm template with `acal rhythm init`, then `acal plan`.

      To let coding agents use acal, link the bundled skill:
        ln -s #{opt_pkgshare}/skills/acal ~/.agents/skills/acal
        ln -s #{opt_pkgshare}/skills/acal ~/.claude/skills/acal
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/acal --version")
    assert_match "rhythm", shell_output("#{bin}/acal --help")
    ENV["ACAL_CONFIG_DIR"] = (testpath/"acal").to_s
    system bin/"acal", "rhythm", "init"
    assert_match "Morning routine", (testpath/"acal/rhythm.json").read
    assert_match "unknown config key", shell_output("#{bin}/acal config set bogus 1 2>&1", 1)
  end
end
