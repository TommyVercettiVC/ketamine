# Ketamine Enhanced API Documentation

## Overview

Ketamine Enhanced provides a comprehensive API for interacting with all spy modules and core functionality. This document covers the public API methods and events.

## Core API

### KetamineAPI

The main API object provides control over the entire application.

```lua
local ketamine = loadstring(game:HttpGet("path/to/ketamine-enhanced.lua"))()
```

#### Methods

##### `start()`
Initializes and starts Ketamine Enhanced.

```lua
local instance = KetamineAPI.start()
```

**Returns:** KetamineEnhanced instance or throws error

##### `stop()`
Stops and cleans up Ketamine Enhanced.

```lua
KetamineAPI.stop()
```

##### `toggle()`
Toggles the visibility of the main window.

```lua
KetamineAPI.toggle()
```

##### `getInstance()`
Gets the current running instance.

```lua
local instance = KetamineAPI.getInstance()
```

**Returns:** KetamineEnhanced instance or nil

## Settings API

### Settings Class

Manages application configuration with validation and callbacks.

```lua
local settings = instance.settings
```

#### Methods

##### `get(path)`
Gets a setting value by path.

```lua
local theme = settings:get("theme")
local maxLogs = settings:get("remote_spy.max_logs")
```

**Parameters:**
- `path` (string): Dot-separated path to setting

**Returns:** Setting value or nil

##### `set(path, value)`
Sets a setting value with validation.

```lua
settings:set("theme", "dark")
settings:set("remote_spy.max_logs", 500)
```

**Parameters:**
- `path` (string): Dot-separated path to setting
- `value` (any): New value

**Throws:** Error if validation fails

##### `onChange(path, callback)`
Registers a callback for setting changes.

```lua
settings:onChange("theme", function(newValue, oldValue, path)
    print("Theme changed to:", newValue)
end)
```

**Parameters:**
- `path` (string): Setting path to watch
- `callback` (function): Callback function

##### `reset()`
Resets all settings to defaults.

```lua
settings:reset()
```

##### `export()`
Exports current settings as a table.

```lua
local config = settings:export()
```

**Returns:** Table with all settings

##### `import(config)`
Imports settings from a table.

```lua
settings:import(savedConfig)
```

**Parameters:**
- `config` (table): Settings configuration

## Remote Spy API

### RemoteSpy Class

Monitors and analyzes remote function calls.

```lua
local remoteSpy = instance.remoteSpy
```

#### Methods

##### `start()`
Starts remote monitoring.

```lua
remoteSpy:start()
```

##### `stop()`
Stops remote monitoring.

```lua
remoteSpy:stop()
```

##### `getLogs(limit, direction, remoteName)`
Gets filtered logs.

```lua
local logs = remoteSpy:getLogs(50, "outgoing", "RemoteEvent")
```

**Parameters:**
- `limit` (number, optional): Maximum number of logs
- `direction` (string, optional): "incoming" or "outgoing"
- `remoteName` (string, optional): Filter by remote name

**Returns:** Array of log entries

##### `clearLogs()`
Clears all logs.

```lua
remoteSpy:clearLogs()
```

##### `addFilter(filterType, value, enabled)`
Adds a log filter.

```lua
local filter = remoteSpy:addFilter("remote_name", "PlayerData", true)
```

**Parameters:**
- `filterType` (string): "remote_name", "method", or "direction"
- `value` (string): Filter value
- `enabled` (boolean, optional): Whether filter is enabled (default: true)

**Returns:** Filter object

##### `removeFilter(filterId)`
Removes a filter by ID.

```lua
local success = remoteSpy:removeFilter(filter.id)
```

**Parameters:**
- `filterId` (number): Filter ID

**Returns:** Boolean success

##### `replayCall(logId)`
Replays a logged remote call.

```lua
local success, result = remoteSpy:replayCall(123)
```

**Parameters:**
- `logId` (number): Log entry ID

**Returns:** Success boolean and result/error

##### `exportLogs(format)`
Exports logs in specified format.

```lua
local jsonLogs = remoteSpy:exportLogs("json")
local csvLogs = remoteSpy:exportLogs("csv")
```

**Parameters:**
- `format` (string): "json" or "csv"

**Returns:** Formatted string

##### `getStatistics()`
Gets remote spy statistics.

```lua
local stats = remoteSpy:getStatistics()
```

**Returns:** Statistics object

##### `onLog(callback)`
Sets callback for new log entries.

```lua
remoteSpy:onLog(function(logEntry)
    print("New remote call:", logEntry.remoteName)
end)
```

**Parameters:**
- `callback` (function): Log callback function

#### Log Entry Structure

```lua
{
    id = 123,
    timestamp = 1234567890.123,
    time = "14:30:25",
    method = "FireServer",
    remote = RemoteEventObject,
    remoteName = "PlayerData",
    remotePath = "ReplicatedStorage.Remotes.PlayerData",
    direction = "outgoing",
    args = {processedArguments},
    argCount = 3,
    latency = 0.045, -- seconds (for InvokeServer only)
    size = 256 -- bytes
}
```

## Script Scanner API

### ScriptScanner Class

Scans and analyzes scripts with pattern matching.

```lua
local scriptScanner = instance.scriptScanner
```

#### Methods

##### `startScan(options)`
Starts a script scan.

```lua
local success = scriptScanner:startScan({
    includeCore = false,
    maxDepth = 5,
    autoDecompile = true
})
```

**Parameters:**
- `options` (table, optional): Scan configuration

**Returns:** Boolean success

##### `stopScan()`
Stops the current scan.

```lua
local wasStopped = scriptScanner:stopScan()
```

**Returns:** Boolean indicating if scan was stopped

##### `getProgress()`
Gets current scan progress.

```lua
local progress = scriptScanner:getProgress()
-- {isScanning = true, progress = 0.5, totalScripts = 100, resultsFound = 25}
```

**Returns:** Progress object

##### `getResults(filter)`
Gets scan results with optional filtering.

```lua
local results = scriptScanner:getResults({
    minSecurityScore = 10,
    category = "Network",
    scriptName = "LocalScript"
})
```

**Parameters:**
- `filter` (table, optional): Filter criteria

**Returns:** Array of scan results

##### `clearResults()`
Clears all scan results.

```lua
scriptScanner:clearResults()
```

##### `addPattern(name, pattern, category, severity, description)`
Adds a custom scan pattern.

```lua
local pattern = scriptScanner:addPattern(
    "Custom Pattern",
    "suspicious_function",
    "Custom",
    "High",
    "Detects suspicious function calls"
)
```

**Parameters:**
- `name` (string): Pattern name
- `pattern` (string): Lua pattern or regex
- `category` (string): Pattern category
- `severity` (string): "Low", "Medium", "High", or "Critical"
- `description` (string): Pattern description

**Returns:** Pattern object

##### `removePattern(name)`
Removes a pattern by name.

```lua
local success = scriptScanner:removePattern("Custom Pattern")
```

**Parameters:**
- `name` (string): Pattern name

**Returns:** Boolean success

##### `exportResults(format)`
Exports results in specified format.

```lua
local jsonResults = scriptScanner:exportResults("json")
local csvResults = scriptScanner:exportResults("csv")
local report = scriptScanner:exportResults("report")
```

**Parameters:**
- `format` (string): "json", "csv", or "report"

**Returns:** Formatted string

##### `searchInScripts(searchTerm, options)`
Searches for text in scanned scripts.

```lua
local results = scriptScanner:searchInScripts("FireServer", {
    caseSensitive = false,
    useRegex = false,
    includeSource = true,
    includeBytecode = false
})
```

**Parameters:**
- `searchTerm` (string): Text to search for
- `options` (table, optional): Search options

**Returns:** Array of search results

##### `onScanCompleteCallback(callback)`
Sets callback for scan completion.

```lua
scriptScanner:onScanCompleteCallback(function(results, totalScripts)
    print("Scan complete:", #results, "results from", totalScripts, "scripts")
end)
```

**Parameters:**
- `callback` (function): Completion callback

#### Scan Result Structure

```lua
{
    script = ScriptObject,
    name = "LocalScript",
    className = "LocalScript",
    path = "StarterPlayer.StarterPlayerScripts.LocalScript",
    parent = "StarterPlayerScripts",
    matches = {
        ["Pattern Name"] = {
            {
                pattern = "Pattern Name",
                category = "Network",
                severity = "High",
                description = "Pattern description",
                position = 123,
                text = "matched text",
                context = {
                    before = "code before",
                    match = "matched text",
                    after = "code after",
                    line = 15
                }
            }
        }
    },
    bytecode = "script bytecode",
    source = "decompiled source",
    size = 1024,
    complexity = 45,
    security_score = 23
}
```

## Logger API

### Logger Class

Provides structured logging with levels and filtering.

```lua
local logger = instance.logger
```

#### Methods

##### `debug(message, data)`
Logs a debug message.

```lua
logger:debug("Debug info", {value = 123})
```

##### `info(message, data)`
Logs an info message.

```lua
logger:info("Operation completed", {duration = "1.5s"})
```

##### `warn(message, data)`
Logs a warning message.

```lua
logger:warn("Deprecated function used", {function = "oldFunction"})
```

##### `error(message, data)`
Logs an error message.

```lua
logger:error("Operation failed", {error = "Network timeout"})
```

##### `fatal(message, data)`
Logs a fatal error message.

```lua
logger:fatal("Critical system failure", {component = "RemoteSpy"})
```

##### `setLevel(level)`
Sets the minimum log level.

```lua
logger:setLevel("DEBUG") -- or "INFO", "WARN", "ERROR", "FATAL"
```

##### `getLogs(level, limit)`
Gets filtered log entries.

```lua
local errorLogs = logger:getLogs(logger.levels.ERROR, 50)
```

##### `clear()`
Clears all log entries.

```lua
logger:clear()
```

##### `benchmark(name, func, ...)`
Benchmarks a function execution.

```lua
local result = logger:benchmark("Database Query", function()
    return database:query("SELECT * FROM users")
end)
```

## Performance API

### Performance Class

Monitors and optimizes application performance.

```lua
local performance = instance.performance
```

#### Methods

##### `getMemoryUsage()`
Gets current memory usage in bytes.

```lua
local memory = performance:getMemoryUsage()
```

##### `trackMemory(label)`
Tracks memory usage with a label.

```lua
local usage = performance:trackMemory("After scan")
```

##### `autoGC()`
Performs automatic garbage collection if needed.

```lua
local freedBytes = performance:autoGC()
```

##### `benchmark(name, func, iterations)`
Benchmarks function performance.

```lua
local stats = performance:benchmark("Sort Algorithm", sortFunction, 100)
```

##### `getReport()`
Gets comprehensive performance report.

```lua
local report = performance:getReport()
```

## Security API

### Security Class

Provides anti-detection and stealth capabilities.

```lua
local security = instance.security
```

#### Methods

##### `enableStealthMode()`
Enables all stealth features.

```lua
security:enableStealthMode()
```

##### `disableStealthMode()`
Disables stealth features.

```lua
security:disableStealthMode()
```

##### `getStatus()`
Gets security status information.

```lua
local status = security:getStatus()
```

##### `checkIntegrity()`
Checks system integrity.

```lua
local isIntact = security:checkIntegrity()
```

## Theme API

### Theme Class

Manages UI themes and styling.

```lua
local theme = instance.theme
```

#### Methods

##### `setTheme(themeName)`
Changes the current theme.

```lua
theme:setTheme("dark") -- or "light", "neon"
```

##### `getColor(colorName)`
Gets a theme color.

```lua
local primaryColor = theme:getColor("primary")
```

##### `createCustomTheme(name, themeData)`
Creates a custom theme.

```lua
theme:createCustomTheme("custom", {
    name = "Custom Theme",
    colors = {
        primary = Color3.fromRGB(50, 50, 60),
        -- ... other colors
    }
})
```

## Events

### Global Events

Ketamine Enhanced emits various events that can be listened to:

```lua
-- Remote spy events
instance.remoteSpy:onLog(function(logEntry) end)

-- Script scanner events
instance.scriptScanner:onScanCompleteCallback(function(results, total) end)

-- Settings events
instance.settings:onChange("*", function(newValue, oldValue, path) end)

-- Theme events
instance.theme:onThemeChange(function(newTheme, oldTheme) end)
```

## Error Handling

All API methods use proper error handling. Wrap calls in pcall for safety:

```lua
local success, result = pcall(function()
    return remoteSpy:replayCall(123)
end)

if success then
    print("Replay successful:", result)
else
    warn("Replay failed:", result)
end
```

## Best Practices

1. **Always check for module availability** before using features
2. **Use callbacks** for real-time updates instead of polling
3. **Implement proper error handling** with pcall/xpcall
4. **Clean up resources** when done (remove callbacks, clear logs)
5. **Use appropriate log levels** to avoid spam
6. **Monitor performance** when processing large datasets

## Examples

### Basic Remote Monitoring

```lua
local ketamine = KetamineAPI.start()

-- Start monitoring
ketamine.remoteSpy:start()

-- Add filter for specific remote
ketamine.remoteSpy:addFilter("remote_name", "PlayerData", true)

-- Log new calls
ketamine.remoteSpy:onLog(function(log)
    print(string.format("[%s] %s -> %s", 
        log.time, 
        log.direction:upper(), 
        log.remoteName
    ))
end)
```

### Script Security Analysis

```lua
local ketamine = KetamineAPI.start()

-- Start scan with options
ketamine.scriptScanner:startScan({
    includeCore = false,
    autoDecompile = true
})

-- Handle completion
ketamine.scriptScanner:onScanCompleteCallback(function(results)
    -- Find high-risk scripts
    local highRisk = ketamine.scriptScanner:getResults({
        minSecurityScore = 20
    })
    
    print("Found", #highRisk, "high-risk scripts")
    
    for _, result in ipairs(highRisk) do
        print("- " .. result.name .. " (Score: " .. result.security_score .. ")")
    end
end)
```

### Custom Theme Creation

```lua
local ketamine = KetamineAPI.start()

-- Create custom theme
ketamine.theme:createCustomTheme("purple", {
    name = "Purple Theme",
    colors = {
        primary = Color3.fromRGB(60, 40, 80),
        accent = Color3.fromRGB(150, 100, 200),
        text = Color3.fromRGB(255, 255, 255)
    }
})

-- Apply theme
ketamine.theme:setTheme("purple")
```