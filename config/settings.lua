--[[
    Ketamine Enhanced - Configuration Settings
    Advanced configuration system with validation and hot-reloading
]]--

local Settings = {}
Settings.__index = Settings

-- Default configuration
local DEFAULT_CONFIG = {
    -- General Settings
    version = "2.0.0",
    debug_mode = false,
    auto_save = true,
    theme = "dark",
    
    -- Performance Settings
    max_logs = 1000,
    decompile_limit = 3,
    refresh_rate = 60,
    memory_limit = 100, -- MB
    
    -- UI Settings
    window_size = {800, 600},
    transparency = 0.05,
    animations = true,
    font_size = 14,
    
    -- Spy Settings
    remote_spy = {
        enabled = true,
        max_args = 20,
        hook_outgoing = true,
        hook_incoming = true,
        filter_duplicates = true,
        auto_format = true
    },
    
    event_spy = {
        enabled = true,
        max_args = 20,
        track_bindables = true,
        track_connections = true
    },
    
    http_spy = {
        enabled = true,
        log_headers = true,
        log_body = true,
        max_body_size = 10000
    },
    
    script_scanner = {
        enabled = true,
        auto_decompile = false,
        scan_depth = 5,
        include_core_scripts = false,
        search_patterns = {}
    },
    
    memory_scanner = {
        enabled = true,
        scan_interval = 1000,
        max_results = 100
    },
    
    -- Security Settings
    anti_detection = {
        enabled = true,
        randomize_names = true,
        hide_from_dex = true,
        spoof_environment = true
    },
    
    -- Logging Settings
    logging = {
        level = "INFO", -- DEBUG, INFO, WARN, ERROR
        max_file_size = 10, -- MB
        backup_count = 5
    }
}

function Settings.new()
    local self = setmetatable({}, Settings)
    self.config = self:deepCopy(DEFAULT_CONFIG)
    self.callbacks = {}
    self.validators = {}
    
    self:setupValidators()
    return self
end

function Settings:deepCopy(original)
    local copy = {}
    for key, value in pairs(original) do
        if type(value) == "table" then
            copy[key] = self:deepCopy(value)
        else
            copy[key] = value
        end
    end
    return copy
end

function Settings:setupValidators()
    self.validators = {
        max_logs = function(value) return type(value) == "number" and value > 0 and value <= 10000 end,
        decompile_limit = function(value) return type(value) == "number" and value > 0 and value <= 10 end,
        refresh_rate = function(value) return type(value) == "number" and value >= 30 and value <= 120 end,
        memory_limit = function(value) return type(value) == "number" and value > 0 and value <= 1000 end,
        font_size = function(value) return type(value) == "number" and value >= 8 and value <= 24 end,
        transparency = function(value) return type(value) == "number" and value >= 0 and value <= 1 end
    }
end

function Settings:get(path)
    local keys = string.split(path, ".")
    local current = self.config
    
    for _, key in ipairs(keys) do
        if type(current) ~= "table" or current[key] == nil then
            return nil
        end
        current = current[key]
    end
    
    return current
end

function Settings:set(path, value)
    local keys = string.split(path, ".")
    local current = self.config
    
    -- Navigate to parent
    for i = 1, #keys - 1 do
        local key = keys[i]
        if type(current[key]) ~= "table" then
            current[key] = {}
        end
        current = current[key]
    end
    
    local finalKey = keys[#keys]
    
    -- Validate if validator exists
    if self.validators[finalKey] then
        if not self.validators[finalKey](value) then
            error("Invalid value for setting: " .. path)
        end
    end
    
    local oldValue = current[finalKey]
    current[finalKey] = value
    
    -- Trigger callbacks
    self:triggerCallbacks(path, value, oldValue)
    
    if self.config.auto_save then
        self:save()
    end
end

function Settings:onChange(path, callback)
    if not self.callbacks[path] then
        self.callbacks[path] = {}
    end
    table.insert(self.callbacks[path], callback)
end

function Settings:triggerCallbacks(path, newValue, oldValue)
    if self.callbacks[path] then
        for _, callback in ipairs(self.callbacks[path]) do
            pcall(callback, newValue, oldValue, path)
        end
    end
end

function Settings:reset()
    self.config = self:deepCopy(DEFAULT_CONFIG)
    self:triggerCallbacks("*", self.config, nil)
end

function Settings:save()
    -- In a real implementation, this would save to a file
    -- For now, we'll just store in a global variable
    _G.KETAMINE_SETTINGS = self.config
end

function Settings:load()
    if _G.KETAMINE_SETTINGS then
        self.config = self:deepCopy(_G.KETAMINE_SETTINGS)
    end
end

function Settings:export()
    return self:deepCopy(self.config)
end

function Settings:import(config)
    if type(config) == "table" then
        self.config = self:deepCopy(config)
        self:triggerCallbacks("*", self.config, nil)
    end
end

return Settings