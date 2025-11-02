--[[
    Ketamine Enhanced - Advanced Remote Spy Module
    Enhanced remote function and event monitoring with filtering, analysis, and replay capabilities
]]--

local RemoteSpy = {}
RemoteSpy.__index = RemoteSpy

function RemoteSpy.new(logger, settings, performance, security)
    local self = setmetatable({}, RemoteSpy)
    self.logger = logger
    self.settings = settings
    self.performance = performance
    self.security = security
    
    self.hooks = {}
    self.logs = {}
    self.filters = {}
    self.statistics = {
        totalCalls = 0,
        incomingCalls = 0,
        outgoingCalls = 0,
        bytesTransferred = 0,
        averageLatency = 0
    }
    
    self.isActive = false
    self.maxLogs = self.settings:get("remote_spy.max_logs") or 1000
    self.hookOutgoing = self.settings:get("remote_spy.hook_outgoing") or true
    self.hookIncoming = self.settings:get("remote_spy.hook_incoming") or true
    
    self:initialize()
    return self
end

function RemoteSpy:initialize()
    -- Check for required functions
    local env = getfenv()
    self.hasHookFunction = type(env.hookfunction) == "function"
    self.hasHookMetamethod = type(env.hookmetamethod) == "function"
    self.hasGetNamecallMethod = type(env.getnamecallmethod) == "function"
    
    if not (self.hasHookFunction and self.hasHookMetamethod and self.hasGetNamecallMethod) then
        self.logger:warn("RemoteSpy: Missing required hook functions", {
            hookfunction = self.hasHookFunction,
            hookmetamethod = self.hasHookMetamethod,
            getnamecallmethod = self.hasGetNamecallMethod
        })
        return false
    end
    
    self.logger:info("RemoteSpy initialized successfully")
    return true
end

function RemoteSpy:start()
    if self.isActive then
        self.logger:warn("RemoteSpy: Already active")
        return
    end
    
    self.performance:startTimer("RemoteSpy_Start")
    
    if self.hookIncoming then
        self:hookIncomingRemotes()
    end
    
    if self.hookOutgoing then
        self:hookOutgoingRemotes()
    end
    
    self.isActive = true
    local startTime = self.performance:endTimer("RemoteSpy_Start")
    
    self.logger:info("RemoteSpy started", {
        startTime = startTime,
        hookIncoming = self.hookIncoming,
        hookOutgoing = self.hookOutgoing
    })
end

function RemoteSpy:stop()
    if not self.isActive then
        return
    end
    
    -- Disconnect all hooks
    for _, hook in pairs(self.hooks) do
        if hook.disconnect then
            hook:disconnect()
        end
    end
    
    self.hooks = {}
    self.isActive = false
    
    self.logger:info("RemoteSpy stopped")
end

function RemoteSpy:hookIncomingRemotes()
    local env = getfenv()
    
    -- Hook RemoteEvent:FireServer
    if game:GetService("ReplicatedStorage"):FindFirstChild("RemoteEvent") then
        local originalFireServer = game:GetService("ReplicatedStorage").RemoteEvent.FireServer
        
        self.hooks.fireServer = env.hookfunction(originalFireServer, function(remote, ...)
            self:logRemoteCall("FireServer", remote, "outgoing", {...})
            return originalFireServer(remote, ...)
        end)
    end
    
    -- Hook RemoteFunction:InvokeServer
    if game:GetService("ReplicatedStorage"):FindFirstChild("RemoteFunction") then
        local originalInvokeServer = game:GetService("ReplicatedStorage").RemoteFunction.InvokeServer
        
        self.hooks.invokeServer = env.hookfunction(originalInvokeServer, function(remote, ...)
            local startTime = tick()
            local args = {...}
            
            self:logRemoteCall("InvokeServer", remote, "outgoing", args)
            
            local results = {originalInvokeServer(remote, ...)}
            local latency = tick() - startTime
            
            self:logRemoteCall("InvokeServer_Response", remote, "incoming", results, latency)
            
            return unpack(results)
        end)
    end
    
    -- Hook metamethod for broader coverage
    local originalNamecall
    originalNamecall = env.hookmetamethod(game, "__namecall", function(self, ...)
        local method = env.getnamecallmethod()
        local args = {...}
        
        if method == "FireServer" and self:IsA("RemoteEvent") then
            self:logRemoteCall("FireServer", self, "outgoing", args)
        elseif method == "InvokeServer" and self:IsA("RemoteFunction") then
            local startTime = tick()
            self:logRemoteCall("InvokeServer", self, "outgoing", args)
            
            local results = {originalNamecall(self, ...)}
            local latency = tick() - startTime
            
            self:logRemoteCall("InvokeServer_Response", self, "incoming", results, latency)
            
            return unpack(results)
        end
        
        return originalNamecall(self, ...)
    end)
    
    self.hooks.namecall = originalNamecall
end

function RemoteSpy:hookOutgoingRemotes()
    -- Hook client-side remote events
    local connections = {}
    
    -- Monitor all RemoteEvents for incoming calls
    local function hookRemoteEvent(remote)
        if remote:IsA("RemoteEvent") then
            local connection = remote.OnClientEvent:Connect(function(...)
                self:logRemoteCall("OnClientEvent", remote, "incoming", {...})
            end)
            table.insert(connections, connection)
        elseif remote:IsA("RemoteFunction") then
            local originalOnClientInvoke = remote.OnClientInvoke
            remote.OnClientInvoke = function(...)
                local args = {...}
                self:logRemoteCall("OnClientInvoke", remote, "incoming", args)
                
                if originalOnClientInvoke then
                    return originalOnClientInvoke(...)
                end
            end
        end
    end
    
    -- Hook existing remotes
    for _, remote in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        hookRemoteEvent(remote)
    end
    
    -- Hook new remotes
    local connection = game:GetService("ReplicatedStorage").DescendantAdded:Connect(hookRemoteEvent)
    table.insert(connections, connection)
    
    self.hooks.outgoingConnections = connections
end

function RemoteSpy:logRemoteCall(method, remote, direction, args, latency)
    if not self:shouldLog(remote, method, direction) then
        return
    end
    
    local logEntry = {
        id = #self.logs + 1,
        timestamp = tick(),
        time = os.date("%H:%M:%S"),
        method = method,
        remote = remote,
        remoteName = remote.Name,
        remotePath = remote:GetFullName(),
        direction = direction,
        args = self:processArguments(args),
        argCount = #args,
        latency = latency,
        size = self:calculateSize(args)
    }
    
    -- Add to logs
    table.insert(self.logs, logEntry)
    
    -- Trim logs if necessary
    if #self.logs > self.maxLogs then
        table.remove(self.logs, 1)
    end
    
    -- Update statistics
    self:updateStatistics(logEntry)
    
    -- Trigger callbacks
    if self.onLogCallback then
        pcall(self.onLogCallback, logEntry)
    end
    
    self.logger:debug("Remote call logged", {
        method = method,
        remote = remote.Name,
        direction = direction,
        argCount = #args
    })
end

function RemoteSpy:processArguments(args)
    local processed = {}
    local maxArgs = self.settings:get("remote_spy.max_args") or 20
    
    for i = 1, math.min(#args, maxArgs) do
        local arg = args[i]
        local argType = type(arg)
        
        if argType == "table" then
            processed[i] = self:serializeTable(arg, 3) -- Max depth 3
        elseif argType == "userdata" then
            processed[i] = {
                type = "userdata",
                className = arg.ClassName or "Unknown",
                name = arg.Name or "Unnamed",
                value = tostring(arg)
            }
        elseif argType == "function" then
            processed[i] = {
                type = "function",
                value = "function"
            }
        else
            processed[i] = {
                type = argType,
                value = arg
            }
        end
    end
    
    if #args > maxArgs then
        processed.truncated = #args - maxArgs
    end
    
    return processed
end

function RemoteSpy:serializeTable(tbl, maxDepth, currentDepth)
    currentDepth = currentDepth or 0
    if currentDepth >= maxDepth then
        return {type = "table", value = "..."}
    end
    
    local serialized = {type = "table", value = {}}
    local count = 0
    local maxEntries = 50
    
    for k, v in pairs(tbl) do
        if count >= maxEntries then
            serialized.value["..."] = "truncated"
            break
        end
        
        local key = tostring(k)
        local valueType = type(v)
        
        if valueType == "table" then
            serialized.value[key] = self:serializeTable(v, maxDepth, currentDepth + 1)
        elseif valueType == "userdata" then
            serialized.value[key] = {
                type = "userdata",
                className = v.ClassName or "Unknown",
                value = tostring(v)
            }
        elseif valueType == "function" then
            serialized.value[key] = {type = "function", value = "function"}
        else
            serialized.value[key] = {type = valueType, value = v}
        end
        
        count = count + 1
    end
    
    return serialized
end

function RemoteSpy:calculateSize(args)
    local size = 0
    
    for _, arg in ipairs(args) do
        local argType = type(arg)
        
        if argType == "string" then
            size = size + #arg
        elseif argType == "number" then
            size = size + 8 -- Approximate
        elseif argType == "boolean" then
            size = size + 1
        elseif argType == "table" then
            size = size + self:calculateTableSize(arg, 3)
        else
            size = size + 4 -- Approximate for other types
        end
    end
    
    return size
end

function RemoteSpy:calculateTableSize(tbl, maxDepth, currentDepth)
    currentDepth = currentDepth or 0
    if currentDepth >= maxDepth then
        return 4
    end
    
    local size = 0
    local count = 0
    
    for k, v in pairs(tbl) do
        if count >= 50 then break end -- Limit for performance
        
        size = size + #tostring(k)
        
        local valueType = type(v)
        if valueType == "string" then
            size = size + #v
        elseif valueType == "number" then
            size = size + 8
        elseif valueType == "table" then
            size = size + self:calculateTableSize(v, maxDepth, currentDepth + 1)
        else
            size = size + 4
        end
        
        count = count + 1
    end
    
    return size
end

function RemoteSpy:shouldLog(remote, method, direction)
    -- Check filters
    for _, filter in ipairs(self.filters) do
        if not filter.enabled then continue end
        
        if filter.type == "remote_name" and not string.find(remote.Name:lower(), filter.value:lower()) then
            return false
        elseif filter.type == "method" and method ~= filter.value then
            return false
        elseif filter.type == "direction" and direction ~= filter.value then
            return false
        end
    end
    
    return true
end

function RemoteSpy:updateStatistics(logEntry)
    self.statistics.totalCalls = self.statistics.totalCalls + 1
    
    if logEntry.direction == "incoming" then
        self.statistics.incomingCalls = self.statistics.incomingCalls + 1
    else
        self.statistics.outgoingCalls = self.statistics.outgoingCalls + 1
    end
    
    self.statistics.bytesTransferred = self.statistics.bytesTransferred + logEntry.size
    
    if logEntry.latency then
        local totalLatency = self.statistics.averageLatency * (self.statistics.totalCalls - 1)
        self.statistics.averageLatency = (totalLatency + logEntry.latency) / self.statistics.totalCalls
    end
end

-- Filter Management
function RemoteSpy:addFilter(filterType, value, enabled)
    enabled = enabled ~= false
    
    local filter = {
        id = #self.filters + 1,
        type = filterType,
        value = value,
        enabled = enabled
    }
    
    table.insert(self.filters, filter)
    return filter
end

function RemoteSpy:removeFilter(filterId)
    for i, filter in ipairs(self.filters) do
        if filter.id == filterId then
            table.remove(self.filters, i)
            return true
        end
    end
    return false
end

function RemoteSpy:toggleFilter(filterId)
    for _, filter in ipairs(self.filters) do
        if filter.id == filterId then
            filter.enabled = not filter.enabled
            return filter.enabled
        end
    end
    return false
end

-- Log Management
function RemoteSpy:getLogs(limit, direction, remoteName)
    local filteredLogs = {}
    local count = 0
    
    for i = #self.logs, 1, -1 do
        local log = self.logs[i]
        
        if direction and log.direction ~= direction then
            continue
        end
        
        if remoteName and not string.find(log.remoteName:lower(), remoteName:lower()) then
            continue
        end
        
        table.insert(filteredLogs, log)
        count = count + 1
        
        if limit and count >= limit then
            break
        end
    end
    
    return filteredLogs
end

function RemoteSpy:clearLogs()
    self.logs = {}
    self.statistics = {
        totalCalls = 0,
        incomingCalls = 0,
        outgoingCalls = 0,
        bytesTransferred = 0,
        averageLatency = 0
    }
end

function RemoteSpy:exportLogs(format)
    format = format or "json"
    
    if format == "json" then
        return game:GetService("HttpService"):JSONEncode(self.logs)
    elseif format == "csv" then
        local csv = "Timestamp,Method,Remote,Direction,ArgCount,Size,Latency\n"
        for _, log in ipairs(self.logs) do
            csv = csv .. string.format("%s,%s,%s,%s,%d,%d,%s\n",
                log.time,
                log.method,
                log.remoteName,
                log.direction,
                log.argCount,
                log.size,
                tostring(log.latency or "")
            )
        end
        return csv
    end
    
    return nil
end

-- Replay System
function RemoteSpy:replayCall(logId)
    local log = nil
    for _, l in ipairs(self.logs) do
        if l.id == logId then
            log = l
            break
        end
    end
    
    if not log then
        self.logger:error("RemoteSpy: Log not found for replay", {logId = logId})
        return false
    end
    
    if log.direction ~= "outgoing" then
        self.logger:error("RemoteSpy: Can only replay outgoing calls", {logId = logId})
        return false
    end
    
    local remote = log.remote
    if not remote or not remote.Parent then
        self.logger:error("RemoteSpy: Remote no longer exists", {logId = logId})
        return false
    end
    
    -- Reconstruct arguments
    local args = {}
    for i, processedArg in ipairs(log.args) do
        args[i] = self:reconstructArgument(processedArg)
    end
    
    -- Replay the call
    local success, result = pcall(function()
        if log.method == "FireServer" then
            remote:FireServer(unpack(args))
        elseif log.method == "InvokeServer" then
            return remote:InvokeServer(unpack(args))
        end
    end)
    
    if success then
        self.logger:info("RemoteSpy: Call replayed successfully", {logId = logId})
        return true, result
    else
        self.logger:error("RemoteSpy: Replay failed", {logId = logId, error = result})
        return false, result
    end
end

function RemoteSpy:reconstructArgument(processedArg)
    if processedArg.type == "table" then
        return self:reconstructTable(processedArg.value)
    elseif processedArg.type == "userdata" then
        -- Try to find the object by name/path
        return game:FindFirstChild(processedArg.name, true) or processedArg.value
    else
        return processedArg.value
    end
end

function RemoteSpy:reconstructTable(processedTable)
    local reconstructed = {}
    
    for k, v in pairs(processedTable) do
        if k ~= "..." then
            reconstructed[k] = self:reconstructArgument(v)
        end
    end
    
    return reconstructed
end

-- Statistics and Analysis
function RemoteSpy:getStatistics()
    return {
        totalCalls = self.statistics.totalCalls,
        incomingCalls = self.statistics.incomingCalls,
        outgoingCalls = self.statistics.outgoingCalls,
        bytesTransferred = self.statistics.bytesTransferred,
        averageLatency = self.statistics.averageLatency,
        activeFilters = #self.filters,
        currentLogs = #self.logs,
        isActive = self.isActive
    }
end

function RemoteSpy:getTopRemotes(limit)
    limit = limit or 10
    local remoteCounts = {}
    
    for _, log in ipairs(self.logs) do
        local name = log.remoteName
        remoteCounts[name] = (remoteCounts[name] or 0) + 1
    end
    
    local sorted = {}
    for name, count in pairs(remoteCounts) do
        table.insert(sorted, {name = name, count = count})
    end
    
    table.sort(sorted, function(a, b) return a.count > b.count end)
    
    local result = {}
    for i = 1, math.min(limit, #sorted) do
        table.insert(result, sorted[i])
    end
    
    return result
end

-- Callbacks
function RemoteSpy:onLog(callback)
    self.onLogCallback = callback
end

return RemoteSpy