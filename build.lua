--[[
    Ketamine Enhanced - Build System
    Combines all modules into a single deployable script
]]--

local Build = {}

-- Configuration
local BUILD_CONFIG = {
    version = "2.0.0",
    outputFile = "ketamine-enhanced.lua",
    minify = false,
    includeComments = true,
    includeDebug = false
}

-- Module loading order (dependencies first)
local MODULE_ORDER = {
    -- Core utilities
    "config/settings.lua",
    "utils/logger.lua",
    "utils/performance.lua",
    "utils/security.lua",
    
    -- UI system
    "ui/theme.lua",
    "ui/components.lua",
    
    -- Feature modules
    "modules/remote_spy.lua",
    "modules/script_scanner.lua",
    
    -- Main application
    "src/main.lua"
}

function Build.readFile(path)
    local file = io.open(path, "r")
    if not file then
        error("Could not read file: " .. path)
    end
    
    local content = file:read("*all")
    file:close()
    return content
end

function Build.writeFile(path, content)
    local file = io.open(path, "w")
    if not file then
        error("Could not write file: " .. path)
    end
    
    file:write(content)
    file:close()
end

function Build.processModule(content, moduleName)
    -- Remove module-specific headers and footers
    content = content:gsub("^%-%-%[%[.-%]%]%-%-\n", "") -- Remove header comments
    content = content:gsub("return%s+[%w_]+%s*$", "") -- Remove return statements
    
    -- Wrap in module function
    local wrappedContent = string.format([[
-- Module: %s
local function load_%s()
%s
end
]], moduleName:gsub("[^%w]", "_"), moduleName:gsub("[^%w]", "_"), content)
    
    return wrappedContent
end

function Build.generateHeader()
    return string.format([[--[[
    Ketamine Enhanced v%s - Compiled Build
    Advanced Roblox Remote Spy and Analysis Tool
    
    Original Authors: tenP, spekT, TommyVercettiVC
    Enhanced by: OpenHands AI Assistant
    
    Build Date: %s
    
    Features:
    - Advanced Remote Spy with filtering and replay
    - Enhanced Script Scanner with pattern matching
    - Event Spy with comprehensive monitoring
    - HTTP Spy with request analysis
    - Memory Scanner with value tracking
    - Modern UI with themes and animations
    - Performance monitoring and optimization
    - Security features and anti-detection
    - Comprehensive logging and error handling
    
    Usage:
    loadstring(game:HttpGet("path/to/ketamine-enhanced.lua"))()
]]--

]], BUILD_CONFIG.version, os.date("%c"))
end

function Build.generateModuleLoader()
    return [[
-- Module Loading System
local modules = {}
local loadedModules = {}

local function require(moduleName)
    if loadedModules[moduleName] then
        return loadedModules[moduleName]
    end
    
    if modules[moduleName] then
        local result = modules[moduleName]()
        loadedModules[moduleName] = result
        return result
    end
    
    error("Module not found: " .. tostring(moduleName))
end

-- Override global require for our modules
local originalRequire = require
_G.require = function(module)
    -- Try our modules first
    local success, result = pcall(require, module)
    if success then
        return result
    end
    
    -- Fallback to original require
    return originalRequire(module)
end

]]
end

function Build.generateModuleRegistration(moduleName, content)
    local moduleKey = moduleName:gsub("[^%w]", "_")
    return string.format([[
modules["%s"] = function()
%s
end

]], moduleName, content)
end

function Build.generateFooter()
    return [[
-- Auto-start the application
local success, result = pcall(function()
    return require("src/main.lua")
end)

if not success then
    warn("Ketamine Enhanced failed to start: " .. tostring(result))
else
    print("Ketamine Enhanced v]] .. BUILD_CONFIG.version .. [[ loaded successfully")
end
]]
end

function Build.minifyCode(code)
    if not BUILD_CONFIG.minify then
        return code
    end
    
    -- Simple minification (remove comments and extra whitespace)
    code = code:gsub("%-%-[^\n]*", "") -- Remove comments
    code = code:gsub("%s+", " ") -- Collapse whitespace
    code = code:gsub(";\n", ";") -- Remove unnecessary newlines
    
    return code
end

function Build.build()
    print("Building Ketamine Enhanced v" .. BUILD_CONFIG.version)
    
    local output = {}
    
    -- Add header
    table.insert(output, Build.generateHeader())
    
    -- Add module loader
    table.insert(output, Build.generateModuleLoader())
    
    -- Process each module
    for _, modulePath in ipairs(MODULE_ORDER) do
        print("Processing module: " .. modulePath)
        
        local success, content = pcall(Build.readFile, modulePath)
        if success then
            -- Process the module content
            local processedContent = Build.processModule(content, modulePath)
            
            -- Minify if requested
            if BUILD_CONFIG.minify then
                processedContent = Build.minifyCode(processedContent)
            end
            
            -- Add module registration
            table.insert(output, Build.generateModuleRegistration(modulePath, processedContent))
        else
            warn("Failed to read module: " .. modulePath .. " - " .. content)
        end
    end
    
    -- Add footer
    table.insert(output, Build.generateFooter())
    
    -- Combine all parts
    local finalOutput = table.concat(output, "\n")
    
    -- Write to output file
    Build.writeFile(BUILD_CONFIG.outputFile, finalOutput)
    
    print("Build complete: " .. BUILD_CONFIG.outputFile)
    print("Output size: " .. #finalOutput .. " bytes")
    
    return BUILD_CONFIG.outputFile
end

-- Command line interface
if arg and arg[0] and arg[0]:find("build%.lua") then
    -- Parse command line arguments
    for i, argument in ipairs(arg) do
        if argument == "--minify" then
            BUILD_CONFIG.minify = true
        elseif argument == "--no-comments" then
            BUILD_CONFIG.includeComments = false
        elseif argument == "--debug" then
            BUILD_CONFIG.includeDebug = true
        elseif argument:match("^%-%-output=(.+)") then
            BUILD_CONFIG.outputFile = argument:match("^%-%-output=(.+)")
        end
    end
    
    Build.build()
end

return Build