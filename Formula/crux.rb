# typed: false
# frozen_string_literal: true

# Hand-maintained formula: not produced by scripts/generate-formula.py.
# See Formula/README.md for the ownership split and the release checklist.
class Crux < Formula
  desc "Governed AI agent runtime from Hive: run, observe and control agents"
  homepage "https://github.com/hivecommons/crux"
  license "Apache-2.0"

  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/hivecommons/crux/releases/download/v0.6.0/crux_0.6.0_darwin_arm64.tar.gz"
      sha256 "a87d5a85d011f9ae60f62de0d823f4f639e4dd28cb36be122467ac4a1d9634d4"
    end
    on_intel do
      url "https://github.com/hivecommons/crux/releases/download/v0.6.0/crux_0.6.0_darwin_amd64.tar.gz"
      sha256 "6ecc3e692c4a962cba7116d66da87618ac1271c0d3dcd8ed506f715bbaf0657e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/hivecommons/crux/releases/download/v0.6.0/crux_0.6.0_linux_arm64.tar.gz"
      sha256 "244efc71b66c37e300321601fbe7806f64094f062b339a16deff132ea00bf011"
    end
    on_intel do
      url "https://github.com/hivecommons/crux/releases/download/v0.6.0/crux_0.6.0_linux_amd64.tar.gz"
      sha256 "f85db7cc8d2c79223113599b144e984cb44639574589a169a073e403706d0031"
    end
  end

  def install
    bin.install "crux"
  end

  def caveats
    <<~EOS
      crux is developed in hivecommons/crux, the source of truth
      since crux#192 (the hive-side mirror was retired in hivecommons/hive#23890).
      File issues and pull requests in hivecommons/crux.

        crux serve --socket /tmp/crux.sock
        crux --server /tmp/crux.sock ps
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/crux --version")
    sock = testpath/"s.sock"
    log = testpath/"serve.log"
    pid = spawn bin/"crux", "serve", "--socket", sock, out: log.to_s, err: [:child, :out]
    begin
      50.times do
        break if sock.exist?

        sleep 0.2
      end
      assert_path_exists sock, "crux serve did not create #{sock}:\n#{log.read}"
      assert_match "NAME", shell_output("#{bin}/crux --server #{sock} ps")
    ensure
      begin
        Process.kill("INT", pid)
      rescue Errno::ESRCH
        # The server may have exited before creating its socket.
      end
      Process.wait(pid)
    end
  end
end
