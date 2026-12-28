local uv = require("luv")
local Posix = {}
Posix.__index = Posix

local function open_tty(path)
  -- libuv may reopen the tty and change descriptor flags. Never give it
  -- stdin or stdout, which can share a file description with the shell.
  local fd, err = uv.fs_open(path, "r", 0)
  if not fd then return nil, err end
  local handle, tty_err = uv.new_tty(fd, true)
  if not handle or handle:fileno() ~= fd then uv.fs_close(fd) end
  return handle, tty_err
end

function Posix.new(opts)
  opts = opts or {}
  return setmetatable({
    input = opts.input or io.stdin,
    output = opts.output or io.stdout,
    tty_path = opts.tty_path or "/dev/tty",
    raw_tty = nil,
    tty = nil,
    color = nil,
    width = nil,
    height = nil,
  }, Posix)
end

function Posix:is_tty()
  if self.tty ~= nil then return self.tty end
  self.tty = os.getenv("TERM") ~= "dumb" and uv.guess_handle(0) == "tty" and uv.guess_handle(1) == "tty"
  return self.tty
end

function Posix:supports_color()
  if self.color == nil then self.color = self:is_tty() and os.getenv("NO_COLOR") == nil end
  return self.color
end

function Posix:refresh_size()
  local columns = tonumber(os.getenv("COLUMNS"))
  local lines = tonumber(os.getenv("LINES"))
  local handle = self.raw_tty or (self:is_tty() and open_tty(self.tty_path))
  if handle then
    local width, height = handle:get_winsize()
    if not self.raw_tty then handle:close() end
    if width then
      if width > 0 then columns = width end
      if height > 0 then lines = height end
    end
  end
  columns = columns and columns > 0 and columns or 80
  lines = lines and lines > 0 and lines or 24
  self.width, self.height = columns, lines
  return self.width, self.height
end

function Posix:size()
  if not self.width then return self:refresh_size() end
  return self.width, self.height
end

function Posix:write(value)
  self.output:write(tostring(value or ""))
end

function Posix:flush()
  self.output:flush()
end

function Posix:enable_raw()
  if self.raw_tty then return true end
  if not self:is_tty() then return false end
  local handle, err = open_tty(self.tty_path)
  if not handle then return false, err end
  -- The renderer writes CRLF itself; libuv's "raw" mode can translate LF again.
  local ok, mode_err = handle:set_mode("io")
  if not ok then
    handle:close()
    return false, mode_err
  end
  self.raw_tty = handle
  self.width, self.height = nil, nil
  return true
end

function Posix:disable_raw()
  local handle = self.raw_tty
  if not handle then return true end
  local ok, err = handle:set_mode("normal")
  handle:close()
  self.raw_tty = nil
  return not not ok, err
end

function Posix:read_byte()
  return self.input:read(1)
end

return Posix
