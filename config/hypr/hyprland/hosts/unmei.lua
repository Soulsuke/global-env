-- Set the monitor, resulotion and scaling (can be checked via wlr-randr):
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor(
  {
    output = "eDP-1",
    mode = "1920x1080@120",
    position = "0x0",
    scale = 1
  }
)

-- Mouse cursor size:
hl.env( "XCURSOR_SIZE", "24" )
hl.env( "HYPRCURSOR_SIZE", "24" )

-- Finally a kinda hybrid mode, I gave up to have this on this laptop with X11:
--  - intel card (/dev/dri/card1) will attempt to render most stuff
--  - nvidia card (/dev/dri/card0) will only be used when needed
-- Sadly only the nvidia card is connected to the display, so everything will
-- have to go through it. No power down.
hl.env( "AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card0" )

-- Nvidia-only setup, kept for reference.
-- Check: https://wiki.hyprland.org/Nvidia/
--hl.env( "LIBVA_DRIVER_NAME", "nvidia" )
--hl.env( "GBM_BACKEND", "nvidia-drm" )
--hl.env( "__GLX_VENDOR_LIBRARY_NAME", "nvidia" )
--hl.env( "NVD_BACKEND", "direct" )

