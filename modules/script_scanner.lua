--[[
    Ketamine Enhanced - Advanced Script Scanner Module
    Enhanced script discovery, analysis, and decompilation with pattern matching and security scanning
]]--

local ScriptScanner = {}
ScriptScanner.__index = ScriptScanner

function ScriptScanner.new(logger, settings, performance, security)
    local self = setmetatable({}, ScriptScanner)
    self.logger = logger
    self.settings = settings
    self.performance = performance
    self.security = security
    
    self.scripts = {}
    self.scanResults = {}
    self.patterns = {}
    self.decompileCache = {}
    self.scanHistory = {}
    
    self.isScanning = false
    self.scanProgress = 0
    self.totalScripts = 0
    
    self:initialize()
    return self
end

function ScriptScanner:initialize()
    -- Check for required functions
    local env = getfenv()
    self.hasGetScripts = type(env.getscripts) == "function"
    self.hasGetScriptBytecode = type(env.getscriptbytecode) == "function"
    self.hasDecompile = type(env.decompile) == "function"
    
    -- Load default patterns
    self:loadDefaultPatterns()
    
    self.logger:info("ScriptScanner initialized", {
        hasGetScripts = self.hasGetScripts,
        hasGetScriptBytecode = self.hasGetScriptBytecode,
        hasDecompile = self.hasDecompile,
        defaultPatterns = #self.patterns
    })
end

function ScriptScanner:loadDefaultPatterns()
    self.patterns = {
        -- Security patterns
        {
            name = "Remote Calls",
            pattern = "FireServer|InvokeServer|OnServerEvent|OnServerInvoke",
            category = "Network",
            severity = "Medium",
            description = "Remote function/event calls"
        },
        {
            name = "HTTP Requests",
            pattern = "HttpService|request|http_request|syn%.request",
            category = "Network",
            severity = "High",
            description = "HTTP requests and web communication"
        },
        {
            name = "File Operations",
            pattern = "readfile|writefile|makefolder|delfolder|delfile",
            category = "FileSystem",
            severity = "High",
            description = "File system operations"
        },
        {
            name = "Hook Functions",
            pattern = "hookfunction|hookmetamethod|getnamecallmethod",
            category = "Hooks",
            severity = "Critical",
            description = "Function hooking and interception"
        },
        {
            name = "Environment Access",
            pattern = "getfenv|setfenv|getgenv|getrenv",
            category = "Environment",
            severity = "Medium",
            description = "Environment manipulation"
        },
        {
            name = "Debug Functions",
            pattern = "debug%.getinfo|debug%.traceback|debug%.getlocal",
            category = "Debug",
            severity = "Medium",
            description = "Debug library usage"
        },
        {
            name = "Obfuscation",
            pattern = "loadstring|getfenv%(%)%[|%[%[.*%]%]",
            category = "Obfuscation",
            severity = "High",
            description = "Code obfuscation techniques"
        },
        {
            name = "Anti-Detection",
            pattern = "getgc|getscripts|gethiddenproperty|sethiddenproperty",
            category = "AntiDetection",
            severity = "Critical",
            description = "Anti-detection and stealth techniques"
        },
        {
            name = "Memory Manipulation",
            pattern = "readmem|writemem|getrawmetatable|setrawmetatable",
            category = "Memory",
            severity = "Critical",
            description = "Memory manipulation functions"
        },
        {
            name = "Suspicious Strings",
            pattern = "exploit|hack|cheat|bypass|admin|god",
            category = "Suspicious",
            severity = "Medium",
            description = "Potentially suspicious keywords"
        }
    }
end

function ScriptScanner:startScan(options)
    if self.isScanning then
        self.logger:warn("ScriptScanner: Scan already in progress")
        return false
    end
    
    options = options or {}
    local includeCore = options.includeCore or self.settings:get("script_scanner.include_core_scripts") or false
    local maxDepth = options.maxDepth or self.settings:get("script_scanner.scan_depth") or 5
    local autoDecompile = options.autoDecompile or self.settings:get("script_scanner.auto_decompile") or false
    
    self.isScanning = true
    self.scanProgress = 0
    self.scanResults = {}
    
    self.logger:info("ScriptScanner: Starting scan", {
        includeCore = includeCore,
        maxDepth = maxDepth,
        autoDecompile = autoDecompile
    })
    
    task.spawn(function()
        self.performance:startTimer("ScriptScanner_FullScan")
        
        -- Discover scripts
        local scripts = self:discoverScripts(includeCore, maxDepth)
        self.totalScripts = #scripts
        
        self.logger:info("ScriptScanner: Found scripts", {count = self.totalScripts})
        
        -- Scan each script
        for i, script in ipairs(scripts) do
            if not self.isScanning then break end -- Check if scan was cancelled
            
            self.scanProgress = (i - 1) / self.totalScripts
            self:scanScript(script, autoDecompile)
            
            -- Yield periodically to prevent freezing
            if i % 10 == 0 then
                task.wait()
            end
        end
        
        self.scanProgress = 1
        self.isScanning = false
        
        local scanTime = self.performance:endTimer("ScriptScanner_FullScan")
        
        -- Store scan history
        table.insert(self.scanHistory, {
            timestamp = tick(),
            time = os.date("%H:%M:%S %d/%m/%Y"),
            scriptsFound = self.totalScripts,
            resultsFound = #self.scanResults,
            scanTime = scanTime,
            options = options
        })
        
        self.logger:info("ScriptScanner: Scan completed", {
            scriptsScanned = self.totalScripts,
            resultsFound = #self.scanResults,
            scanTime = scanTime
        })
        
        -- Trigger callback
        if self.onScanComplete then
            pcall(self.onScanComplete, self.scanResults, self.totalScripts)
        end
    end)
    
    return true
end

function ScriptScanner:discoverScripts(includeCore, maxDepth)
    local scripts = {}
    local visited = {}
    
    -- Use getscripts if available
    if self.hasGetScripts then
        local allScripts = getscripts()
        for _, script in ipairs(allScripts) do
            if self:shouldIncludeScript(script, includeCore) then
                table.insert(scripts, script)
            end
        end
    else
        -- Fallback to manual discovery
        self:discoverScriptsRecursive(game, scripts, visited, 0, maxDepth, includeCore)
    end
    
    return scripts
end

function ScriptScanner:discoverScriptsRecursive(parent, scripts, visited, depth, maxDepth, includeCore)
    if depth > maxDepth or visited[parent] then
        return
    end
    
    visited[parent] = true
    
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("LuaSourceContainer") then
            if self:shouldIncludeScript(child, includeCore) then
                table.insert(scripts, child)
            end
        elseif child:IsA("Instance") then
            self:discoverScriptsRecursive(child, scripts, visited, depth + 1, maxDepth, includeCore)
        end
    end
end

function ScriptScanner:shouldIncludeScript(script, includeCore)
    if not script or not script.Parent then
        return false
    end
    
    -- Check if it's a core script
    local isCore = script:IsDescendantOf(game:GetService("CoreGui")) or
                   script:IsDescendantOf(game:GetService("CorePackages")) or
                   script.Name:find("CoreScript")
    
    if isCore and not includeCore then
        return false
    end
    
    return true
end

function ScriptScanner:scanScript(script, autoDecompile)
    local scanResult = {
        script = script,
        name = script.Name,
        className = script.ClassName,
        path = script:GetFullName(),
        parent = script.Parent and script.Parent.Name or "None",
        matches = {},
        bytecode = nil,
        source = nil,
        size = 0,
        complexity = 0,
        security_score = 0
    }
    
    -- Get bytecode if available
    if self.hasGetScriptBytecode then
        local success, bytecode = pcall(getscriptbytecode, script)
        if success and bytecode then
            scanResult.bytecode = bytecode
            scanResult.size = #bytecode
        end
    end
    
    -- Decompile if requested and available
    if autoDecompile and self.hasDecompile then
        scanResult.source = self:decompileScript(script)
    end
    
    -- Scan for patterns
    local searchText = scanResult.source or scanResult.bytecode or ""
    if searchText and #searchText > 0 then
        self:scanForPatterns(scanResult, searchText)
        scanResult.complexity = self:calculateComplexity(searchText)
        scanResult.security_score = self:calculateSecurityScore(scanResult.matches)
    end
    
    -- Add to results if matches found or if including all scripts
    if #scanResult.matches > 0 or self.settings:get("script_scanner.include_all") then
        table.insert(self.scanResults, scanResult)
    end
end

function ScriptScanner:scanForPatterns(scanResult, text)
    for _, pattern in ipairs(self.patterns) do
        local matches = {}
        local startPos = 1
        
        while true do
            local matchStart, matchEnd = string.find(text, pattern.pattern, startPos)
            if not matchStart then break end
            
            local match = {
                pattern = pattern.name,
                category = pattern.category,
                severity = pattern.severity,
                description = pattern.description,
                position = matchStart,
                text = string.sub(text, matchStart, matchEnd),
                context = self:getContext(text, matchStart, matchEnd)
            }
            
            table.insert(matches, match)
            startPos = matchEnd + 1
            
            -- Limit matches per pattern to prevent spam
            if #matches >= 50 then
                match.truncated = true
                break
            end
        end
        
        if #matches > 0 then
            scanResult.matches[pattern.name] = matches
        end
    end
end

function ScriptScanner:getContext(text, matchStart, matchEnd, contextSize)
    contextSize = contextSize or 50
    
    local contextStart = math.max(1, matchStart - contextSize)
    local contextEnd = math.min(#text, matchEnd + contextSize)
    
    local before = string.sub(text, contextStart, matchStart - 1)
    local match = string.sub(text, matchStart, matchEnd)
    local after = string.sub(text, matchEnd + 1, contextEnd)
    
    return {
        before = before,
        match = match,
        after = after,
        line = self:getLineNumber(text, matchStart)
    }
end

function ScriptScanner:getLineNumber(text, position)
    local line = 1
    for i = 1, position - 1 do
        if string.sub(text, i, i) == "\n" then
            line = line + 1
        end
    end
    return line
end

function ScriptScanner:calculateComplexity(text)
    local complexity = 0
    
    -- Count various complexity indicators
    local patterns = {
        {"function", 2},
        {"if", 1},
        {"for", 2},
        {"while", 2},
        {"repeat", 2},
        {"local", 1},
        {"%b()", 1}, -- Parentheses pairs
        {"%b{}", 1}, -- Brace pairs
        {"%b[]", 1}  -- Bracket pairs
    }
    
    for _, pattern in ipairs(patterns) do
        local count = 0
        local pos = 1
        while true do
            local found = string.find(text, pattern[1], pos)
            if not found then break end
            count = count + 1
            pos = found + 1
        end
        complexity = complexity + (count * pattern[2])
    end
    
    -- Normalize by text length
    if #text > 0 then
        complexity = complexity / (#text / 1000) -- Per 1000 characters
    end
    
    return math.floor(complexity)
end

function ScriptScanner:calculateSecurityScore(matches)
    local score = 0
    local severityWeights = {
        Low = 1,
        Medium = 3,
        High = 7,
        Critical = 15
    }
    
    for patternName, patternMatches in pairs(matches) do
        for _, match in ipairs(patternMatches) do
            score = score + (severityWeights[match.severity] or 1)
        end
    end
    
    return score
end

function ScriptScanner:decompileScript(script)
    if not self.hasDecompile then
        return nil
    end
    
    -- Check cache first
    local cacheKey = tostring(script)
    if self.decompileCache[cacheKey] then
        return self.decompileCache[cacheKey]
    end
    
    local success, source = pcall(decompile, script)
    if success and source then
        -- Cache the result
        self.decompileCache[cacheKey] = source
        
        -- Limit cache size
        if #self.decompileCache > 100 then
            local oldestKey = next(self.decompileCache)
            self.decompileCache[oldestKey] = nil
        end
        
        return source
    end
    
    return nil
end

function ScriptScanner:stopScan()
    if self.isScanning then
        self.isScanning = false
        self.logger:info("ScriptScanner: Scan cancelled")
        return true
    end
    return false
end

function ScriptScanner:getProgress()
    return {
        isScanning = self.isScanning,
        progress = self.scanProgress,
        totalScripts = self.totalScripts,
        resultsFound = #self.scanResults
    }
end

-- Pattern Management
function ScriptScanner:addPattern(name, pattern, category, severity, description)
    local newPattern = {
        name = name,
        pattern = pattern,
        category = category or "Custom",
        severity = severity or "Medium",
        description = description or "Custom pattern"
    }
    
    table.insert(self.patterns, newPattern)
    self.logger:info("ScriptScanner: Pattern added", {name = name})
    
    return newPattern
end

function ScriptScanner:removePattern(name)
    for i, pattern in ipairs(self.patterns) do
        if pattern.name == name then
            table.remove(self.patterns, i)
            self.logger:info("ScriptScanner: Pattern removed", {name = name})
            return true
        end
    end
    return false
end

function ScriptScanner:getPatterns()
    return self.patterns
end

-- Results Management
function ScriptScanner:getResults(filter)
    if not filter then
        return self.scanResults
    end
    
    local filtered = {}
    for _, result in ipairs(self.scanResults) do
        local include = true
        
        if filter.minSecurityScore and result.security_score < filter.minSecurityScore then
            include = false
        end
        
        if filter.category then
            local hasCategory = false
            for _, matches in pairs(result.matches) do
                for _, match in ipairs(matches) do
                    if match.category == filter.category then
                        hasCategory = true
                        break
                    end
                end
                if hasCategory then break end
            end
            if not hasCategory then include = false end
        end
        
        if filter.scriptName and not string.find(result.name:lower(), filter.scriptName:lower()) then
            include = false
        end
        
        if include then
            table.insert(filtered, result)
        end
    end
    
    return filtered
end

function ScriptScanner:clearResults()
    self.scanResults = {}
    self.decompileCache = {}
end

function ScriptScanner:exportResults(format)
    format = format or "json"
    
    if format == "json" then
        return game:GetService("HttpService"):JSONEncode(self.scanResults)
    elseif format == "csv" then
        local csv = "Script,Path,Matches,SecurityScore,Complexity\n"
        for _, result in ipairs(self.scanResults) do
            local matchCount = 0
            for _, matches in pairs(result.matches) do
                matchCount = matchCount + #matches
            end
            
            csv = csv .. string.format("%s,%s,%d,%d,%d\n",
                result.name,
                result.path,
                matchCount,
                result.security_score,
                result.complexity
            )
        end
        return csv
    elseif format == "report" then
        return self:generateReport()
    end
    
    return nil
end

function ScriptScanner:generateReport()
    local report = {
        "=== Ketamine Enhanced - Script Scanner Report ===",
        "",
        "Scan Date: " .. os.date("%c"),
        "Scripts Scanned: " .. self.totalScripts,
        "Results Found: " .. #self.scanResults,
        ""
    }
    
    -- Summary by category
    local categories = {}
    local severities = {}
    
    for _, result in ipairs(self.scanResults) do
        for _, matches in pairs(result.matches) do
            for _, match in ipairs(matches) do
                categories[match.category] = (categories[match.category] or 0) + 1
                severities[match.severity] = (severities[match.severity] or 0) + 1
            end
        end
    end
    
    table.insert(report, "=== Summary by Category ===")
    for category, count in pairs(categories) do
        table.insert(report, string.format("%s: %d matches", category, count))
    end
    
    table.insert(report, "")
    table.insert(report, "=== Summary by Severity ===")
    for severity, count in pairs(severities) do
        table.insert(report, string.format("%s: %d matches", severity, count))
    end
    
    table.insert(report, "")
    table.insert(report, "=== Top Security Risks ===")
    
    -- Sort by security score
    local sortedResults = {}
    for _, result in ipairs(self.scanResults) do
        table.insert(sortedResults, result)
    end
    table.sort(sortedResults, function(a, b) return a.security_score > b.security_score end)
    
    for i = 1, math.min(10, #sortedResults) do
        local result = sortedResults[i]
        table.insert(report, string.format("%d. %s (Score: %d)", i, result.name, result.security_score))
    end
    
    return table.concat(report, "\n")
end

-- Search functionality
function ScriptScanner:searchInScripts(searchTerm, options)
    options = options or {}
    local caseSensitive = options.caseSensitive or false
    local useRegex = options.useRegex or false
    local includeSource = options.includeSource or true
    local includeBytecode = options.includeBytecode or false
    
    local results = {}
    
    if not caseSensitive then
        searchTerm = searchTerm:lower()
    end
    
    for _, result in ipairs(self.scanResults) do
        local matches = {}
        
        -- Search in source code
        if includeSource and result.source then
            local searchText = caseSensitive and result.source or result.source:lower()
            local startPos = 1
            
            while true do
                local matchStart, matchEnd
                if useRegex then
                    matchStart, matchEnd = string.find(searchText, searchTerm, startPos)
                else
                    matchStart, matchEnd = string.find(searchText, searchTerm, startPos, true)
                end
                
                if not matchStart then break end
                
                table.insert(matches, {
                    position = matchStart,
                    text = string.sub(result.source, matchStart, matchEnd),
                    context = self:getContext(result.source, matchStart, matchEnd),
                    type = "source"
                })
                
                startPos = matchEnd + 1
                if #matches >= 100 then break end -- Limit results
            end
        end
        
        -- Search in bytecode
        if includeBytecode and result.bytecode then
            local searchText = caseSensitive and result.bytecode or result.bytecode:lower()
            if string.find(searchText, searchTerm, 1, not useRegex) then
                table.insert(matches, {
                    text = "Found in bytecode",
                    type = "bytecode"
                })
            end
        end
        
        if #matches > 0 then
            table.insert(results, {
                script = result,
                matches = matches
            })
        end
    end
    
    return results
end

-- Statistics
function ScriptScanner:getStatistics()
    local stats = {
        totalScans = #self.scanHistory,
        totalScripts = self.totalScripts,
        totalResults = #self.scanResults,
        isScanning = self.isScanning,
        progress = self.scanProgress,
        patterns = #self.patterns,
        cacheSize = #self.decompileCache
    }
    
    if #self.scanHistory > 0 then
        local lastScan = self.scanHistory[#self.scanHistory]
        stats.lastScan = lastScan
    end
    
    return stats
end

function ScriptScanner:getScanHistory()
    return self.scanHistory
end

-- Callbacks
function ScriptScanner:onScanCompleteCallback(callback)
    self.onScanComplete = callback
end

return ScriptScanner