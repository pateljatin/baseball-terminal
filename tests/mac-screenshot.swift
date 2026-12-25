// mac-screenshot.swift - writes a Terminal profile that uses the Nerd Font and runs list-themes.
// Opening the file needs no permission to control Terminal, unlike AppleScript.
import AppKit

guard let font = NSFont(name: "CaskaydiaCoveNFM-Regular", size: 14) else {
  print("Font CaskaydiaCoveNFM-Regular is not installed")
  exit(1)
}
let profile: [String: Any] = [
  "name": "baseball-shot",
  "type": "Window Settings",
  "Font": try NSKeyedArchiver.archivedData(withRootObject: font, requiringSecureCoding: false),
  "columnCount": 100,
  "rowCount": 30,
  "CommandString": "cd ~ && clear && list-themes",
  "RunCommandAsShell": false,
]
let data = try PropertyListSerialization.data(fromPropertyList: profile, format: .xml, options: 0)
try data.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
