#!/usr/bin/env bash
# macOS defaults. Safe to re-run. Called by install.sh.
#   COMPUTER_NAME=rcrowe-laptop ./defaults.sh   also sets the computer name
set -euo pipefail

echo "macOS defaults..."

# Stop System Settings overriding the changes below
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

# Ask for the administrator password upfront, and keep sudo alive until finished
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# ~~~~~~~~~~~~~
# General UI/UX
# ~~~~~~~~~~~~~

if [[ -n "${COMPUTER_NAME:-}" ]]; then
  sudo scutil --set ComputerName "$COMPUTER_NAME"
  sudo scutil --set HostName "$COMPUTER_NAME"
  sudo scutil --set LocalHostName "$COMPUTER_NAME"
  sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string "$COMPUTER_NAME"
fi

# Disable the startup chime (Apple silicon)
sudo nvram StartupMute=%01

# Increase window resize speed for Cocoa applications
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Automatically quit printer app once the print jobs complete
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Disable smart dashes and quotes as they're annoying when typing code
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false

# ~~~~~~~~~~~~~
# Screen
# ~~~~~~~~~~~~~

# Screenshots: PNG on the desktop, no shadow, no thumbnail preview
defaults write com.apple.screencapture location -string "${HOME}/Desktop"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true
defaults write com.apple.screencapture show-thumbnail -bool false

# ~~~~~~~~~~~~~
# Finder
# ~~~~~~~~~~~~~

# Show hidden files, all filename extensions, and the path bar
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true

# Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# When performing a search, search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable the warning when changing a file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Use list view in all Finder windows by default
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Dock, Spaces, and hot corners
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Enable highlight hover effect for the grid view of a stack
defaults write com.apple.dock mouse-over-hilite-stack -bool true

# Set the icon size of Dock items to 44 pixels
defaults write com.apple.dock tilesize -int 44

# Minimize with the scale effect, into a separate Dock icon
defaults write com.apple.dock mineffect -string "scale"
defaults write com.apple.dock minimize-to-application -bool false

# Show only open applications in the Dock, and no recent applications
defaults write com.apple.dock static-only -bool true
defaults write com.apple.dock show-recents -bool false

# Don't automatically rearrange Spaces based on most recent use
defaults write com.apple.dock mru-spaces -bool false

# Automatically hide and show the Dock, with no delay or animation
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0

# Make Dock icons of hidden applications translucent
defaults write com.apple.dock showhidden -bool true

# Disable hot corners
defaults write com.apple.dock wvous-tl-corner -int 0
defaults write com.apple.dock wvous-tr-corner -int 0
defaults write com.apple.dock wvous-bl-corner -int 0
defaults write com.apple.dock wvous-br-corner -int 0

# ~~~~~~~~~~~~~
# Ice
# ~~~~~~~~~~~~~

# Automatically update
defaults write com.jordanbaird.Ice SUAutomaticallyUpdate -bool true
defaults write com.jordanbaird.Ice SUEnableAutomaticChecks -bool true

# Always hidden section
defaults write com.jordanbaird.Ice EnableAlwaysHiddenSection -bool true

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Restart affected applications
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~

killall Dock Finder &>/dev/null || true
if killall Ice &>/dev/null; then
  open -a Ice
fi
