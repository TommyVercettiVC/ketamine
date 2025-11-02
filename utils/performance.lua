--[[
    Ketamine Enhanced - Performance Monitoring and Optimization
    Provides memory management, performance tracking, and optimization utilities
]]--

local Performance = {}
Performance.__index = Performance

function Performance.new(logger)
    local self = setmetatable({}, Performance)
    self.logger = logger
    self.metrics = {
        memory = {},
        cpu = {},
        network = {},
        ui = {}
    }
    self.startTime = tick()
    self.lastGC = tick()
    self.gcThreshold = 50 * 1024 * 1024 -- 50MB
    
    return self
end

-- Memory Management
function Performance:getMemoryUsage()
    if gcinfo then
        return gcinfo() * 1024 -- Convert KB to bytes
    end
    return 0
end

function Performance:trackMemory(label)
    local usage = self:getMemoryUsage()
    table.insert(self.metrics.memory, {
        label = label,
        usage = usage,
        timestamp = tick()
    })
    
    -- Keep only last 100 measurements
    if #self.metrics.memory > 100 then
        table.remove(self.metrics.memory, 1)
    end
    
    return usage
end

function Performance:autoGC()
    local currentMemory = self:getMemoryUsage()
    local timeSinceLastGC = tick() - self.lastGC
    
    if currentMemory > self.gcThreshold or timeSinceLastGC > 30 then
        if collectgarbage then
            collectgarbage("collect")
            self.lastGC = tick()
            
            local newMemory = self:getMemoryUsage()
            local freed = currentMemory - newMemory
            
            if self.logger then
                self.logger:debug("Garbage collection completed", {
                    freed = freed,
                    before = currentMemory,
                    after = newMemory
                })
            end
            
            return freed
        end
    end
    
    return 0
end

-- CPU Performance Tracking
function Performance:startTimer(name)
    if not self.timers then
        self.timers = {}
    end
    self.timers[name] = tick()
end

function Performance:endTimer(name)
    if not self.timers or not self.timers[name] then
        return 0
    end
    
    local duration = tick() - self.timers[name]
    self.timers[name] = nil
    
    table.insert(self.metrics.cpu, {
        name = name,
        duration = duration,
        timestamp = tick()
    })
    
    -- Keep only last 100 measurements
    if #self.metrics.cpu > 100 then
        table.remove(self.metrics.cpu, 1)
    end
    
    return duration
end

function Performance:benchmark(name, func, iterations)
    iterations = iterations or 1
    local times = {}
    
    for i = 1, iterations do
        local startTime = tick()
        local success, result = pcall(func)
        local endTime = tick()
        
        if success then
            table.insert(times, endTime - startTime)
        else
            if self.logger then
                self.logger:error("Benchmark failed: " .. name, {error = result})
            end
            return nil
        end
    end
    
    -- Calculate statistics
    local total = 0
    local min = math.huge
    local max = 0
    
    for _, time in ipairs(times) do
        total = total + time
        min = math.min(min, time)
        max = math.max(max, time)
    end
    
    local avg = total / #times
    
    local stats = {
        name = name,
        iterations = iterations,
        average = avg,
        minimum = min,
        maximum = max,
        total = total
    }
    
    if self.logger then
        self.logger:info("Benchmark completed: " .. name, stats)
    end
    
    return stats
end

-- Network Performance
function Performance:trackNetworkRequest(url, method, size, duration)
    table.insert(self.metrics.network, {
        url = url,
        method = method or "GET",
        size = size or 0,
        duration = duration,
        timestamp = tick()
    })
    
    -- Keep only last 50 network requests
    if #self.metrics.network > 50 then
        table.remove(self.metrics.network, 1)
    end
end

-- UI Performance
function Performance:trackUIUpdate(component, duration)
    table.insert(self.metrics.ui, {
        component = component,
        duration = duration,
        timestamp = tick()
    })
    
    -- Keep only last 100 UI updates
    if #self.metrics.ui > 100 then
        table.remove(self.metrics.ui, 1)
    end
end

-- Optimization Utilities
function Performance:debounce(func, delay)
    local timer = nil
    return function(...)
        local args = {...}
        if timer then
            timer:Disconnect()
        end
        timer = task.wait(delay, function()
            func(unpack(args))
        end)
    end
end

function Performance:throttle(func, limit)
    local lastCall = 0
    return function(...)
        local now = tick()
        if now - lastCall >= limit then
            lastCall = now
            return func(...)
        end
    end
end

function Performance:memoize(func, maxSize)
    maxSize = maxSize or 100
    local cache = {}
    local keys = {}
    
    return function(...)
        local key = table.concat({...}, "|")
        
        if cache[key] then
            return cache[key]
        end
        
        local result = func(...)
        cache[key] = result
        table.insert(keys, key)
        
        -- Limit cache size
        if #keys > maxSize then
            local oldKey = table.remove(keys, 1)
            cache[oldKey] = nil
        end
        
        return result
    end
end

-- Object Pool for reducing garbage collection
function Performance:createObjectPool(createFunc, resetFunc, initialSize)
    initialSize = initialSize or 10
    local pool = {}
    local available = {}
    
    -- Pre-populate pool
    for i = 1, initialSize do
        local obj = createFunc()
        table.insert(pool, obj)
        table.insert(available, obj)
    end
    
    return {
        get = function()
            local obj = table.remove(available)
            if not obj then
                obj = createFunc()
                table.insert(pool, obj)
            end
            return obj
        end,
        
        release = function(obj)
            if resetFunc then
                resetFunc(obj)
            end
            table.insert(available, obj)
        end,
        
        size = function()
            return #pool
        end,
        
        available = function()
            return #available
        end
    }
end

-- Performance Report
function Performance:getReport()
    local report = {
        uptime = tick() - self.startTime,
        memory = {
            current = self:getMemoryUsage(),
            peak = 0,
            average = 0
        },
        cpu = {
            totalOperations = #self.metrics.cpu,
            averageDuration = 0,
            slowestOperation = nil
        },
        network = {
            totalRequests = #self.metrics.network,
            totalBytes = 0,
            averageLatency = 0
        },
        ui = {
            totalUpdates = #self.metrics.ui,
            averageUpdateTime = 0,
            slowestUpdate = nil
        }
    }
    
    -- Calculate memory stats
    if #self.metrics.memory > 0 then
        local total = 0
        for _, metric in ipairs(self.metrics.memory) do
            total = total + metric.usage
            report.memory.peak = math.max(report.memory.peak, metric.usage)
        end
        report.memory.average = total / #self.metrics.memory
    end
    
    -- Calculate CPU stats
    if #self.metrics.cpu > 0 then
        local total = 0
        local slowest = 0
        local slowestName = ""
        
        for _, metric in ipairs(self.metrics.cpu) do
            total = total + metric.duration
            if metric.duration > slowest then
                slowest = metric.duration
                slowestName = metric.name
            end
        end
        
        report.cpu.averageDuration = total / #self.metrics.cpu
        report.cpu.slowestOperation = {name = slowestName, duration = slowest}
    end
    
    -- Calculate network stats
    if #self.metrics.network > 0 then
        local totalBytes = 0
        local totalLatency = 0
        
        for _, metric in ipairs(self.metrics.network) do
            totalBytes = totalBytes + metric.size
            totalLatency = totalLatency + metric.duration
        end
        
        report.network.totalBytes = totalBytes
        report.network.averageLatency = totalLatency / #self.metrics.network
    end
    
    -- Calculate UI stats
    if #self.metrics.ui > 0 then
        local total = 0
        local slowest = 0
        local slowestComponent = ""
        
        for _, metric in ipairs(self.metrics.ui) do
            total = total + metric.duration
            if metric.duration > slowest then
                slowest = metric.duration
                slowestComponent = metric.component
            end
        end
        
        report.ui.averageUpdateTime = total / #self.metrics.ui
        report.ui.slowestUpdate = {component = slowestComponent, duration = slowest}
    end
    
    return report
end

function Performance:clearMetrics()
    self.metrics = {
        memory = {},
        cpu = {},
        network = {},
        ui = {}
    }
end

return Performance