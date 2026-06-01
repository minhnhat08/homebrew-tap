cask "power-menu" do
  version "1.0.0"
  sha256 "835dfeeb497366f1029749d8bf29acbf0cd5fe5c4b1255954725bd64e72464c5"

  url "https://github.com/minhnhat08/power-menu/releases/download/v#{version}/PowerMenu.app.zip"
  name "PowerMenu"
  desc "Menu-bar control panel for macOS AC-power timers"
  homepage "https://github.com/minhnhat08/power-menu"

  depends_on macos: ">= :ventura"

  app "PowerMenu.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/PowerMenu.app"]
    plist = File.expand_path("~/Library/LaunchAgents/com.minhnhat.powermenu.plist")
    File.write(plist, <<~XML)
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
          <key>Label</key><string>com.minhnhat.powermenu</string>
          <key>ProgramArguments</key>
          <array><string>#{appdir}/PowerMenu.app/Contents/MacOS/PowerMenu</string></array>
          <key>RunAtLoad</key><true/>
          <key>KeepAlive</key><false/>
      </dict>
      </plist>
    XML
    system_command "/bin/launchctl",
                   args: ["bootout", "gui/#{Process.uid}", plist],
                   must_succeed: false
    system_command "/bin/launchctl", args: ["bootstrap", "gui/#{Process.uid}", plist]
  end

  uninstall launchctl: "com.minhnhat.powermenu"

  zap trash: [
    "~/Library/LaunchAgents/com.minhnhat.powermenu.plist",
  ]
end
