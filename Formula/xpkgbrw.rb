class Xpkgbrw < Formula
  desc "Collection of system utility scripts for Linux"
  homepage "https://github.com/nkabir/xpkgbrw"
  version "1.0.0"
  license "MIT"

  # Linux only
  depends_on :linux

  # Runtime dependencies
  depends_on "bc"        # For floating point calculations
  depends_on "coreutils" # For GNU utilities
  depends_on "util-linux" => :recommended  # For lscpu

  # Download from Git-hosted assets
  # URL will be updated by deploy.do script
  url "https://raw.githubusercontent.com/nkabir/xpkgbrw-releases/main/releases/v1.0.0/xpkgbrw-1.0.0-linux-x86_64.tar.gz"
  sha256 "f50a032a9c017f1e3721777d299ef04428e1ebcbe0324408a40ac21af36c79a6"

  def install
    # Install executable
    bin.install "bin/xpkgbrw-info"

    # Install library
    lib.install "lib/xpkgbrw"

    # Install data files
    share.install "share/xpkgbrw"

    # Install man pages
    man1.install "share/man/man1/xpkgbrw-info.1"
    man7.install "share/man/man7/xpkgbrw.7"

    # Fix paths in scripts
    inreplace bin/"xpkgbrw-info" do |s|
      s.gsub! "/home/linuxbrew/.linuxbrew/lib/xpkgbrw/xpkgbrw-lib.sh",
              "#{lib}/xpkgbrw/xpkgbrw-lib.sh"
      s.gsub! "/home/linuxbrew/.linuxbrew/share/xpkgbrw/xpkgbrw.conf",
              "#{share}/xpkgbrw/xpkgbrw.conf"
    end
  end

  def post_install
    # Create log directory if it doesn't exist
    (var/"log").mkpath
  end

  def caveats
    <<~EOS
      xpkgbrw has been installed. The main command is:
        xpkgbrw-info

      Configuration file is located at:
        #{share}/xpkgbrw/xpkgbrw.conf

      You can override the configuration by setting:
        export XPKGBRW_CONF=/path/to/your/config

      For colored output, use:
        xpkgbrw-info -c

      For JSON output, use:
        xpkgbrw-info -j
    EOS
  end

  test do
    # Test version output
    assert_match version.to_s, shell_output("#{bin}/xpkgbrw-info --version")

    # Test help output
    assert_match "Display system information", shell_output("#{bin}/xpkgbrw-info --help")

    # Test JSON output
    output = shell_output("#{bin}/xpkgbrw-info -j cpu")
    assert_match /"cpu"/, output
    assert_match /"cores"/, output

    # Test that library can be sourced
    system "bash", "-c", "source #{lib}/xpkgbrw/xpkgbrw-lib.sh"

    # Test configuration file exists
    assert_predicate share/"xpkgbrw/xpkgbrw.conf", :exist?
  end
end
