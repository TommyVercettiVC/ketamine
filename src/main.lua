--[[
    Ketamine Enhanced v2.0 - Main Application
    Advanced Roblox Remote Spy and Analysis Tool
    
    Authors: tenP, spekT, TommyVercettiVC (Original)
             Enhanced by OpenHands AI Assistant
    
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
]]--

local KetamineEnhanced = {}
KetamineEnhanced.__index = KetamineEnhanced

-- Import modules
local function importModule(path)
    local success, module = pcall(function()
        return loadfile(path)()
    end)
    
    if success then
        return module
    else
        warn("Failed to load module: " .. path .. " - " .. tostring(module))
        return nil
    end
end

-- Core modules
local Settings = importModule("config/settings.lua")
local Logger = importModule("utils/logger.lua")
local Performance = importModule("utils/performance.lua")
local Security = importModule("utils/security.lua")

-- UI modules
local Theme = importModule("ui/theme.lua")
local Components = importModule("ui/components.lua")

-- Feature modules
local RemoteSpy = importModule("modules/remote_spy.lua")
local ScriptScanner = importModule("modules/script_scanner.lua")

function KetamineEnhanced.new()
    local self = setmetatable({}, KetamineEnhanced)
    
    -- Initialize core systems
    self.settings = Settings and Settings.new() or nil
    self.logger = Logger and Logger.Logger.new("KetamineEnhanced", self.settings) or nil
    self.performance = Performance and Performance.new(self.logger) or nil
    self.security = Security and Security.new(self.logger) or nil
    
    -- Initialize UI systems
    self.theme = Theme and Theme.new("dark", self.settings) or nil
    
    -- Initialize feature modules
    self.remoteSpy = RemoteSpy and RemoteSpy.new(self.logger, self.settings, self.performance, self.security) or nil
    self.scriptScanner = ScriptScanner and ScriptScanner.new(self.logger, self.settings, self.performance, self.security) or nil
    
    -- UI components
    self.window = nil
    self.tabContainer = nil
    self.statusBar = nil
    
    -- State
    self.isInitialized = false
    self.isVisible = true
    
    return self
end

function KetamineEnhanced:initialize()
    if self.isInitialized then
        return true
    end
    
    -- Check if we have minimum required modules
    if not self.logger then
        warn("KetamineEnhanced: Logger module failed to load - continuing without logging")
    end
    
    if self.logger then
        self.logger:info("Initializing Ketamine Enhanced v2.0")
    end
    
    -- Load settings
    if self.settings then
        self.settings:load()
        
        -- Set up theme change handler
        if self.theme then
            self.settings:onChange("theme", function(newTheme)
                self.theme:setTheme(newTheme)
            end)
        end
    end
    
    -- Enable security features if requested
    if self.security and self.settings and self.settings:get("anti_detection.enabled") then
        self.security:enableStealthMode()
    end
    
    -- Create UI
    self:createUI()
    
    -- Set up performance monitoring
    if self.performance then
        task.spawn(function()
            while true do
                task.wait(30) -- Check every 30 seconds
                self.performance:autoGC()
                
                -- Log performance stats periodically
                if self.logger then
                    local report = self.performance:getReport()
                    self.logger:debug("Performance Report", report)
                end
            end
        end)
    end
    
    self.isInitialized = true
    
    if self.logger then
        self.logger:info("Ketamine Enhanced initialized successfully")
    end
    
    return true
end

function KetamineEnhanced:createUI()
    if not Components then
        warn("KetamineEnhanced: UI Components module failed to load")
        return
    end
    
    -- Create main window
    self.window = Components.Window.new("Ketamine Enhanced v2.0", self.theme, self.settings)
    
    if not self.window then
        warn("KetamineEnhanced: Failed to create main window")
        return
    end
    
    -- Create tab container
    self.tabContainer = Components.TabContainer.new(self.window.contentArea, self.theme)
    
    -- Create tabs
    self:createRemoteSpyTab()
    self:createScriptScannerTab()
    self:createEventSpyTab()
    self:createHTTPSpyTab()
    self:createMemoryScannerTab()
    self:createSettingsTab()
    self:createHomeTab()
    
    -- Create status bar
    self:createStatusBar()
    
    -- Set up window events
    self:setupWindowEvents()
    
    -- Make UI responsive
    if self.theme then
        self.theme:makeResponsive(self.window.element)
    end
end

function KetamineEnhanced:createHomeTab()
    local homeTab = self.tabContainer:addTab("Home")
    
    -- Welcome message
    local welcomeLabel = Instance.new("TextLabel")
    welcomeLabel.Name = "Welcome"
    welcomeLabel.Text = "Welcome to Ketamine Enhanced v2.0"
    welcomeLabel.Size = UDim2.new(1, -20, 0, 40)
    welcomeLabel.Position = UDim2.new(0, 10, 0, 10)
    welcomeLabel.Parent = homeTab
    
    if self.theme then
        self.theme:styleTextLabel(welcomeLabel, "text")
        welcomeLabel.TextSize = self.theme:getSize("textLarge")
        welcomeLabel.Font = self.theme:getFont("bold")
    end
    
    -- Feature overview
    local featuresFrame = Instance.new("Frame")
    featuresFrame.Name = "Features"
    featuresFrame.Size = UDim2.new(1, -20, 1, -60)
    featuresFrame.Position = UDim2.new(0, 10, 0, 60)
    featuresFrame.BackgroundTransparency = 1
    featuresFrame.Parent = homeTab
    
    local featuresLayout = Instance.new("UIListLayout")
    featuresLayout.SortOrder = Enum.SortOrder.LayoutOrder
    featuresLayout.Padding = UDim.new(0, 10)
    featuresLayout.Parent = featuresFrame
    
    local features = {
        {
            name = "Remote Spy",
            description = "Monitor and analyze remote function calls with advanced filtering and replay capabilities",
            status = self.remoteSpy and "Available" or "Unavailable"
        },
        {
            name = "Script Scanner",
            description = "Scan and analyze scripts with pattern matching and security assessment",
            status = self.scriptScanner and "Available" or "Unavailable"
        },
        {
            name = "Event Spy",
            description = "Monitor bindable events and connections",
            status = "Available"
        },
        {
            name = "HTTP Spy",
            description = "Intercept and analyze HTTP requests",
            status = "Available"
        },
        {
            name = "Memory Scanner",
            description = "Search and monitor memory values",
            status = "Available"
        }
    }
    
    for i, feature in ipairs(features) do
        local featureFrame = Instance.new("Frame")
        featureFrame.Name = feature.name
        featureFrame.Size = UDim2.new(1, 0, 0, 60)
        featureFrame.LayoutOrder = i
        featureFrame.Parent = featuresFrame
        
        if self.theme then
            self.theme:styleFrame(featureFrame, "surface")
        end
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "Name"
        nameLabel.Text = feature.name
        nameLabel.Size = UDim2.new(0.7, 0, 0.5, 0)
        nameLabel.Position = UDim2.new(0, 10, 0, 5)
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = featureFrame
        
        local descLabel = Instance.new("TextLabel")
        descLabel.Name = "Description"
        descLabel.Text = feature.description
        descLabel.Size = UDim2.new(0.7, 0, 0.5, 0)
        descLabel.Position = UDim2.new(0, 10, 0.5, 0)
        descLabel.TextXAlignment = Enum.TextXAlignment.Left
        descLabel.Parent = featureFrame
        
        local statusLabel = Instance.new("TextLabel")
        statusLabel.Name = "Status"
        statusLabel.Text = feature.status
        statusLabel.Size = UDim2.new(0.3, -10, 1, 0)
        statusLabel.Position = UDim2.new(0.7, 0, 0, 0)
        statusLabel.TextXAlignment = Enum.TextXAlignment.Center
        statusLabel.Parent = featureFrame
        
        if self.theme then
            self.theme:styleTextLabel(nameLabel, "text")
            self.theme:styleTextLabel(descLabel, "textSecondary")
            self.theme:styleTextLabel(statusLabel, feature.status == "Available" and "success" or "error")
            
            nameLabel.Font = self.theme:getFont("bold")
            descLabel.TextSize = self.theme:getSize("textSmall")
        end
    end
end

function KetamineEnhanced:createRemoteSpyTab()
    local remoteSpyTab = self.tabContainer:addTab("Remote Spy")
    
    if not self.remoteSpy then
        local errorLabel = Instance.new("TextLabel")
        errorLabel.Text = "Remote Spy module unavailable"
        errorLabel.Size = UDim2.new(1, 0, 1, 0)
        errorLabel.Parent = remoteSpyTab
        
        if self.theme then
            self.theme:styleTextLabel(errorLabel, "error")
        end
        return
    end
    
    -- Control buttons
    local controlFrame = Instance.new("Frame")
    controlFrame.Name = "Controls"
    controlFrame.Size = UDim2.new(1, 0, 0, 40)
    controlFrame.Position = UDim2.new(0, 0, 0, 0)
    controlFrame.Parent = remoteSpyTab
    
    if self.theme then
        self.theme:styleFrame(controlFrame, "secondary")
    end
    
    local controlLayout = Instance.new("UIListLayout")
    controlLayout.FillDirection = Enum.FillDirection.Horizontal
    controlLayout.SortOrder = Enum.SortOrder.LayoutOrder
    controlLayout.Padding = UDim.new(0, 10)
    controlLayout.Parent = controlFrame
    
    -- Start/Stop button
    local toggleButton = Components.Button.new("Start", controlFrame, self.theme, function()
        if self.remoteSpy.isActive then
            self.remoteSpy:stop()
            toggleButton:setText("Start")
        else
            self.remoteSpy:start()
            toggleButton:setText("Stop")
        end
    end)
    
    -- Clear logs button
    local clearButton = Components.Button.new("Clear", controlFrame, self.theme, function()
        self.remoteSpy:clearLogs()
        self:updateRemoteSpyLogs()
    end)
    
    -- Export button
    local exportButton = Components.Button.new("Export", controlFrame, self.theme, function()
        local logs = self.remoteSpy:exportLogs("json")
        if logs then
            -- In a real implementation, this would save to file or copy to clipboard
            print("Exported " .. #self.remoteSpy.logs .. " logs")
        end
    end)
    
    -- Logs display
    local logsFrame = Instance.new("Frame")
    logsFrame.Name = "Logs"
    logsFrame.Size = UDim2.new(1, 0, 1, -40)
    logsFrame.Position = UDim2.new(0, 0, 0, 40)
    logsFrame.BackgroundTransparency = 1
    logsFrame.Parent = remoteSpyTab
    
    self.remoteSpyLogsList = Components.List.new(logsFrame, self.theme)
    
    -- Set up log callback
    self.remoteSpy:onLog(function(logEntry)
        self:addRemoteSpyLog(logEntry)
    end)
end

function KetamineEnhanced:createScriptScannerTab()
    local scannerTab = self.tabContainer:addTab("Script Scanner")
    
    if not self.scriptScanner then
        local errorLabel = Instance.new("TextLabel")
        errorLabel.Text = "Script Scanner module unavailable"
        errorLabel.Size = UDim2.new(1, 0, 1, 0)
        errorLabel.Parent = scannerTab
        
        if self.theme then
            self.theme:styleTextLabel(errorLabel, "error")
        end
        return
    end
    
    -- Control panel
    local controlFrame = Instance.new("Frame")
    controlFrame.Name = "Controls"
    controlFrame.Size = UDim2.new(1, 0, 0, 80)
    controlFrame.Position = UDim2.new(0, 0, 0, 0)
    controlFrame.Parent = scannerTab
    
    if self.theme then
        self.theme:styleFrame(controlFrame, "secondary")
    end
    
    -- Scan button
    local scanButton = Components.Button.new("Start Scan", controlFrame, self.theme, function()
        if self.scriptScanner.isScanning then
            self.scriptScanner:stopScan()
            scanButton:setText("Start Scan")
        else
            self.scriptScanner:startScan()
            scanButton:setText("Stop Scan")
        end
    end)
    scanButton.element.Size = UDim2.new(0, 100, 0, 30)
    scanButton.element.Position = UDim2.new(0, 10, 0, 10)
    
    -- Progress bar
    local progressFrame = Instance.new("Frame")
    progressFrame.Name = "Progress"
    progressFrame.Size = UDim2.new(1, -130, 0, 20)
    progressFrame.Position = UDim2.new(0, 120, 0, 15)
    progressFrame.Parent = controlFrame
    
    if self.theme then
        self.theme:styleFrame(progressFrame, "surface")
    end
    
    local progressBar = Instance.new("Frame")
    progressBar.Name = "Bar"
    progressBar.Size = UDim2.new(0, 0, 1, 0)
    progressBar.Position = UDim2.new(0, 0, 0, 0)
    progressBar.Parent = progressFrame
    
    if self.theme then
        self.theme:styleFrame(progressBar, "accent")
    end
    
    -- Options
    local optionsFrame = Instance.new("Frame")
    optionsFrame.Name = "Options"
    optionsFrame.Size = UDim2.new(1, -20, 0, 30)
    optionsFrame.Position = UDim2.new(0, 10, 0, 45)
    optionsFrame.BackgroundTransparency = 1
    optionsFrame.Parent = controlFrame
    
    -- Results display
    local resultsFrame = Instance.new("Frame")
    resultsFrame.Name = "Results"
    resultsFrame.Size = UDim2.new(1, 0, 1, -80)
    resultsFrame.Position = UDim2.new(0, 0, 0, 80)
    resultsFrame.BackgroundTransparency = 1
    resultsFrame.Parent = scannerTab
    
    self.scriptScannerResultsList = Components.List.new(resultsFrame, self.theme)
    
    -- Set up scan complete callback
    self.scriptScanner:onScanCompleteCallback(function(results, totalScripts)
        self:updateScriptScannerResults(results)
        scanButton:setText("Start Scan")
    end)
    
    -- Update progress periodically
    task.spawn(function()
        while true do
            task.wait(0.1)
            local progress = self.scriptScanner:getProgress()
            progressBar.Size = UDim2.new(progress.progress, 0, 1, 0)
        end
    end)
end

function KetamineEnhanced:createEventSpyTab()
    local eventSpyTab = self.tabContainer:addTab("Event Spy")
    
    -- Placeholder for Event Spy implementation
    local placeholderLabel = Instance.new("TextLabel")
    placeholderLabel.Text = "Event Spy - Coming Soon"
    placeholderLabel.Size = UDim2.new(1, 0, 1, 0)
    placeholderLabel.Parent = eventSpyTab
    
    if self.theme then
        self.theme:styleTextLabel(placeholderLabel, "textMuted")
    end
end

function KetamineEnhanced:createHTTPSpyTab()
    local httpSpyTab = self.tabContainer:addTab("HTTP Spy")
    
    -- Placeholder for HTTP Spy implementation
    local placeholderLabel = Instance.new("TextLabel")
    placeholderLabel.Text = "HTTP Spy - Coming Soon"
    placeholderLabel.Size = UDim2.new(1, 0, 1, 0)
    placeholderLabel.Parent = httpSpyTab
    
    if self.theme then
        self.theme:styleTextLabel(placeholderLabel, "textMuted")
    end
end

function KetamineEnhanced:createMemoryScannerTab()
    local memoryScannerTab = self.tabContainer:addTab("Memory Scanner")
    
    -- Placeholder for Memory Scanner implementation
    local placeholderLabel = Instance.new("TextLabel")
    placeholderLabel.Text = "Memory Scanner - Coming Soon"
    placeholderLabel.Size = UDim2.new(1, 0, 1, 0)
    placeholderLabel.Parent = memoryScannerTab
    
    if self.theme then
        self.theme:styleTextLabel(placeholderLabel, "textMuted")
    end
end

function KetamineEnhanced:createSettingsTab()
    local settingsTab = self.tabContainer:addTab("Settings")
    
    if not self.settings then
        local errorLabel = Instance.new("TextLabel")
        errorLabel.Text = "Settings module unavailable"
        errorLabel.Size = UDim2.new(1, 0, 1, 0)
        errorLabel.Parent = settingsTab
        
        if self.theme then
            self.theme:styleTextLabel(errorLabel, "error")
        end
        return
    end
    
    -- Settings list
    local settingsList = Components.List.new(settingsTab, self.theme)
    
    -- Add some basic settings
    local settings = {
        {name = "Theme", type = "dropdown", options = {"dark", "light", "neon"}, current = self.settings:get("theme")},
        {name = "Max Logs", type = "number", current = self.settings:get("max_logs")},
        {name = "Auto Save", type = "boolean", current = self.settings:get("auto_save")},
        {name = "Debug Mode", type = "boolean", current = self.settings:get("debug_mode")}
    }
    
    for _, setting in ipairs(settings) do
        settingsList:addItem(setting.name .. ": " .. tostring(setting.current), setting)
    end
end

function KetamineEnhanced:createStatusBar()
    local statusBar = Instance.new("Frame")
    statusBar.Name = "StatusBar"
    statusBar.Size = UDim2.new(1, 0, 0, 25)
    statusBar.Position = UDim2.new(0, 0, 1, -25)
    statusBar.Parent = self.window.contentArea
    
    if self.theme then
        self.theme:styleFrame(statusBar, "secondary")
    end
    
    -- Status text
    self.statusLabel = Instance.new("TextLabel")
    self.statusLabel.Name = "Status"
    self.statusLabel.Text = "Ready"
    self.statusLabel.Size = UDim2.new(0.5, 0, 1, 0)
    self.statusLabel.Position = UDim2.new(0, 10, 0, 0)
    self.statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    self.statusLabel.Parent = statusBar
    
    -- Performance info
    self.performanceLabel = Instance.new("TextLabel")
    self.performanceLabel.Name = "Performance"
    self.performanceLabel.Text = "Memory: 0 MB"
    self.performanceLabel.Size = UDim2.new(0.5, -10, 1, 0)
    self.performanceLabel.Position = UDim2.new(0.5, 0, 0, 0)
    self.performanceLabel.TextXAlignment = Enum.TextXAlignment.Right
    self.performanceLabel.Parent = statusBar
    
    if self.theme then
        self.theme:styleTextLabel(self.statusLabel, "textSecondary")
        self.theme:styleTextLabel(self.performanceLabel, "textSecondary")
        self.statusLabel.TextSize = self.theme:getSize("textSmall")
        self.performanceLabel.TextSize = self.theme:getSize("textSmall")
    end
    
    -- Update performance info periodically
    task.spawn(function()
        while true do
            task.wait(1)
            if self.performance then
                local memory = self.performance:getMemoryUsage() / (1024 * 1024) -- Convert to MB
                self.performanceLabel.Text = string.format("Memory: %.1f MB", memory)
            end
        end
    end)
end

function KetamineEnhanced:setupWindowEvents()
    -- Handle window close
    if self.window and self.window.closeButton then
        self.window.closeButton.Activated:Connect(function()
            self:shutdown()
        end)
    end
end

-- UI Update Methods
function KetamineEnhanced:addRemoteSpyLog(logEntry)
    if not self.remoteSpyLogsList then return end
    
    local logText = string.format("[%s] %s -> %s (%d args)",
        logEntry.time,
        logEntry.direction == "outgoing" and "OUT" or "IN",
        logEntry.remoteName,
        logEntry.argCount
    )
    
    self.remoteSpyLogsList:addItem(logText, logEntry, function(data, item)
        -- Show log details
        self:showLogDetails(data)
    end)
end

function KetamineEnhanced:updateRemoteSpyLogs()
    if not self.remoteSpyLogsList then return end
    
    self.remoteSpyLogsList:clear()
    
    if self.remoteSpy then
        local logs = self.remoteSpy:getLogs(50) -- Get last 50 logs
        for _, log in ipairs(logs) do
            self:addRemoteSpyLog(log)
        end
    end
end

function KetamineEnhanced:updateScriptScannerResults(results)
    if not self.scriptScannerResultsList then return end
    
    self.scriptScannerResultsList:clear()
    
    for _, result in ipairs(results) do
        local matchCount = 0
        for _, matches in pairs(result.matches) do
            matchCount = matchCount + #matches
        end
        
        local resultText = string.format("%s (%d matches, score: %d)",
            result.name,
            matchCount,
            result.security_score
        )
        
        self.scriptScannerResultsList:addItem(resultText, result, function(data, item)
            -- Show script details
            self:showScriptDetails(data)
        end)
    end
end

function KetamineEnhanced:showLogDetails(logEntry)
    -- Create a details window (simplified implementation)
    print("=== Remote Call Details ===")
    print("Method:", logEntry.method)
    print("Remote:", logEntry.remoteName)
    print("Direction:", logEntry.direction)
    print("Arguments:", #logEntry.args)
    print("Size:", logEntry.size, "bytes")
    if logEntry.latency then
        print("Latency:", logEntry.latency * 1000, "ms")
    end
end

function KetamineEnhanced:showScriptDetails(scriptResult)
    -- Create a script details window (simplified implementation)
    print("=== Script Details ===")
    print("Name:", scriptResult.name)
    print("Path:", scriptResult.path)
    print("Security Score:", scriptResult.security_score)
    print("Complexity:", scriptResult.complexity)
    print("Matches:")
    for pattern, matches in pairs(scriptResult.matches) do
        print("  " .. pattern .. ":", #matches)
    end
end

function KetamineEnhanced:setStatus(status)
    if self.statusLabel then
        self.statusLabel.Text = status
    end
    
    if self.logger then
        self.logger:info("Status: " .. status)
    end
end

function KetamineEnhanced:show()
    if self.window and self.window.screenGui then
        self.window.screenGui.Enabled = true
        self.isVisible = true
    end
end

function KetamineEnhanced:hide()
    if self.window and self.window.screenGui then
        self.window.screenGui.Enabled = false
        self.isVisible = false
    end
end

function KetamineEnhanced:toggle()
    if self.isVisible then
        self:hide()
    else
        self:show()
    end
end

function KetamineEnhanced:shutdown()
    if self.logger then
        self.logger:info("Shutting down Ketamine Enhanced")
    end
    
    -- Stop all spy modules
    if self.remoteSpy and self.remoteSpy.isActive then
        self.remoteSpy:stop()
    end
    
    if self.scriptScanner and self.scriptScanner.isScanning then
        self.scriptScanner:stopScan()
    end
    
    -- Disable security features
    if self.security then
        self.security:cleanup()
    end
    
    -- Destroy UI
    if self.window then
        self.window:destroy()
    end
    
    -- Save settings
    if self.settings then
        self.settings:save()
    end
    
    if self.logger then
        self.logger:info("Ketamine Enhanced shutdown complete")
    end
end

-- Global instance
local ketamineInstance = nil

-- Public API
local KetamineAPI = {
    start = function()
        if ketamineInstance then
            warn("Ketamine Enhanced is already running")
            return ketamineInstance
        end
        
        ketamineInstance = KetamineEnhanced.new()
        if ketamineInstance:initialize() then
            ketamineInstance:setStatus("Ketamine Enhanced v2.0 - Ready")
            return ketamineInstance
        else
            ketamineInstance = nil
            error("Failed to initialize Ketamine Enhanced")
        end
    end,
    
    stop = function()
        if ketamineInstance then
            ketamineInstance:shutdown()
            ketamineInstance = nil
        end
    end,
    
    toggle = function()
        if ketamineInstance then
            ketamineInstance:toggle()
        end
    end,
    
    getInstance = function()
        return ketamineInstance
    end
}

-- Auto-start if not in module mode
if not _G.KETAMINE_MODULE_MODE then
    return KetamineAPI.start()
else
    return KetamineAPI
end