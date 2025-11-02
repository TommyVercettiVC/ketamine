--[[
    Ketamine Enhanced - Settings Module Tests
]]--

-- Load test framework
require("tests/test_framework")

-- Load module to test
local Settings = require("config/settings")

describe("Settings Module", function()
    local settings
    
    -- Setup before each test
    local function setup()
        settings = Settings.new()
    end
    
    describe("Initialization", function()
        it("should create a new settings instance", function()
            setup()
            expect(settings).toBeType("table")
            expect(settings.config).toBeType("table")
        end)
        
        it("should have default configuration", function()
            setup()
            expect(settings:get("version")).toBe("2.0.0")
            expect(settings:get("debug_mode")).toBe(false)
            expect(settings:get("theme")).toBe("dark")
        end)
    end)
    
    describe("Get/Set Operations", function()
        it("should get simple values", function()
            setup()
            local theme = settings:get("theme")
            expect(theme).toBe("dark")
        end)
        
        it("should get nested values", function()
            setup()
            local maxLogs = settings:get("remote_spy.max_args")
            expect(maxLogs).toBe(20)
        end)
        
        it("should return nil for non-existent paths", function()
            setup()
            local value = settings:get("non.existent.path")
            expect(value).toBeNil()
        end)
        
        it("should set simple values", function()
            setup()
            settings:set("theme", "light")
            expect(settings:get("theme")).toBe("light")
        end)
        
        it("should set nested values", function()
            setup()
            settings:set("remote_spy.max_args", 50)
            expect(settings:get("remote_spy.max_args")).toBe(50)
        end)
        
        it("should create nested paths when setting", function()
            setup()
            settings:set("new.nested.value", "test")
            expect(settings:get("new.nested.value")).toBe("test")
        end)
    end)
    
    describe("Validation", function()
        it("should validate max_logs setting", function()
            setup()
            expect(function()
                settings:set("max_logs", -1)
            end).toThrow()
        end)
        
        it("should validate decompile_limit setting", function()
            setup()
            expect(function()
                settings:set("decompile_limit", 20)
            end).toThrow()
        end)
        
        it("should allow valid values", function()
            setup()
            settings:set("max_logs", 500)
            expect(settings:get("max_logs")).toBe(500)
        end)
    end)
    
    describe("Callbacks", function()
        it("should trigger callbacks on value change", function()
            setup()
            local callbackTriggered = false
            local newValue, oldValue
            
            settings:onChange("theme", function(new, old, path)
                callbackTriggered = true
                newValue = new
                oldValue = old
            end)
            
            settings:set("theme", "light")
            
            expect(callbackTriggered).toBeTrue()
            expect(newValue).toBe("light")
            expect(oldValue).toBe("dark")
        end)
        
        it("should support multiple callbacks", function()
            setup()
            local callback1Triggered = false
            local callback2Triggered = false
            
            settings:onChange("theme", function() callback1Triggered = true end)
            settings:onChange("theme", function() callback2Triggered = true end)
            
            settings:set("theme", "neon")
            
            expect(callback1Triggered).toBeTrue()
            expect(callback2Triggered).toBeTrue()
        end)
    end)
    
    describe("Reset Functionality", function()
        it("should reset to default values", function()
            setup()
            settings:set("theme", "light")
            settings:set("max_logs", 2000)
            
            settings:reset()
            
            expect(settings:get("theme")).toBe("dark")
            expect(settings:get("max_logs")).toBe(1000)
        end)
    end)
    
    describe("Export/Import", function()
        it("should export configuration", function()
            setup()
            settings:set("theme", "light")
            
            local exported = settings:export()
            expect(exported).toBeType("table")
            expect(exported.theme).toBe("light")
        end)
        
        it("should import configuration", function()
            setup()
            local config = {
                theme = "neon",
                debug_mode = true,
                max_logs = 500
            }
            
            settings:import(config)
            
            expect(settings:get("theme")).toBe("neon")
            expect(settings:get("debug_mode")).toBe(true)
            expect(settings:get("max_logs")).toBe(500)
        end)
        
        it("should handle invalid import data", function()
            setup()
            expect(function()
                settings:import("invalid")
            end).toThrow()
        end)
    end)
end)