--[[
    Ketamine Enhanced - Security and Anti-Detection System
    Provides stealth capabilities and protection against detection
]]--

local Security = {}
Security.__index = Security

function Security.new(logger)
    local self = setmetatable({}, Security)
    self.logger = logger
    self.originalFunctions = {}
    self.spoofedEnvironment = {}
    self.randomNames = {}
    self.isHidden = false
    
    return self
end

-- Environment Spoofing
function Security:spoofEnvironment()
    if self.isHidden then return end
    
    local env = getfenv()
    
    -- Store original functions
    self.originalFunctions = {
        getfenv = env.getfenv,
        setfenv = env.setfenv,
        debug = env.debug,
        getgc = env.getgc,
        getgenv = env.getgenv,
        getrenv = env.getrenv
    }
    
    -- Create spoofed environment
    self.spoofedEnvironment = setmetatable({}, {
        __index = function(t, k)
            -- Hide sensitive functions
            if k == "hookfunction" or k == "hookmetamethod" or k == "getnamecallmethod" then
                return nil
            end
            
            -- Return original function if it exists
            if self.originalFunctions[k] then
                return self.originalFunctions[k]
            end
            
            return rawget(env, k)
        end,
        
        __newindex = function(t, k, v)
            rawset(env, k, v)
        end
    })
    
    self.isHidden = true
    
    if self.logger then
        self.logger:info("Environment spoofing enabled")
    end
end

-- Name Randomization
function Security:generateRandomName(prefix)
    prefix = prefix or "obj"
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local name = prefix .. "_"
    
    for i = 1, 8 do
        local randomIndex = math.random(1, #chars)
        name = name .. string.sub(chars, randomIndex, randomIndex)
    end
    
    -- Ensure uniqueness
    while self.randomNames[name] do
        name = name .. math.random(0, 9)
    end
    
    self.randomNames[name] = true
    return name
end

-- Hook Protection
function Security:protectHooks()
    local env = getfenv()
    
    if env.hookfunction then
        local originalHookFunction = env.hookfunction
        
        env.hookfunction = function(func, replacement)
            -- Log hook attempts
            if self.logger then
                self.logger:warn("Hook attempt detected", {
                    target = tostring(func),
                    replacement = tostring(replacement)
                })
            end
            
            -- Allow our own hooks but log others
            local source = debug.traceback()
            if not string.find(source, "Ketamine") then
                if self.logger then
                    self.logger:warn("External hook blocked", {source = source})
                end
                return func -- Return original function unchanged
            end
            
            return originalHookFunction(func, replacement)
        end
    end
end

-- Memory Protection
function Security:hideFromMemory()
    local env = getfenv()
    
    if env.getgc then
        local originalGetGC = env.getgc
        
        env.getgc = function(...)
            local objects = originalGetGC(...)
            local filtered = {}
            
            for _, obj in ipairs(objects) do
                local objString = tostring(obj)
                -- Hide objects containing "Ketamine" or our random names
                local shouldHide = string.find(objString, "Ketamine") or
                                 string.find(objString, "ketamine") or
                                 string.find(objString, "KetamineEnhanced")
                
                if not shouldHide then
                    for name in pairs(self.randomNames) do
                        if string.find(objString, name) then
                            shouldHide = true
                            break
                        end
                    end
                end
                
                if not shouldHide then
                    table.insert(filtered, obj)
                end
            end
            
            return filtered
        end
    end
end

-- Script Detection Evasion
function Security:evadeScriptDetection()
    local env = getfenv()
    
    -- Spoof script properties
    if env.getscripts then
        local originalGetScripts = env.getscripts
        
        env.getscripts = function()
            local scripts = originalGetScripts()
            local filtered = {}
            
            for _, script in ipairs(scripts) do
                if script.Name and not string.find(script.Name:lower(), "ketamine") then
                    table.insert(filtered, script)
                end
            end
            
            return filtered
        end
    end
end

-- Network Request Masking
function Security:maskNetworkRequests()
    local env = getfenv()
    
    if env.request or env.http_request or env.syn and env.syn.request then
        local originalRequest = env.request or env.http_request or (env.syn and env.syn.request)
        
        local maskedRequest = function(options)
            -- Add random headers to mask requests
            if not options.Headers then
                options.Headers = {}
            end
            
            options.Headers["User-Agent"] = self:generateUserAgent()
            options.Headers["X-Request-ID"] = self:generateRandomName("req")
            
            -- Log request for monitoring
            if self.logger then
                self.logger:debug("Network request masked", {
                    url = options.Url,
                    method = options.Method or "GET"
                })
            end
            
            return originalRequest(options)
        end
        
        if env.request then env.request = maskedRequest end
        if env.http_request then env.http_request = maskedRequest end
        if env.syn and env.syn.request then env.syn.request = maskedRequest end
    end
end

function Security:generateUserAgent()
    local userAgents = {
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36",
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36"
    }
    
    return userAgents[math.random(1, #userAgents)]
end

-- Anti-Debug Protection
function Security:enableAntiDebug()
    local env = getfenv()
    
    -- Detect debugging attempts
    if env.debug then
        local originalDebug = env.debug
        
        env.debug = setmetatable({}, {
            __index = function(t, k)
                if self.logger then
                    self.logger:warn("Debug access attempt", {key = k})
                end
                
                -- Return safe functions only
                if k == "traceback" then
                    return originalDebug.traceback
                end
                
                return nil
            end
        })
    end
end

-- Integrity Checking
function Security:checkIntegrity()
    local env = getfenv()
    local criticalFunctions = {
        "hookfunction",
        "hookmetamethod", 
        "getnamecallmethod",
        "getgc",
        "getgenv"
    }
    
    for _, funcName in ipairs(criticalFunctions) do
        if env[funcName] and type(env[funcName]) ~= "function" then
            if self.logger then
                self.logger:error("Integrity check failed", {
                    function_name = funcName,
                    type = type(env[funcName])
                })
            end
            return false
        end
    end
    
    return true
end

-- Stealth Mode
function Security:enableStealthMode()
    if self.logger then
        self.logger:info("Enabling stealth mode")
    end
    
    self:spoofEnvironment()
    self:protectHooks()
    self:hideFromMemory()
    self:evadeScriptDetection()
    self:maskNetworkRequests()
    self:enableAntiDebug()
    
    -- Randomize timing to avoid pattern detection
    task.spawn(function()
        while true do
            task.wait(math.random(5, 15))
            self:checkIntegrity()
        end
    end)
end

-- Disable Stealth Mode
function Security:disableStealthMode()
    if self.logger then
        self.logger:info("Disabling stealth mode")
    end
    
    -- Restore original functions
    local env = getfenv()
    for name, func in pairs(self.originalFunctions) do
        env[name] = func
    end
    
    self.isHidden = false
    self.originalFunctions = {}
end

-- Security Status
function Security:getStatus()
    return {
        stealthMode = self.isHidden,
        protectedFunctions = #self.originalFunctions,
        randomNames = #self.randomNames,
        integrityCheck = self:checkIntegrity()
    }
end

-- Cleanup
function Security:cleanup()
    self:disableStealthMode()
    self.randomNames = {}
    self.spoofedEnvironment = {}
end

return Security