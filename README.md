# scroll-reverse

Reverses scroll direction for wheel mice only. The trackpad follows System Settings, and the mouse always scrolls the opposite way.

## Install

```
git clone <this repo> ~/tools/scroll-reverse
cd ~/tools/scroll-reverse
swiftc -O main.swift -o scroll-reverse && codesign --force --options runtime -s - scroll-reverse
sed "s|/Users/dork|$HOME|" local.scroll-reverse.plist > ~/Library/LaunchAgents/local.scroll-reverse.plist
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.scroll-reverse.plist
```

Then add `~/tools/scroll-reverse/scroll-reverse` in System Settings → Privacy & Security → Accessibility.

## After a rebuild

Remove it from the Accessibility list, add it again, then restart:

```
launchctl kickstart -k gui/$(id -u)/local.scroll-reverse
```

## Uninstall

```
launchctl bootout gui/$(id -u)/local.scroll-reverse
rm ~/Library/LaunchAgents/local.scroll-reverse.plist
```

Remove it from the Accessibility list too.

Magic Mouse scrolls like a trackpad, so it is not reversed.
