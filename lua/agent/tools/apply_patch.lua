-- OpenAI V4A function adapter. Generate and validate the complete candidate before writing.
local fs = require('agent.util.fs')
local path = require('agent.util.path')
local shell = require('agent.util.shell')
local diff_parser = require('agent.patch_diff')
local uv = require('luv')
local lint = require('agent.lint')
local validation = require('agent.patch_validation')
local M = {}
local function failure(message)
 return { is_error = true, content = tostring(message), summary = 'patch failed' }
end
function M.prepare(args, context)
  if type(args.path) ~= 'string' or args.path == '' then return nil, failure('path is required') end
  if args.type ~= 'create_file' and args.type ~= 'update_file' and args.type ~= 'delete_file' then
   return nil, failure('unknown patch operation')
  end
  if args.type == 'delete_file' and args.content ~= nil then return nil, failure('delete_file needs only path') end
  local target = path.resolve(args.path, context.cwd)
  local stat, stat_error, stat_code = uv.fs_lstat(target)
  if not stat and stat_code ~= 'ENOENT' then return nil, failure(stat_error) end
  local exists = stat ~= nil
  if args.type == 'create_file' and exists then return nil, failure('create_file target already exists') end
  if args.type ~= 'create_file' and not exists then return nil, failure(stat_error) end
  local original = ''
  if args.type == 'update_file' or args.type == 'delete_file' then
   local readable, content = pcall(fs.read_file, target)
   if args.type == 'update_file' and (not readable or type(content) ~= 'string') then
    return nil, failure(content or 'cannot read target')
   end
   original = readable and type(content) == 'string' and content or ''
  end
  if args.type == 'delete_file' then
   return { type = 'delete_file', path = args.path, target = target, original = original }, nil
  end
  local candidate = {}
  if args.content ~= nil then
   if args.type ~= 'create_file' or type(args.content) ~= 'string' or args.diff ~= nil then
    return nil, failure('Use content alone for create_file and diff alone for update_file')
   end
   candidate.content = args.content
  else
   -- Preserve plus-prefixed creation diffs from earlier sessions.
   if type(args.diff) ~= 'string' then return nil, failure('diff must be a string') end
   local ok, content = pcall(diff_parser.apply, original, args.diff,
    args.type == 'create_file' and 'create' or 'default')
   if not ok then return nil, failure(content) end
   candidate.content = content
  end
  if args.type == 'create_file' then
   local content = candidate.content
   if content ~= '' and content:sub(-1) ~= '\n' then content = content .. '\n' end
   local lint_error = lint.check_content(target, content, context.executor)
   if lint_error then return nil, failure('BLOCKED: patch would produce syntax errors, file NOT modified.\n' .. lint_error) end
   return { type = 'create_file', path = args.path, target = target, content = content }, nil
  end
  local lint_error = validation.check_candidate(target, original, candidate.content, context.executor)
  if lint_error then return nil, failure('BLOCKED: patch would produce syntax errors, file NOT modified.\n' .. lint_error) end
  return { type = 'update_file', path = args.path, target = target, original = original, content = candidate.content }, nil
end

local function cancellation(context)
  if context and type(context.cancelled) == 'function' and context.cancelled() == true then
   return { is_error = true, summary = 'cancelled', content = 'Patch cancelled before changing the target file.' }
  end
end

function M.commit(plan, context)
  -- Syntax checks and directory creation can process cancellation while waiting.
  local stopped = cancellation(context)
  if stopped then return stopped end
  if plan.type == 'delete_file' then
   local ok, err = os.remove(plan.target)
   if not ok then return failure(err) end
   return { is_error = false, content = 'Deleted ' .. plan.path, summary = 'deleted ' .. plan.path }
  end
  if plan.type == 'create_file' then
   local content = plan.content
   local made, mkdir_error = pcall(shell.capture, 'mkdir -p ' .. shell.quote(plan.target:match('^(.*)/[^/]*$')), context.executor)
   if not made then return failure(mkdir_error) end
   stopped = cancellation(context)
   if stopped then return stopped end
   -- Exclusive creation also rejects dangling symlinks and targets appearing during validation.
   local fd, open_error = uv.fs_open(plan.target, 'wx', 438) -- 0666, filtered by the process umask
   if not fd then return failure('File changed or cannot be created: ' .. tostring(open_error)) end
   local written, write_error = pcall(function()
    local offset = 0
    while offset < #content do
     local count, err = uv.fs_write(fd, content:sub(offset + 1), offset)
     assert(count and count > 0, err or 'short write')
     offset = offset + count
    end
   end)
   local closed, close_error = uv.fs_close(fd)
   if not written then return failure(write_error) end
   if not closed then return failure(close_error) end
   return { is_error = false, content = 'Created ' .. plan.path, summary = 'created ' .. plan.path }
  end
  -- Check after potentially slow syntax validation, immediately before the write.
  -- This detects intervening changes; it is not a filesystem compare-and-swap.
  local readable, current = pcall(fs.read_file, plan.target)
  if not readable or current ~= plan.original then
   return failure('File changed or became unreadable while preparing patch; inspect it again before retrying')
  end
  local written, err = pcall(fs.write_file, plan.target, plan.content)
  if not written then return failure(err) end
  return { is_error = false, content = 'Patched ' .. plan.path, summary = 'patched ' .. plan.path }
end

function M.rollback(plan)
  if type(plan) ~= 'table' or not plan.target then return end
  if plan.type == 'create_file' then
   pcall(os.remove, plan.target)
  elseif plan.type == 'update_file' or plan.type == 'delete_file' then
   pcall(fs.write_file, plan.target, plan.original or '')
  end
end

function M.execute(args, context)
  local plan, err = M.prepare(args, context)
  if not plan then return err end
  return M.commit(plan, context)
end
return M
