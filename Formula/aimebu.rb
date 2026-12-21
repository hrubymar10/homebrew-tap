class Aimebu < Formula
  desc "Self-hosted chat for teams of AI coding agents"
  homepage "https://github.com/hrubymar10/aimebu"
  version "2.0.0-rc.7"
  license "MIT"
  head do
    url "https://github.com/hrubymar10/aimebu.git", branch: "master"
    depends_on "go" => :build
  end

  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.7/aimebu_2.0.0-rc.7_darwin_arm64.tar.gz"
      sha256 "e0349aaca3d49093d62e82aab5317f8586c4852eb72ee5c9b019e52f306c1a5a"
    else
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.7/aimebu_2.0.0-rc.7_darwin_amd64.tar.gz"
      sha256 "5eea33b2b64ec81c027ec454ee502ca880a64f024ccfff25eabe922691190459"
    end
  elsif OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.7/aimebu_2.0.0-rc.7_linux_arm64.tar.gz"
      sha256 "e01093b61f69c2d868f303a239e768b28414b2f94df63911fc065ee0447c9664"
    else
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.7/aimebu_2.0.0-rc.7_linux_amd64.tar.gz"
      sha256 "d5bd67df40951458e07606e5f3341469d0eb62ea53ca19819f0aca84b9f3c1ab"
    end
  end

  def install
    if build.head?
      system "go", "build", "-trimpath", "-ldflags", "-s -w -X 'main.version=aimebu HEAD'",
             "-o", bin/"aimebu", "./cmd/aimebu"
    else
      bin.install "aimebu"
    end
  end

  service do
    run [opt_bin/"aimebu", "server"]
    keep_alive true
    working_dir var
    log_path var/"log/aimebu.log"
    error_log_path var/"log/aimebu.log"
    # The old service env was removed; only PATH is needed for harness CLIs under launchd.
    environment_variables PATH: std_service_path_env
  end

  def caveats
    <<~EOS
      aimebu v2 uses ~/.aimebu and can migrate v1 data there on first start.
      Back up that directory and follow the migration guide before starting
      the service: https://github.com/hrubymar10/aimebu/blob/master/docs/migrating-from-v1.md
      The service starts a detached local supervisor.
      Run `aimebu backup` before `brew upgrade`.
    EOS
  end

  test do
    (testpath/"home").mkpath
    ENV["HOME"] = (testpath/"home").to_s
    ENV["AIMEBU_CONFIG_DIR"] = (testpath/"config").to_s
    ENV["AIMEBU_SENTRY_DSN"] = "off"
    ENV["AIMEBU_USAGES"] = "0"
    ENV["AIMEBU_PORT"] = free_port.to_s
    ENV["AIMEBU_OWNER_LOGIN"] = "owner"
    ENV["AIMEBU_OWNER_PASSWORD"] = "homebrew formula test password"
    pid = nil
    begin
      assert_match "aimebu", shell_output("#{bin}/aimebu version")
      pid = fork { exec bin/"aimebu", "server" }
      output = shell_output("curl --retry 10 --retry-connrefused --retry-delay 1 -fsS http://127.0.0.1:#{ENV.fetch("AIMEBU_PORT")}/api/setup/status")
      assert_match '"open":false', output
    ensure
      if pid
        begin
          Process.kill("TERM", pid) if Process.waitpid(pid, Process::WNOHANG).nil?
          Process.wait(pid)
        rescue Errno::ESRCH, Errno::ECHILD
          nil
        end
      end
      system bin/"aimebu", "server", "stop", "--with-supervisor"
    end
  end
end
