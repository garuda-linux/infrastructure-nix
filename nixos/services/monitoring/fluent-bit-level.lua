local ANSI = "\27%[[%d;]*[%a]"

-- Explicit level tokens, mapped to Loki's normalised names
local TOKENS = {
  emerg = "fatal",
  alert = "fatal",
  crit = "fatal",
  critical = "fatal",
  fatal = "fatal",
  panic = "fatal",
  error = "error",
  err = "error",
  warn = "warn",
  warning = "warn",
  wrn = "warn",
  notice = "info",
  info = "info",
  debug = "debug",
  trace = "debug",
}

-- Journald syslog priority, used only when the line carries no level token
local PRIORITY = {
  ["0"] = "fatal",
  ["1"] = "fatal",
  ["2"] = "fatal",
  ["3"] = "error",
  ["4"] = "warn",
  ["5"] = "info",
  ["6"] = "info",
  ["7"] = "debug",
}

-- Journald and Docker fields without a use in Loki, they make up most of each line
local UNUSED = {
  "boot_id",
  "cap_effective",
  "cmdline",
  "comm",
  "container_id",
  "container_id_full",
  "container_log_epoch",
  "container_log_ordinal",
  "container_tag",
  "exe",
  "gid",
  "image_name",
  "machine_id",
  "pid",
  "runtime_scope",
  "source_boottime_timestamp",
  "source_monotonic_timestamp",
  "source_realtime_timestamp",
  "stream_id",
  "syslog_facility",
  "syslog_pid",
  "syslog_timestamp",
  "systemd_cgroup",
  "systemd_invocation_id",
  "systemd_slice",
  "transport",
  "uid",
}

local URL_FIELDS = { "message", "request", "referer" }

local function mask_tokens(record)
  for _, field in ipairs(URL_FIELDS) do
    if type(record[field]) == "string" then
      record[field] = record[field]:gsub("(access_token=)[^&%s\"]+", "%1***")
    end
  end
end

local function earliest_token(lower)
  local pos, level
  for tok, lvl in pairs(TOKENS) do
    local s = lower:find("%f[%w]" .. tok .. "%f[%W]")
    if s and (pos == nil or s < pos) then
      pos, level = s, lvl
    end
  end
  return level
end

function process(tag, timestamp, record)
  if record["transport"] == "kernel" then
    -- Info and notice are mostly refused connections of the firewall
    if (tonumber(record["priority"]) or 7) > 4 then
      return -1, timestamp, record
    end
    record["systemd_unit"] = "kernel"
  end

  local msg = record["message"]
  local level

  if type(msg) == "string" then
    msg = msg:gsub(ANSI, "")
    record["message"] = msg
    level = earliest_token(msg:lower())
  end

  -- No explicit token: fall back to the journald priority
  if not level and record["container_id"] == nil then
    level = PRIORITY[tostring(record["priority"] or "")]
  end

  level = level or "unknown"

  -- Never ship anything below info to Loki
  if level == "debug" then
    return -1, timestamp, record
  end

  mask_tokens(record)

  for _, field in ipairs(UNUSED) do
    record[field] = nil
  end

  record["detected_level"] = level
  return 2, timestamp, record
end
