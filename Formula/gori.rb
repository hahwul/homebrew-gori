# typed: strict
# frozen_string_literal: true

# This file is rendered by gori's release pipeline (.github/workflows/publish-homebrew.yml).
# DO NOT EDIT by hand.
class Gori < Formula
  desc "TUI web proxy (MITM) for inspecting, intercepting and replaying HTTP traffic"
  homepage "https://github.com/hahwul/gori"
  version "0.10.1"
  license "Apache-2.0"

  on_macos do
    # macOS release archives are self-contained: scripts/package-macos.sh bundles
    # every Homebrew-linked dylib (OpenSSL, brotli, zstd, libyaml, gmp, pcre2, gc)
    # next to the binary, rewrites load paths to @executable_path/lib and re-signs
    # each image, so no brew dependency is needed. libsqlite3 is not bundled: it
    # resolves to /usr/lib/libsqlite3.dylib, which every macOS ships.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.10.1/gori-v0.10.1-osx-arm64.tar.gz"
      sha256 "af3d8406deff05662b16d8df8059f170c7cffc4fc1754821a4b717584b42736c"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.10.1/gori-v0.10.1-osx-x86_64.tar.gz"
      sha256 "d6573d421610568a40fda815713bbc2ee8771897e98a7d59be49d21b6362f28a"
    end
  end

  on_linux do
    # Linux release binaries are statically linked (musl), so they are self-contained.
    on_arm do
      url "https://github.com/hahwul/gori/releases/download/v0.10.1/gori-v0.10.1-linux-arm64"
      sha256 "50096e7fa4f1c2678b790357c208c45149b6fad813205060db5619e2f84134f4"
    end
    on_intel do
      url "https://github.com/hahwul/gori/releases/download/v0.10.1/gori-v0.10.1-linux-x86_64"
      sha256 "457c92bc9b95395f67a189a9e8bd492adbd68c1017021fc15a98f389f0bb7cb2"
    end
  end

  def install
    if OS.mac?
      # The macOS tarball extracts to `gori` + `lib/*.dylib`. Keep them together
      # in libexec (the binary resolves dylibs via @executable_path/lib) and expose
      # the CLI through a symlink; execve canonicalizes the symlink so
      # @executable_path still points at libexec.
      libexec.install "gori", "lib"
      bin.install_symlink libexec/"gori"
    else
      bin.install Dir["gori-v#{version}-linux-*"].first => "gori"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gori --version")
  end
end
