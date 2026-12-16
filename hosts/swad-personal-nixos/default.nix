{ ... }:

{
  imports = [
    ../../modules/common.nix
    ../../modules/settuings.nix
    ./hardware-configuration.nix
  ];

  home-manager.users.swad = import ../../home/swad.nix;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "swad-personal-nixos";

  time.timeZone = "America/Phoenix";

  # UTM (QEMU backend) with virtio-gpu-gl-pci for niri.
  hardware.graphics.enable = true;

  # virgl tops out at GL 4.1 and Ghostty needs 4.3, so render it on llvmpipe.
  # The share/ rewrite keeps D-Bus/systemd activation on the wrapper.
  nixpkgs.overlays = [
    (_: prev: {
      ghostty = prev.symlinkJoin {
        name = "ghostty-llvmpipe";
        paths = [ prev.ghostty ];
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/ghostty \
            --set LIBGL_ALWAYS_SOFTWARE 1 \
            --set GDK_DISABLE gles-api
          for f in $(grep -Rl ${prev.ghostty} $out/share); do
            cp --remove-destination "$(readlink -f "$f")" "$f"
            substituteInPlace "$f" --replace-quiet ${prev.ghostty} $out
          done
        '';
        inherit (prev.ghostty) meta;
        passthru = prev.ghostty.passthru // {
          inherit (prev.ghostty) terminfo shell_integration;
        };
      };
    })
  ];

  # macOS remaps Caps Lock to Right Option (hidutil), since UTM otherwise sends
  # it as a lock toggle; restore it here for mouseless's tap-hold binding.
  # The ISO key left of Z arrives as KEY_102ND (`<` on a US layout).
  services.udev.extraHwdb = ''
    evdev:input:b0003v0627p0001*
     KEYBOARD_KEY_700e6=capslock
     KEYBOARD_KEY_70064=grave
  '';

  # virgl (GL 4.1 via ANGLE/Metal) breaks Flutter and QtWebEngine.
  swad.niri.environment.LIBGL_ALWAYS_SOFTWARE = "1";

  # Fits macOS full screen on the 14" panel at the default 1512x982 scaling
  # (notch excluded), with UTM's Retina Mode on. UTM can't auto-resize under
  # Wayland (SPICE agent is X11-only).
  swad.niri.outputs = ''
    output "Virtual-1" {
      mode custom=true "3024x1890@60"
      scale 2
    }
  '';

  system.stateVersion = "26.05";
}
