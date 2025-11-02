--[[
    Ketamine Enhanced - Test Runner
    Runs all test suites and reports results
]]--

print("Ketamine Enhanced - Test Suite")
print("==============================")

-- Load test framework
local TestFramework = require("tests/test_framework")

-- Test files to run
local testFiles = {
    "tests/test_settings.lua"
    -- Add more test files here as they are created
}

-- Run all tests
local totalPassed = 0
local totalFailed = 0
local totalErrors = 0

for _, testFile in ipairs(testFiles) do
    print("\nRunning: " .. testFile)
    print(string.rep("-", 40))
    
    -- Create new framework instance for each test file
    local framework = TestFramework.new()
    
    -- Override global functions for this test
    local oldDescribe = _G.describe
    local oldIt = _G.it
    local oldExpect = _G.expect
    local oldMock = _G.mock
    local oldRunTests = _G.runTests
    
    _G.describe = function(name, func) framework:describe(name, func) end
    _G.it = function(name, func) framework:it(name, func) end
    _G.expect = function(actual) return framework:expect(actual) end
    _G.mock = function(func) return framework:mock(func) end
    _G.runTests = function() return framework:runTests() end
    
    -- Load and run the test file
    local success, error = pcall(function()
        require(testFile)
    end)
    
    if not success then
        print("ERROR loading test file: " .. tostring(error))
        totalErrors = totalErrors + 1
    else
        -- Get results
        totalPassed = totalPassed + framework.results.passed
        totalFailed = totalFailed + framework.results.failed
        totalErrors = totalErrors + framework.results.errors
    end
    
    -- Restore global functions
    _G.describe = oldDescribe
    _G.it = oldIt
    _G.expect = oldExpect
    _G.mock = oldMock
    _G.runTests = oldRunTests
end

-- Final results
print("\n" .. string.rep("=", 60))
print("FINAL TEST RESULTS")
print(string.rep("=", 60))
print("Total Passed: " .. totalPassed)
print("Total Failed: " .. totalFailed)
print("Total Errors: " .. totalErrors)
print("Total Tests: " .. (totalPassed + totalFailed))

local successRate = (totalPassed + totalFailed) > 0 and (totalPassed / (totalPassed + totalFailed) * 100) or 0
print("Success Rate: " .. string.format("%.1f%%", successRate))

if totalFailed > 0 or totalErrors > 0 then
    print("\n❌ SOME TESTS FAILED")
    os.exit(1)
else
    print("\n✅ ALL TESTS PASSED")
    os.exit(0)
end