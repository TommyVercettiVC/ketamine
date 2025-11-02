--[[
    Ketamine Enhanced - Simple Test Framework
    Provides basic testing capabilities for modules
]]--

local TestFramework = {}
TestFramework.__index = TestFramework

function TestFramework.new()
    local self = setmetatable({}, TestFramework)
    self.tests = {}
    self.results = {
        passed = 0,
        failed = 0,
        errors = 0,
        total = 0
    }
    self.currentSuite = nil
    
    return self
end

function TestFramework:describe(suiteName, suiteFunc)
    self.currentSuite = suiteName
    print("\n=== " .. suiteName .. " ===")
    
    local success, error = pcall(suiteFunc)
    if not success then
        print("ERROR in test suite: " .. tostring(error))
        self.results.errors = self.results.errors + 1
    end
    
    self.currentSuite = nil
end

function TestFramework:it(testName, testFunc)
    local fullName = (self.currentSuite and (self.currentSuite .. " - ") or "") .. testName
    self.results.total = self.results.total + 1
    
    local success, error = pcall(testFunc)
    
    if success then
        print("✓ " .. testName)
        self.results.passed = self.results.passed + 1
    else
        print("✗ " .. testName .. " - " .. tostring(error))
        self.results.failed = self.results.failed + 1
    end
end

function TestFramework:expect(actual)
    return {
        toBe = function(expected)
            if actual ~= expected then
                error("Expected " .. tostring(expected) .. " but got " .. tostring(actual))
            end
        end,
        
        toEqual = function(expected)
            if type(actual) == "table" and type(expected) == "table" then
                if not self:deepEqual(actual, expected) then
                    error("Tables are not equal")
                end
            elseif actual ~= expected then
                error("Expected " .. tostring(expected) .. " but got " .. tostring(actual))
            end
        end,
        
        toBeType = function(expectedType)
            local actualType = type(actual)
            if actualType ~= expectedType then
                error("Expected type " .. expectedType .. " but got " .. actualType)
            end
        end,
        
        toBeNil = function()
            if actual ~= nil then
                error("Expected nil but got " .. tostring(actual))
            end
        end,
        
        toBeTrue = function()
            if actual ~= true then
                error("Expected true but got " .. tostring(actual))
            end
        end,
        
        toBeFalse = function()
            if actual ~= false then
                error("Expected false but got " .. tostring(actual))
            end
        end,
        
        toContain = function(expected)
            if type(actual) == "table" then
                local found = false
                for _, v in pairs(actual) do
                    if v == expected then
                        found = true
                        break
                    end
                end
                if not found then
                    error("Expected table to contain " .. tostring(expected))
                end
            elseif type(actual) == "string" then
                if not string.find(actual, expected, 1, true) then
                    error("Expected string to contain " .. tostring(expected))
                end
            else
                error("toContain can only be used with tables or strings")
            end
        end,
        
        toThrow = function()
            local success = pcall(actual)
            if success then
                error("Expected function to throw an error")
            end
        end
    }
end

function TestFramework:deepEqual(a, b)
    if type(a) ~= type(b) then
        return false
    end
    
    if type(a) ~= "table" then
        return a == b
    end
    
    for k, v in pairs(a) do
        if not self:deepEqual(v, b[k]) then
            return false
        end
    end
    
    for k, v in pairs(b) do
        if not self:deepEqual(v, a[k]) then
            return false
        end
    end
    
    return true
end

function TestFramework:mock(originalFunc)
    local mock = {
        calls = {},
        returnValue = nil,
        throwError = nil
    }
    
    local mockFunc = function(...)
        local args = {...}
        table.insert(mock.calls, args)
        
        if mock.throwError then
            error(mock.throwError)
        end
        
        if mock.returnValue ~= nil then
            return mock.returnValue
        end
        
        if originalFunc then
            return originalFunc(...)
        end
    end
    
    mock.mockReturnValue = function(value)
        mock.returnValue = value
        return mockFunc
    end
    
    mock.mockThrow = function(error)
        mock.throwError = error
        return mockFunc
    end
    
    mock.wasCalled = function()
        return #mock.calls > 0
    end
    
    mock.wasCalledWith = function(...)
        local expectedArgs = {...}
        for _, call in ipairs(mock.calls) do
            if self:deepEqual(call, expectedArgs) then
                return true
            end
        end
        return false
    end
    
    mock.callCount = function()
        return #mock.calls
    end
    
    mock.reset = function()
        mock.calls = {}
        mock.returnValue = nil
        mock.throwError = nil
    end
    
    return mockFunc, mock
end

function TestFramework:runTests()
    print("\n" .. string.rep("=", 50))
    print("TEST RESULTS")
    print(string.rep("=", 50))
    print("Total: " .. self.results.total)
    print("Passed: " .. self.results.passed)
    print("Failed: " .. self.results.failed)
    print("Errors: " .. self.results.errors)
    
    local successRate = self.results.total > 0 and (self.results.passed / self.results.total * 100) or 0
    print("Success Rate: " .. string.format("%.1f%%", successRate))
    
    if self.results.failed > 0 or self.results.errors > 0 then
        print("\n❌ TESTS FAILED")
        return false
    else
        print("\n✅ ALL TESTS PASSED")
        return true
    end
end

-- Global test functions
local globalFramework = TestFramework.new()

_G.describe = function(name, func) globalFramework:describe(name, func) end
_G.it = function(name, func) globalFramework:it(name, func) end
_G.expect = function(actual) return globalFramework:expect(actual) end
_G.mock = function(func) return globalFramework:mock(func) end
_G.runTests = function() return globalFramework:runTests() end

return TestFramework