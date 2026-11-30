--!nonstrict
-- Vigil service: the single authority for alarm + battery state.
noctalia.setUpdateInterval(1000)

local rev = 0
local lastSlot = nil
local nextMs = nil
local snoozeUntil = nil
local toastHideAt = nil
local nextTrigger = nil
local batPath = nil
local tick = 0
local soundReady = false

local function cfg(k) return noctalia.getConfig(k) end

-- ---------- sound ----------
local function loadSound()
  soundReady = false
  local f = cfg("sound_file")
  if f and f ~= "" then
    noctalia.sound.load("alarm", f, function(ok, err)
      soundReady = ok
      if not ok then noctalia.log("vigil: sound load failed: " .. tostring(err)) end
    end)
  end
end
loadSound()

-- ---------- alarm ----------
local function fireAlarm()
  rev += 1
  noctalia.state.set("alarm", { rev = rev, title = cfg("alarm_title") })
  noctalia.state.set("alarm_active", true)
  noctalia.layer.configure("alarm", { output = cfg("alarm_output") })
  noctalia.layer.show("alarm")
  if soundReady then noctalia.sound.play("alarm") end
end

local function clearAlarm()
  noctalia.state.set("alarm_active", false)
  noctalia.layer.hide("alarm")
end

noctalia.state.watch("alarm_cmd", function(cmd)
  if type(cmd) ~= "table" then return end
  clearAlarm()
  if cmd.action == "snooze" then
    snoozeUntil = noctalia.nowMs() + cfg("snooze_minutes") * 60000
  else
    snoozeUntil = nil
  end
end)

local function checkClock()
  local now = noctalia.nowMs()
  if snoozeUntil and now >= snoozeUntil then
    snoozeUntil = nil
    fireAlarm()
    return
  end
  local interval = cfg("interval_minutes")
  if cfg("align_to_clock") then
    local h = tonumber(noctalia.formatTime("%H"))
    local m = tonumber(noctalia.formatTime("%M"))
    local mod = h * 60 + m
    if mod % interval == 0 then
      local slot = noctalia.formatTime("%Y%m%d") .. ":" .. mod
      if slot ~= lastSlot then
        lastSlot = slot
        fireAlarm()
      end
    end
  else
    if not nextMs then nextMs = now + interval * 60000 end
    if now >= nextMs then
      nextMs = now + interval * 60000
      fireAlarm()
    end
  end
end

-- ---------- battery ----------
local function findBattery()
  local list = noctalia.listDir("/sys/class/power_supply")
  if not list then return nil end
  for _, n in ipairs(list) do
    if string.sub(n, 1, 3) == "BAT" then return "/sys/class/power_supply/" .. n end
  end
  return nil
end

local function readBattery()
  if not batPath then batPath = findBattery() end
  if not batPath then return nil end
  local cap = noctalia.readFile(batPath .. "/capacity")
  local st = noctalia.readFile(batPath .. "/status")
  if not cap then batPath = nil return nil end
  return tonumber(cap), (string.gsub(st or "", "%s+", ""))
end

local function nextAfter(cap, step)
  local m = math.floor(cap / step) * step
  if cap == m then return math.max(m - step, 0) end
  return m
end

local function showBatteryToast(cap)
  rev += 1
  noctalia.state.set("battery_toast", { rev = rev, pct = cap, active = true })
  noctalia.layer.show("battery")
  toastHideAt = noctalia.nowMs() + cfg("battery_toast_seconds") * 1000
end

local function hideBatteryToast()
  toastHideAt = nil
  noctalia.state.set("battery_toast", { rev = rev, pct = 0, active = false })
  noctalia.layer.hide("battery")
end

local function checkBattery()
  if not cfg("battery_enabled") then return end
  local cap, status = readBattery()
  if not cap then return end
  local step = cfg("battery_step")
  if status == "Discharging" then
    if nextTrigger == nil then
      nextTrigger = nextAfter(cap, step)
    elseif cap <= nextTrigger then
      nextTrigger = nextAfter(cap, step)
      showBatteryToast(cap)
    end
  else
    -- charging / full / not charging: re-arm from the current level
    nextTrigger = nextAfter(cap, step)
  end
end

-- ---------- main loop ----------
function update()
  tick += 1
  checkClock()
  if tick % 5 == 0 then checkBattery() end
  if toastHideAt and noctalia.nowMs() >= toastHideAt then hideBatteryToast() end
end

function onConfigChanged()
  nextMs = nil
  nextTrigger = nil
  loadSound()
end

function onResume()
  -- Do not fire alarms missed while asleep.
  nextMs = nil
  snoozeUntil = nil
  nextTrigger = nil
  lastSlot = noctalia.formatTime("%Y%m%d") .. ":" ..
    (tonumber(noctalia.formatTime("%H")) * 60 + tonumber(noctalia.formatTime("%M")))
end

function onExit()
  noctalia.layer.hide("alarm")
  noctalia.layer.hide("battery")
end
