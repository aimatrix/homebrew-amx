# frozen_string_literal: true

# Formula for AIMatrix CLI - Multi-LLM Command Line Interface with AMX-Hub integration
class AimatrixCli < Formula
  desc "Multi-LLM CLI with AMX-Hub integration for AI agent management"
  homepage "https://github.com/aimatrix/amx-master-agent-cli"
  version "1.0.0"
  license "Apache-2.0"

  url "https://public.aimatrix.com/dist/aimatrix-cli/public/aimatrix-cli-1.0.0.tar.gz"
  sha256 "54198c84f2a5a1404db6a7933ea84e39fd04a74824cc592dba8973130e8f055d"

  depends_on "openjdk@17"
  depends_on "gradle" => :build

  def install
    # Set Java home
    ENV["JAVA_HOME"] = Formula["openjdk@17"].opt_prefix
    ENV["PATH"] = "#{ENV["JAVA_HOME"]}/bin:#{ENV["PATH"]}"

    # Clean any existing build artifacts
    system "./gradlew", "clean", "--no-daemon"

    # Build the fat JAR
    system "./gradlew", "fatJar", "--no-daemon"

    # Install the JAR
    libexec.install "build/libs/amx-cli-1.0.0-all.jar"

    # Create wrapper script
    (bin/"aimatrix-cli").write <<~EOS
      #!/bin/bash
      exec "#{Formula["openjdk@17"].opt_bin}/java" -jar "#{libexec}/amx-cli-1.0.0-all.jar" "$@"
    EOS

    # Create shorter alias
    (bin/"amx").write <<~EOS
      #!/bin/bash
      exec "#{Formula["openjdk@17"].opt_bin}/java" -jar "#{libexec}/amx-cli-1.0.0-all.jar" "$@"
    EOS

    # Make scripts executable
    chmod 0755, bin/"aimatrix-cli"
    chmod 0755, bin/"amx"
  end

  test do
    # Test that the CLI runs and shows help
    assert_match "AIMatrix CLI", shell_output("#{bin}/amx --help")
    
    # Test version output
    assert_match "1.0.0", shell_output("#{bin}/amx --version")
    
    # Test status command
    assert_match "AMX-Hub", shell_output("#{bin}/amx status")
    
    # Test hub commands are available
    assert_match "auth", shell_output("#{bin}/amx hub --help")
    assert_match "workspace", shell_output("#{bin}/amx hub --help")
    assert_match "agent", shell_output("#{bin}/amx hub --help")
  end

  def caveats
    <<~EOS
      AIMatrix CLI has been installed!
      
      You can use either 'aimatrix-cli' or the shorter 'amx' command.
      
      To get started with AMX-Hub:
        amx hub auth login
        amx hub workspace list
        amx hub agent list
      
      For direct LLM chat:
        amx chat "Hello, AI!"
      
      View configuration:
        amx config --list
      
      Check status:
        amx status
    EOS
  end
end