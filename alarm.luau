--!nonstrict
-- Full-screen alarm layer (one instance per output).
noctalia.setUpdateInterval(1000)

local function dismiss()
  noctalia.state.set("alarm_cmd", { action = "dismiss", t = noctalia.nowMs() })
end

local function snooze()
  noctalia.state.set("alarm_cmd", { action = "snooze", t = noctalia.nowMs() })
end

local function render()
  local st = noctalia.state.get("alarm") or {}
  local mins = noctalia.getConfig("snooze_minutes")
  layer.render(ui.column({ fill = "surface", flexGrow = 1, align = "center", justify = "center", gap = 18, padding = 48 }, {
    ui.glyph({ name = "alarm", size = 80, color = "primary" }),
    ui.label({ text = st.title or "Time check", fontSize = 30, color = "on_surface_variant", textAlign = "center" }),
    ui.label({ text = noctalia.formatTime(noctalia.getConfig("time_format")), fontSize = 180, fontWeight = "heavy", color = "on_surface", textAlign = "center" }),
    ui.label({ text = noctalia.formatTime("%A, %d %B %Y"), fontSize = 28, color = "on_surface_variant", textAlign = "center" }),
    ui.spacer({ height = 32 }),
    ui.row({ gap = 16, justify = "center", align = "center" }, {
      ui.button({ key = "dismiss", text = "Dismiss", glyph = "check", variant = "primary", controlSize = "lg", onClick = dismiss }),
      ui.button({ key = "snooze", text = "Snooze " .. tostring(mins) .. " min", glyph = "zzz", variant = "outline", controlSize = "lg", onClick = snooze }),
    }),
  }))
end

function update() render() end
render()
