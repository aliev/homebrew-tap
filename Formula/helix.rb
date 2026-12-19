# Template for the Homebrew formula published to aliev/homebrew-tap.
#
# The Release workflow renders this file by replacing the placeholder tokens
# with the tag and the checksums of the archives it just uploaded, then commits
# the result to the tap. Edit the formula here, not in the tap: anything changed
# there is overwritten by the next release.
class Helix < Formula
  desc "Post-modern modal text editor, with this fork's persistent undo"
  homepage "https://github.com/aliev/helix"
  version "25.7.1-ali.4"
  license "MPL-2.0"

  on_macos do
    on_arm do
      url "https://github.com/aliev/helix/releases/download/25.7.1-ali.4/helix-25.7.1-ali.4-aarch64-macos.tar.xz"
      sha256 "b2668add7a65a10b7b8e38df78f2ef69e8b94c50fb4040e5524e47d3c829fdc9"
    end
    on_intel do
      url "https://github.com/aliev/helix/releases/download/25.7.1-ali.4/helix-25.7.1-ali.4-x86_64-macos.tar.xz"
      sha256 "3f230ee08b6309211d8ca75acbe63c2040b10c01edb5fff637cf89919a193c89"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/aliev/helix/releases/download/25.7.1-ali.4/helix-25.7.1-ali.4-aarch64-linux.tar.xz"
      sha256 "9c2633f062fa81e89aab99996d534e26f0954fc5374b2fbb145396364356ec4e"
    end
    on_intel do
      url "https://github.com/aliev/helix/releases/download/25.7.1-ali.4/helix-25.7.1-ali.4-x86_64-linux.tar.xz"
      sha256 "0a99ce40abb297344a5c7c86ecc8fd14a4f0ce54acc58a02f06d2532ccc41701"
    end
  end

  def install
    # `hx` finds its runtime directory beside the executable, resolving the
    # symlink first (helix-loader/src/lib.rs), so keeping the two together in
    # libexec needs neither a wrapper script nor HELIX_RUNTIME.
    libexec.install "hx", "runtime"
    bin.install_symlink libexec/"hx"

    bash_completion.install "contrib/completion/hx.bash" => "hx"
    fish_completion.install "contrib/completion/hx.fish"
    zsh_completion.install "contrib/completion/hx.zsh" => "_hx"
  end

  def caveats
    <<~EOS
      This is a personal fork of helix. It installs the same `hx` binary as the
      homebrew-core `helix` formula, so only one of the two can be linked.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hx --version")
    # `hx --health` prints the runtime directories it resolved. Asserting the
    # libexec path appears there proves the symlink-canonicalizing lookup found
    # the runtime we installed, which is the one thing a wrapper script would
    # otherwise be needed for.
    assert_match (libexec/"runtime").to_s, shell_output("#{bin}/hx --health")
  end
end
