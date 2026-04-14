class Allegro4 < Formula
  desc "Allegro 4 game library patched for macOS Apple Silicon (arm64)"
  homepage "https://github.com/thibaultLefort/allegro4.5"
  url "https://github.com/thibaultLefort/allegro4.5/archive/refs/tags/v4.4.3.1.tar.gz"
  sha256 "15538183cdf910b21d4d8caa02c4c5591c88eb623d0d282d1e76e33478484516"
  license "Zlib"  # Allegro 4's license
  depends_on "cmake" => :build
  depends_on :macos
  depends_on arch: :arm64
  def install
    srcdir = buildpath/"allegro-4.4.3.1"
    sdk = MacOS.sdk_path
    args = %W[
      -DCMAKE_BUILD_TYPE=Release
      -DCMAKE_OSX_ARCHITECTURES=arm64
      -DCMAKE_OSX_SYSROOT=#{sdk}
      -DCMAKE_INSTALL_PREFIX=#{prefix}
      -DWANT_LEGACY_MACOSX=OFF
      -DMAGIC_MAIN=OFF
      -DWANT_EXAMPLES=OFF
      -DWANT_TOOLS=OFF
      -DWANT_TESTS=OFF
      -DWANT_ALLEGROGL=OFF
      -DWANT_LOADPNG=OFF
      -DWANT_LOGG=OFF
      -DWANT_JPGALLEG=OFF
      -DWANT_FRAMEWORKS=OFF
      -DWANT_MODULES=OFF
      -DWANT_OSS=OFF
      -DWANT_ALSA=OFF
      -DWANT_JACK=OFF
      -DWANT_SGIAUDIO=OFF
    ]
    mkdir "build" do
      system "cmake", "..", *std_cmake_args, *args
      system "cmake", "--build", ".", "--target", "allegro", "alleg-main", "-j#{ENV.make_jobs}"
    end
    # Manual install (same logic as your install.sh)
    lib.install "build/lib/liballeg.4.4.3.dylib"
    lib.install_symlink "liballeg.4.4.3.dylib" => "liballeg.4.4.dylib"
    lib.install_symlink "liballeg.4.4.dylib" => "liballeg.dylib"
    lib.install "build/lib/liballeg-main.a" if File.exist?("build/lib/liballeg-main.a")
    include.install Dir["allegro-4.4.3.1/include/*"]
    if File.exist?("build/allegro-config")
      bin.install "build/allegro-config"
    end
  end
  test do
    (testpath/"test.c").write <<~C
      #include <allegro.h>
      int main(void) {
          return 0;
      }
      END_OF_MAIN()
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}",
           "-lalleg-main", "-lalleg", "-framework", "Cocoa",
           "-o", "test"
  end
end
