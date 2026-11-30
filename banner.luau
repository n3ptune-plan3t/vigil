--!nonstrict
-- Lockscreen (or desktop) banner: shows the live alarm / battery toast, hidden otherwise.
desktopWidget.setWantsSecondTicks(true)

local function render()
  local alarmOn = noctalia.state.get("alarm_active")
  local bt = noctalia.state.get("battery_toast")
  if alarmOn then
    local st = noctalia.state.get("alarm") or {}
    desktopWidget.setVisible(true)
    desktopWidget.render(ui.column({ fill = "surface", radius = 24, align = "center", justify = "center", gap = 10, padding = 24 }, {
      ui.label({ text = st.title or "Time check", fontSize = 20, color = "on_surface_variant", textAlign = "center" }),
      ui.label({ text = noctalia.formatTime(noctalia.getConfig("time_format")), fontSize = 96, fontWeight = "heavy", color = "primary", textAlign = "center" }),
      ui.button({ text = "Dismiss", glyph = "check", variant = "primary", controlSize = "lg",
        onClick = function() noctalia.state.set("alarm_cmd", { action = "dismiss", t = noctalia.nowMs() }) end }),
    }))
  elseif type(bt) == "table" and bt.active then
    desktopWidget.setVisible(true)
    desktopWidget.render(ui.row({ fill = "surface", radius = 24, align = "center", justify = "center", gap = 14, padding = 24 }, {
      ui.glyph({ name = "battery", size = 40, color = bt.pct <= 20 and "error" or "primary" }),
      ui.label({ text = "Battery " .. tostring(bt.pct) .. "%", fontSize = 32, fontWeight = "bold", color = "on_surface" }),
    }))
  else
    desktopWidget.setVisible(false)
  end
end

function update() render() end
render()
