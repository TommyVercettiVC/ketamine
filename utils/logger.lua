--[[
    Ketamine Enhanced - Advanced Logging System
    Provides structured logging with levels, formatting, and performance monitoring
]]--

local Logger = {}
Logger.__index = Logger

local LOG_LEVELS = {
    DEBUG = 1,
    INFO = 2,
    WARN = 3,
    ERROR = 4,
    FATAL = 5
}

local LEVEL_NAMES = {
    [1] = "DEBUG",
    [2] = "INFO",
    [3] = "WARN",
    [4] = "ERROR",
    [5] = "FATAL"
}

local LEVEL_COLORS = {
    [1] = Color3.fromRGB(150, 150, 150), -- Gray
    [2] = Color3.fromRGB(100, 200, 255), -- Blue
    [3] = Color3.fromRGB(255, 200, 100), -- Orange
    [4] = Color3.fromRGB(255, 100, 100), -- Red
    [5] = Color3.fromRGB(255, 50, 50)    -- Dark Red
}

function Logger.new(name, settings)
    local self = setmetatable({}, Logger)
    self.name = name or "Ketamine"
    self.settings = settings
    self.logs = {}
    self.maxLogs = 1000
    self.startTime = tick()
    self.logCount = 0
    
    return self
end

function Logger:setLevel(level)
    if type(level) == "string" then
        self.level = LOG_LEVELS[level:upper()] or LOG_LEVELS.INFO
    else
        self.level = level or LOG_LEVELS.INFO
    end
end

function Logger:log(level, message, data)
    if level < (self.level or LOG_LEVELS.INFO) then
        return
    end
    
    local timestamp = tick() - self.startTime
    local logEntry = {
        level = level,
        levelName = LEVEL_NAMES[level],
        message = tostring(message),
        data = data,
        timestamp = timestamp,
        time = os.date("%H:%M:%S"),
        source = self.name
    }
    
    -- Add to logs array
    table.insert(self.logs, logEntry)
    self.logCount = self.logCount + 1
    
    -- Trim logs if too many
    if #self.logs > self.maxLogs then
        table.remove(self.logs, 1)
    end
    
    -- Output to console if available
    self:outputToConsole(logEntry)
    
    -- Trigger callbacks if any
    if self.onLog then
        pcall(self.onLog, logEntry)
    end
    
    return logEntry
end

function Logger:debug(message, data)
    return self:log(LOG_LEVELS.DEBUG, message, data)
end

function Logger:info(message, data)
    return self:log(LOG_LEVELS.INFO, message, data)
end

function Logger:warn(message, data)
    return self:log(LOG_LEVELS.WARN, message, data)
end

function Logger:error(message, data)
    return self:log(LOG_LEVELS.ERROR, message, data)
end

function Logger:fatal(message, data)
    return self:log(LOG_LEVELS.FATAL, message, data)
end

function Logger:outputToConsole(logEntry)
    local output = string.format("[%s] [%s] %s: %s",
        logEntry.time,
        logEntry.levelName,
        logEntry.source,
        logEntry.message
    )
    
    if logEntry.data then
        output = output .. " | Data: " .. self:serialize(logEntry.data)
    end
    
    -- Use appropriate output method based on level
    if logEntry.level >= LOG_LEVELS.ERROR then
        if warn then warn(output) end
    else
        if print then print(output) end
    end
end

function Logger:serialize(data, depth)
    depth = depth or 0
    if depth > 3 then return "..." end
    
    local dataType = type(data)
    
    if dataType == "table" then
        local parts = {}
        for k, v in pairs(data) do
            local key = type(k) == "string" and k or "[" .. tostring(k) .. "]"
            local value = self:serialize(v, depth + 1)
            table.insert(parts, key .. "=" .. value)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    elseif dataType == "string" then
        return '"' .. data .. '"'
    elseif dataType == "function" then
        return "function"
    elseif dataType == "userdata" then
        return tostring(data)
    else
        return tostring(data)
    end
end

function Logger:benchmark(name, func, ...)
    local startTime = tick()
    local results = {pcall(func, ...)}
    local endTime = tick()
    local duration = (endTime - startTime) * 1000 -- Convert to milliseconds
    
    if results[1] then
        self:debug("Benchmark: " .. name .. " completed", {
            duration = duration .. "ms",
            success = true
        })
        return unpack(results, 2)
    else
        self:error("Benchmark: " .. name .. " failed", {
            duration = duration .. "ms",
            error = results[2]
        })
        error(results[2])
    end
end

function Logger:profile(name)
    local startTime = tick()
    return function()
        local duration = (tick() - startTime) * 1000
        self:debug("Profile: " .. name, {duration = duration .. "ms"})
        return duration
    end
end

function Logger:getLogs(level, limit)
    local filteredLogs = {}
    local count = 0
    
    for i = #self.logs, 1, -1 do
        local log = self.logs[i]
        if not level or log.level >= level then
            table.insert(filteredLogs, log)
            count = count + 1
            if limit and count >= limit then
                break
            end
        end
    end
    
    return filteredLogs
end

function Logger:clear()
    self.logs = {}
    self.logCount = 0
end

function Logger:getStats()
    local stats = {
        totalLogs = self.logCount,
        currentLogs = #self.logs,
        uptime = tick() - self.startTime,
        levels = {}
    }
    
    for _, log in ipairs(self.logs) do
        local levelName = log.levelName
        stats.levels[levelName] = (stats.levels[levelName] or 0) + 1
    end
    
    return stats
end

function Logger:onLogCallback(callback)
    self.onLog = callback
end

-- Create global logger instance
local globalLogger = Logger.new("Global")
globalLogger:setLevel("INFO")

-- Export both class and global instance
return {
    Logger = Logger,
    global = globalLogger,
    levels = LOG_LEVELS
}