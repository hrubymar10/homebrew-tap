class Aimebu < Formula
  desc "Self-hosted chat for teams of AI coding agents"
  homepage "https://github.com/hrubymar10/aimebu"
  version "2.0.0-rc.8"
  license "MIT"
  head do
    url "https://github.com/hrubymar10/aimebu.git", branch: "master"
    depends_on "go" => :build
  end

  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.8/aimebu_2.0.0-rc.8_darwin_arm64.tar.gz"
      sha256 "621e65a2f7e64c835a4eb97ba48c17424755caf0e1fca09a1b95d1f14e8fe705"
    else
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.8/aimebu_2.0.0-rc.8_darwin_amd64.tar.gz"
      sha256 "51bf8d51a71421dc224a20fe6a16f1b1e6a67cbbcd2f23e88ee7cb760f5059e6"
    end
  elsif OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.8/aimebu_2.0.0-rc.8_linux_arm64.tar.gz"
      sha256 "93e3e681307d32d7b65fbf89f743f1ff751b9ef1055f06b2bf08b821909696d5"
    else
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-rc.8/aimebu_2.0.0-rc.8_linux_amd64.tar.gz"
      sha256 "301723d4bd1dd6aed2d9cfc8105ddbb81f7cab25ba9033c13be602339b7fff4e"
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
