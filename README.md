# Vigil

Noctalia plugin (plugin_api 36).

- **Full-screen time alarm** every N minutes (default 30, aligned to :00/:30). Stays until you press Dismiss (or Snooze).
  Sits on the `overlay` layer with exclusive keyboard, so it covers a maximized window and a hidden bar.
- **Battery toasts** each time charge falls through a multiple of 10% (configurable); auto-hides after a few seconds, click-through.
- **Lockscreen**: Noctalia always draws the session lock above every layer surface, so the full-screen layer
  cannot show there. Instead add the `banner` widget to the lockscreen; it appears only while an alert is live
  and has a Dismiss button for the alarm.

## Install (local dev)
Copy this folder to your plugin path source, or add it as a `path` source, then enable "Vigil" in Settings -> Plugins.

## Lockscreen widget
```toml
[lockscreen_widgets.widget.vigil]
type       = "n3ptune-plan3t/vigil:banner"
output     = "eDP-1"
cx         = 960.0
cy         = 220.0
box_width  = 520.0
box_height = 300.0
```
