-- https://docs.github.com/en/repositories/releasing-projects-on-github/linking-to-releases
local http = require('agent.net.http_transport')
local allowed = {['github.com']=true, ['release-assets.githubusercontent.com']=true,
                 ['objects.githubusercontent.com']=true}
local redirect = {[301]=true, [302]=true, [303]=true, [307]=true, [308]=true}

return function(target, name, max)
    local suffix = name == 'lca' and '' or '.' .. name
    local host = 'github.com'
    local path = '/forkfork/lca/releases/latest/download/lca-' .. target .. suffix
    for _ = 1, 5 do
        local parts, size, status = {}, 0
        local response, err = http.request({
            host=host, path=path, method='GET', user_agent='lca-updater',
            limits={response_bytes=max + 128 * 1024, read_size=65536},
            on_headers=function(h) status = h.status end,
            on_body_chunk=function(chunk)
                if status ~= 200 then return false end
                size = size + #chunk
                assert(size <= max, 'release asset too large')
                parts[#parts+1] = chunk
            end,
        })
        if not response then error('release download failed: ' .. err.kind .. ': ' .. err.detail) end
        if status == 200 then return table.concat(parts) end
        if status == 404 then error('no published release asset for ' .. target) end
        assert(redirect[status], 'release download returned HTTP ' .. status)
        local location = response.headers.location or ''
        host, path = location:match('^https://([%w.-]+)(/[^%s%c#]*)$')
        assert(allowed[host], 'untrusted release redirect')
    end
    error('too many release redirects')
end
