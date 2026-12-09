class Aimebu < Formula
  desc "Self-hosted chat for teams of AI coding agents"
  homepage "https://github.com/hrubymar10/aimebu"
  version "2.0.0-beta.6"
  license "MIT"
  head do
    url "https://github.com/hrubymar10/aimebu.git", branch: "master"
    depends_on "go" => :build
  end

  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-beta.6/aimebu_2.0.0-beta.6_darwin_arm64.tar.gz"
      sha256 "8e1622bf9d5b3563707e3f5bc78ba6910c3dbc81e5add87e93d982594597ba5a"
    else
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-beta.6/aimebu_2.0.0-beta.6_darwin_amd64.tar.gz"
      sha256 "ed9b9ae7960db7726e080f15a797ce4b375a1079200023fd2fd4a88bf9e8a61e"
    end
  elsif OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-beta.6/aimebu_2.0.0-beta.6_linux_arm64.tar.gz"
      sha256 "70de4ee9a4b71c3303c73a8bb10dd7a53e39ac34f32f1df051bac1432f694eb2"
    else
      url "https://github.com/hrubymar10/aimebu/releases/download/v2.0.0-beta.6/aimebu_2.0.0-beta.6_linux_amd64.tar.gz"
      sha256 "fb424f68cf6338957373e514b4f208e0013a16ffee3a3850ad558bcbcbc67d22"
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
