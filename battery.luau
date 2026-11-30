--!nonstrict
-- Small corner toast; the service hides this layer after battery_toast_seconds.
local function render()
  local st = noctalia.state.get("battery_toast") or {}
  local pct = st.pct or 0
  layer.render(ui.row({ fill = "surface_container", radius = 16, border = "outline_variant", borderWidth = 1,
    flexGrow = 1, align = "center", gap = 16, padding = 20 }, {
    ui.glyph({ name = "battery", size = 40, color = pct <= 20 and "error" or "primary" }),
    ui.column({ gap = 4, align = "start" }, {
      ui.label({ text = "Battery " .. tostring(pct) .. "%", fontSize = 24, fontWeight = "bold", color = "on_surface" }),
      ui.progress({ progress = pct / 100, height = 6, width = 200, radius = 3 }),
    }),
  }))
end

noctalia.state.watch("battery_toast", function() render() end)
render()
