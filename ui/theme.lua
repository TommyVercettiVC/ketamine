--[[
    Ketamine Enhanced - Advanced Theme System
    Provides customizable themes with animations and responsive design
]]--

local Theme = {}
Theme.__index = Theme

-- Theme Definitions
local THEMES = {
    dark = {
        name = "Dark",
        colors = {
            primary = Color3.fromRGB(45, 45, 55),
            secondary = Color3.fromRGB(35, 35, 45),
            accent = Color3.fromRGB(100, 200, 255),
            success = Color3.fromRGB(100, 255, 150),
            warning = Color3.fromRGB(255, 200, 100),
            error = Color3.fromRGB(255, 100, 100),
            text = Color3.fromRGB(255, 255, 255),
            textSecondary = Color3.fromRGB(200, 200, 200),
            textMuted = Color3.fromRGB(150, 150, 150),
            border = Color3.fromRGB(70, 70, 80),
            shadow = Color3.fromRGB(0, 0, 0),
            background = Color3.fromRGB(25, 25, 35),
            surface = Color3.fromRGB(40, 40, 50),
            overlay = Color3.fromRGB(0, 0, 0)
        },
        transparency = {
            window = 0.05,
            overlay = 0.3,
            shadow = 0.5,
            disabled = 0.6
        },
        fonts = {
            default = Enum.Font.Gotham,
            mono = Enum.Font.RobotoMono,
            bold = Enum.Font.GothamBold
        },
        sizes = {
            text = 14,
            textSmall = 12,
            textLarge = 16,
            padding = 8,
            margin = 12,
            borderRadius = 6,
            shadowOffset = 2
        }
    },
    
    light = {
        name = "Light",
        colors = {
            primary = Color3.fromRGB(245, 245, 250),
            secondary = Color3.fromRGB(235, 235, 245),
            accent = Color3.fromRGB(50, 150, 255),
            success = Color3.fromRGB(50, 200, 100),
            warning = Color3.fromRGB(255, 150, 50),
            error = Color3.fromRGB(255, 80, 80),
            text = Color3.fromRGB(25, 25, 35),
            textSecondary = Color3.fromRGB(60, 60, 70),
            textMuted = Color3.fromRGB(120, 120, 130),
            border = Color3.fromRGB(200, 200, 210),
            shadow = Color3.fromRGB(0, 0, 0),
            background = Color3.fromRGB(255, 255, 255),
            surface = Color3.fromRGB(250, 250, 255),
            overlay = Color3.fromRGB(255, 255, 255)
        },
        transparency = {
            window = 0.02,
            overlay = 0.2,
            shadow = 0.7,
            disabled = 0.4
        },
        fonts = {
            default = Enum.Font.Gotham,
            mono = Enum.Font.RobotoMono,
            bold = Enum.Font.GothamBold
        },
        sizes = {
            text = 14,
            textSmall = 12,
            textLarge = 16,
            padding = 8,
            margin = 12,
            borderRadius = 6,
            shadowOffset = 2
        }
    },
    
    neon = {
        name = "Neon",
        colors = {
            primary = Color3.fromRGB(15, 15, 25),
            secondary = Color3.fromRGB(25, 25, 35),
            accent = Color3.fromRGB(0, 255, 150),
            success = Color3.fromRGB(50, 255, 100),
            warning = Color3.fromRGB(255, 200, 0),
            error = Color3.fromRGB(255, 50, 100),
            text = Color3.fromRGB(0, 255, 150),
            textSecondary = Color3.fromRGB(100, 255, 200),
            textMuted = Color3.fromRGB(50, 200, 150),
            border = Color3.fromRGB(0, 255, 150),
            shadow = Color3.fromRGB(0, 255, 150),
            background = Color3.fromRGB(5, 5, 15),
            surface = Color3.fromRGB(20, 20, 30),
            overlay = Color3.fromRGB(0, 0, 0)
        },
        transparency = {
            window = 0.1,
            overlay = 0.4,
            shadow = 0.3,
            disabled = 0.7
        },
        fonts = {
            default = Enum.Font.Code,
            mono = Enum.Font.RobotoMono,
            bold = Enum.Font.Code
        },
        sizes = {
            text = 14,
            textSmall = 12,
            textLarge = 16,
            padding = 10,
            margin = 15,
            borderRadius = 8,
            shadowOffset = 3
        }
    }
}

function Theme.new(themeName, settings)
    local self = setmetatable({}, Theme)
    self.settings = settings
    self.currentTheme = themeName or "dark"
    self.customThemes = {}
    self.callbacks = {}
    
    return self
end

function Theme:setTheme(themeName)
    if not THEMES[themeName] and not self.customThemes[themeName] then
        error("Theme not found: " .. tostring(themeName))
    end
    
    local oldTheme = self.currentTheme
    self.currentTheme = themeName
    
    -- Trigger callbacks
    for _, callback in ipairs(self.callbacks) do
        pcall(callback, themeName, oldTheme)
    end
    
    -- Update settings if available
    if self.settings then
        self.settings:set("theme", themeName)
    end
end

function Theme:getCurrentTheme()
    return THEMES[self.currentTheme] or self.customThemes[self.currentTheme]
end

function Theme:getColor(colorName)
    local theme = self:getCurrentTheme()
    return theme and theme.colors[colorName] or Color3.fromRGB(255, 255, 255)
end

function Theme:getTransparency(transparencyName)
    local theme = self:getCurrentTheme()
    return theme and theme.transparency[transparencyName] or 0
end

function Theme:getFont(fontName)
    local theme = self:getCurrentTheme()
    return theme and theme.fonts[fontName] or Enum.Font.Gotham
end

function Theme:getSize(sizeName)
    local theme = self:getCurrentTheme()
    return theme and theme.sizes[sizeName] or 14
end

function Theme:createCustomTheme(name, themeData)
    self.customThemes[name] = themeData
end

function Theme:getAvailableThemes()
    local themes = {}
    
    for name, theme in pairs(THEMES) do
        table.insert(themes, {name = name, displayName = theme.name})
    end
    
    for name, theme in pairs(self.customThemes) do
        table.insert(themes, {name = name, displayName = theme.name or name})
    end
    
    return themes
end

function Theme:onThemeChange(callback)
    table.insert(self.callbacks, callback)
end

-- UI Component Styling
function Theme:styleFrame(frame, variant)
    variant = variant or "primary"
    
    frame.BackgroundColor3 = self:getColor(variant)
    frame.BackgroundTransparency = self:getTransparency("window")
    frame.BorderSizePixel = 0
    
    -- Add corner rounding
    local corner = frame:FindFirstChild("UICorner") or Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, self:getSize("borderRadius"))
    corner.Parent = frame
    
    -- Add stroke
    local stroke = frame:FindFirstChild("UIStroke") or Instance.new("UIStroke")
    stroke.Color = self:getColor("border")
    stroke.Thickness = 1
    stroke.Transparency = 0.5
    stroke.Parent = frame
end

function Theme:styleTextLabel(label, variant)
    variant = variant or "text"
    
    label.TextColor3 = self:getColor(variant)
    label.Font = self:getFont("default")
    label.TextSize = self:getSize("text")
    label.BackgroundTransparency = 1
    label.BorderSizePixel = 0
end

function Theme:styleTextButton(button, variant)
    variant = variant or "accent"
    
    button.BackgroundColor3 = self:getColor(variant)
    button.BackgroundTransparency = self:getTransparency("window")
    button.TextColor3 = self:getColor("text")
    button.Font = self:getFont("default")
    button.TextSize = self:getSize("text")
    button.BorderSizePixel = 0
    
    -- Add corner rounding
    local corner = button:FindFirstChild("UICorner") or Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, self:getSize("borderRadius"))
    corner.Parent = button
    
    -- Add hover effects
    self:addHoverEffect(button, variant)
end

function Theme:styleTextBox(textBox)
    textBox.BackgroundColor3 = self:getColor("surface")
    textBox.BackgroundTransparency = self:getTransparency("window")
    textBox.TextColor3 = self:getColor("text")
    textBox.PlaceholderColor3 = self:getColor("textMuted")
    textBox.Font = self:getFont("mono")
    textBox.TextSize = self:getSize("text")
    textBox.BorderSizePixel = 0
    
    -- Add corner rounding
    local corner = textBox:FindFirstChild("UICorner") or Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, self:getSize("borderRadius"))
    corner.Parent = textBox
    
    -- Add stroke
    local stroke = textBox:FindFirstChild("UIStroke") or Instance.new("UIStroke")
    stroke.Color = self:getColor("border")
    stroke.Thickness = 1
    stroke.Transparency = 0.5
    stroke.Parent = textBox
end

function Theme:addHoverEffect(button, variant)
    variant = variant or "accent"
    local originalColor = self:getColor(variant)
    local hoverColor = Color3.new(
        math.min(originalColor.R + 0.1, 1),
        math.min(originalColor.G + 0.1, 1),
        math.min(originalColor.B + 0.1, 1)
    )
    
    button.MouseEnter:Connect(function()
        self:animateColor(button, "BackgroundColor3", hoverColor, 0.2)
    end)
    
    button.MouseLeave:Connect(function()
        self:animateColor(button, "BackgroundColor3", originalColor, 0.2)
    end)
end

function Theme:addShadow(frame)
    local shadow = frame:FindFirstChild("Shadow") or Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
    shadow.ImageColor3 = self:getColor("shadow")
    shadow.ImageTransparency = self:getTransparency("shadow")
    shadow.Size = UDim2.new(1, self:getSize("shadowOffset") * 2, 1, self:getSize("shadowOffset") * 2)
    shadow.Position = UDim2.new(0, -self:getSize("shadowOffset"), 0, -self:getSize("shadowOffset"))
    shadow.ZIndex = frame.ZIndex - 1
    shadow.Parent = frame.Parent
    
    return shadow
end

-- Animation System
function Theme:animateProperty(object, property, targetValue, duration, easingStyle)
    duration = duration or 0.3
    easingStyle = easingStyle or Enum.EasingStyle.Quad
    
    local tween = game:GetService("TweenService"):Create(
        object,
        TweenInfo.new(duration, easingStyle, Enum.EasingDirection.Out),
        {[property] = targetValue}
    )
    
    tween:Play()
    return tween
end

function Theme:animateColor(object, property, targetColor, duration)
    return self:animateProperty(object, property, targetColor, duration)
end

function Theme:animateSize(object, targetSize, duration)
    return self:animateProperty(object, "Size", targetSize, duration)
end

function Theme:animatePosition(object, targetPosition, duration)
    return self:animateProperty(object, "Position", targetPosition, duration)
end

function Theme:animateTransparency(object, targetTransparency, duration)
    return self:animateProperty(object, "BackgroundTransparency", targetTransparency, duration)
end

-- Responsive Design
function Theme:makeResponsive(container)
    local function updateLayout()
        local viewportSize = workspace.CurrentCamera.ViewportSize
        local scale = math.min(viewportSize.X / 1920, viewportSize.Y / 1080)
        
        -- Update text sizes
        for _, descendant in ipairs(container:GetDescendants()) do
            if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
                local baseSize = descendant:GetAttribute("BaseTextSize") or self:getSize("text")
                descendant.TextSize = math.max(10, baseSize * scale)
            end
        end
    end
    
    -- Initial update
    updateLayout()
    
    -- Update on viewport change
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
end

-- Theme Export/Import
function Theme:exportTheme(themeName)
    local theme = THEMES[themeName] or self.customThemes[themeName]
    if not theme then
        return nil
    end
    
    return game:GetService("HttpService"):JSONEncode(theme)
end

function Theme:importTheme(name, themeJson)
    local success, themeData = pcall(function()
        return game:GetService("HttpService"):JSONDecode(themeJson)
    end)
    
    if success and themeData then
        self:createCustomTheme(name, themeData)
        return true
    end
    
    return false
end

return Theme