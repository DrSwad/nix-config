{ lib, osConfig, pkgs, ... }:

{
  home.packages = [ pkgs.swaylock ];

  xdg.configFile."niri/config.kdl".text = ''
    ${osConfig.swad.niri.outputs}
    environment {
    ${lib.concatStrings (lib.mapAttrsToList (k: v: "  ${k} \"${v}\"\n") osConfig.swad.niri.environment)}}
    input {
      keyboard {
        xkb {
          layout "us"
        }
      }
    }
    binds {
      Mod+Shift+Slash { show-hotkey-overlay; }
      Mod+Shift+E { quit; }
      Print { screenshot; }

      Mod+Return hotkey-overlay-title="Terminal: ghostty" { spawn "ghostty"; }
      Mod+Space hotkey-overlay-title="App Launcher: rofi" { spawn "rofi" "-show" "drun"; }
      Mod+Q { close-window; }
      Super+Alt+L hotkey-overlay-title="Lock the Screen: swaylock" { spawn "${pkgs.swaylock}/bin/swaylock" "-f" "-c" "1a1a1a"; }
      Mod+T hotkey-overlay-title="Switch Goal: goal" { spawn "goal" "switch"; }
      Mod+V hotkey-overlay-title="Clipboard History: clip" { spawn "clip"; }
      Mod+D hotkey-overlay-title="Dictionary: define" { spawn "define"; }

      Mod+H  { focus-column-left; }
      Mod+L { focus-column-right; }
      Mod+K    { focus-window-up; }
      Mod+J  { focus-window-down; }

      Mod+Shift+H  { move-column-left; }
      Mod+Shift+L { move-column-right; }
      Mod+Shift+K    { move-window-up; }
      Mod+Shift+J  { move-window-down; }

      Mod+Ctrl+H  { focus-monitor-left; }
      Mod+Ctrl+L { focus-monitor-right; }
      Mod+Ctrl+Shift+H  { move-column-to-monitor-left; }
      Mod+Ctrl+Shift+L { move-column-to-monitor-right; }

      Mod+F { maximize-column; }
      Mod+Shift+F { fullscreen-window; }
      Mod+R { switch-preset-column-width; }

      Mod+Comma  { consume-window-into-column; }
      Mod+Period { expel-window-from-column; }

      Mod+1 { focus-workspace 1; }
      Mod+2 { focus-workspace 2; }
      Mod+3 { focus-workspace 3; }

      Mod+W       { toggle-window-floating; }
      Mod+Shift+W { switch-focus-between-floating-and-tiling; }
    }
  '';
}
