{
  internal.homeModules.desktop =
    { lib, ... }:
    let
      ipc = "noctalia msg ";

      once = action: {
        inherit action;
        repeat = false;
      };
      whenLocked = action: {
        inherit action;
        allow_when_locked = true;
      };

      workspaceBinds = lib.mergeAttrsList (
        map (i: {
          "Mod+${i}" = "workspace-switch --index ${i}";
          "Mod+Shift+${i}" = "window-move-to-workspace --index ${i}";
        }) (map toString (lib.range 1 9))
      );
    in
    {
      programs.umbriel.settings.keybinds = {
        # Applications and session
        "Mod+Return" = once "spawn ghostty";
        "Mod" = "spawn ${ipc}panel-toggle launcher";
        "Mod+B" = "spawn google-chrome";
        "Mod+Ctrl+B" = "spawn google-chrome --incognito";
        "Mod+E" = "spawn luciole";
        "Mod+Q" = once "window-close";
        "Mod+Escape" = "session-quit";
        "Mod+Shift+Escape" = once "shortcuts-inhibit-toggle" // {
          allow_when_inhibited = true;
        };

        # Media, volume and brightness keys
        "XF86AudioRaiseVolume" = whenLocked "spawn ${ipc}volume-up";
        "XF86AudioLowerVolume" = whenLocked "spawn ${ipc}volume-down";
        "XF86AudioMute" = whenLocked "spawn ${ipc}volume-mute" // {
          repeat = false;
        };
        "XF86AudioPlay" = whenLocked "spawn ${ipc}media toggle" // {
          repeat = false;
        };
        "XF86AudioNext" = whenLocked "spawn ${ipc}media next";
        "XF86AudioPrev" = whenLocked "spawn ${ipc}media previous";
        "XF86MonBrightnessUp" = whenLocked "spawn ${ipc}brightness-up";
        "XF86MonBrightnessDown" = whenLocked "spawn ${ipc}brightness-down";

        # Focus and movement
        "Alt+Tab" = "spawn ${ipc}window-switcher hold all";
        "Alt+Shift+Tab" = "spawn ${ipc}window-switcher hold all reverse";
        "Mod+Left" = "window-focus-left";
        "Mod+Down" = "window-focus-down";
        "Mod+Up" = "window-focus-up";
        "Mod+Right" = "window-focus-right";
        "Mod+H" = "window-focus-left";
        "Mod+J" = "window-focus-down";
        "Mod+K" = "window-focus-up";
        "Mod+L" = "window-focus-right";
        "Mod+F1" = "window-focus-next";
        "Mod+Shift+Left" = "column-move-left";
        "Mod+Shift+Down" = "window-move-down";
        "Mod+Shift+Up" = "window-move-up";
        "Mod+Shift+Right" = "column-move-right";

        # Window state and layout
        "Mod+T" = once "window-toggle-floating";
        "Mod+Shift+T" = once "window-focus-switch-floating";
        "Mod+P" = once "window-toggle-pinned";
        "Mod+M" = once "window-toggle-maximize";
        "Mod+F" = once "window-toggle-fullscreen";
        "Mod+R" = "window-cycle-primary-extent";
        "Mod+Shift+R" = "window-cycle-primary-extent-back";
        "Mod+Minus" = "window-modify-primary-extent -0.02";
        "Mod+Plus" = "window-modify-primary-extent +0.02";
        "Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.02";
        "Mod+Ctrl+Equal" = "window-modify-secondary-extent +0.02";
        "Mod+Comma" = "window-consume-left";
        "Mod+Period" = "window-consume-right";
        "Mod+Ctrl+Comma" = "window-consume-from-left";
        "Mod+Ctrl+Period" = "window-consume-from-right";
        "Mod+W" = once "column-toggle-tabbed";
        "Mod+Alt+Right" = "column-focus-tab-next";
        "Mod+Alt+Left" = "column-focus-tab-previous";
        "Mod+WheelUp" = "workspace-previous";
        "Mod+WheelDown" = "workspace-next";
        "Mod+Ctrl+WheelUp" = "zoom-in";
        "Mod+Ctrl+WheelDown" = "zoom-out";
        "Mod+O" = once "overview-toggle";
        "Mod+C" = once "cheatsheet-toggle";

        # Scratchpad
        "Mod+Shift+Space" = once "window-move-to-scratchpad";
        "Mod+Space" = "scratchpad-toggle";
        "Mod+Ctrl+Space" = once "window-restore-from-scratchpad";
        "Mod+Tab" = "scratchpad-focus-next";

        # Screenshots
        "Mod+Shift+S" = once "spawn ${ipc}screenshot-region --annotate";
      }
      // workspaceBinds;
    };
}
