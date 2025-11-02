--[[
    Ketamine Enhanced - Advanced UI Components
    Provides reusable, customizable UI components with modern design
]]--

local Components = {}

-- Component Base Class
local Component = {}
Component.__index = Component

function Component.new(name, parent, theme)
    local self = setmetatable({}, Component)
    self.name = name
    self.parent = parent
    self.theme = theme
    self.element = nil
    self.children = {}
    self.events = {}
    self.visible = true
    self.enabled = true
    
    return self
end

function Component:createElement(className, properties)
    self.element = Instance.new(className)
    
    if properties then
        for property, value in pairs(properties) do
            self.element[property] = value
        end
    end
    
    if self.parent then
        if type(self.parent) == "userdata" then
            self.element.Parent = self.parent
        else
            self.element.Parent = self.parent.element
        end
    end
    
    return self.element
end

function Component:addChild(child)
    table.insert(self.children, child)
    child.parent = self
    if child.element and self.element then
        child.element.Parent = self.element
    end
end

function Component:removeChild(child)
    for i, c in ipairs(self.children) do
        if c == child then
            table.remove(self.children, i)
            if child.element then
                child.element:Destroy()
            end
            break
        end
    end
end

function Component:setVisible(visible)
    self.visible = visible
    if self.element then
        self.element.Visible = visible
    end
end

function Component:setEnabled(enabled)
    self.enabled = enabled
    if self.element and self.element:IsA("GuiButton") then
        self.element.Interactable = enabled
    end
end

function Component:destroy()
    for _, child in ipairs(self.children) do
        child:destroy()
    end
    
    for _, connection in ipairs(self.events) do
        connection:Disconnect()
    end
    
    if self.element then
        self.element:Destroy()
    end
end

-- Window Component
Components.Window = setmetatable({}, {__index = Component})
Components.Window.__index = Components.Window

function Components.Window.new(title, theme, settings)
    local self = setmetatable(Component.new("Window", nil, theme), Components.Window)
    self.title = title or "Ketamine Enhanced"
    self.settings = settings
    self.minimized = false
    self.dragging = false
    self.resizing = false
    
    self:create()
    return self
end

function Components.Window:create()
    -- Main ScreenGui
    self.screenGui = Instance.new("ScreenGui")
    self.screenGui.Name = "KetamineEnhanced"
    self.screenGui.ResetOnSpawn = false
    self.screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main Window Frame
    self:createElement("Frame", {
        Name = "MainWindow",
        Size = UDim2.new(0, 900, 0, 600),
        Position = UDim2.new(0.5, -450, 0.5, -300),
        BackgroundTransparency = 1,
        Parent = self.screenGui
    })
    
    -- Shadow
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
    shadow.ImageColor3 = self.theme:getColor("shadow")
    shadow.ImageTransparency = self.theme:getTransparency("shadow")
    shadow.Size = UDim2.new(1, 20, 1, 20)
    shadow.Position = UDim2.new(0, -10, 0, -10)
    shadow.ZIndex = self.element.ZIndex - 1
    shadow.Parent = self.element
    
    -- Main Content
    self.content = Instance.new("Frame")
    self.content.Name = "Content"
    self.content.Size = UDim2.new(1, 0, 1, 0)
    self.content.Position = UDim2.new(0, 0, 0, 0)
    self.content.Parent = self.element
    
    self.theme:styleFrame(self.content, "primary")
    
    -- Title Bar
    self.titleBar = Instance.new("Frame")
    self.titleBar.Name = "TitleBar"
    self.titleBar.Size = UDim2.new(1, 0, 0, 40)
    self.titleBar.Position = UDim2.new(0, 0, 0, 0)
    self.titleBar.Parent = self.content
    
    self.theme:styleFrame(self.titleBar, "secondary")
    
    -- Title Label
    self.titleLabel = Instance.new("TextLabel")
    self.titleLabel.Name = "Title"
    self.titleLabel.Text = self.title
    self.titleLabel.Size = UDim2.new(1, -100, 1, 0)
    self.titleLabel.Position = UDim2.new(0, 15, 0, 0)
    self.titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    self.titleLabel.Parent = self.titleBar
    
    self.theme:styleTextLabel(self.titleLabel, "text")
    
    -- Control Buttons
    self:createControlButtons()
    
    -- Content Area
    self.contentArea = Instance.new("Frame")
    self.contentArea.Name = "ContentArea"
    self.contentArea.Size = UDim2.new(1, 0, 1, -40)
    self.contentArea.Position = UDim2.new(0, 0, 0, 40)
    self.contentArea.BackgroundTransparency = 1
    self.contentArea.Parent = self.content
    
    -- Make draggable
    self:makeDraggable()
    
    -- Make resizable
    self:makeResizable()
    
    -- Set parent
    self.screenGui.Parent = game:GetService("CoreGui")
end

function Components.Window:createControlButtons()
    local buttonSize = UDim2.new(0, 30, 0, 30)
    local buttonY = UDim2.new(0, 5, 0, 5)
    
    -- Close Button
    self.closeButton = Instance.new("TextButton")
    self.closeButton.Name = "Close"
    self.closeButton.Text = "×"
    self.closeButton.Size = buttonSize
    self.closeButton.Position = UDim2.new(1, -35, 0, 5)
    self.closeButton.Parent = self.titleBar
    
    self.theme:styleTextButton(self.closeButton, "error")
    
    self.closeButton.Activated:Connect(function()
        self:close()
    end)
    
    -- Minimize Button
    self.minimizeButton = Instance.new("TextButton")
    self.minimizeButton.Name = "Minimize"
    self.minimizeButton.Text = "−"
    self.minimizeButton.Size = buttonSize
    self.minimizeButton.Position = UDim2.new(1, -70, 0, 5)
    self.minimizeButton.Parent = self.titleBar
    
    self.theme:styleTextButton(self.minimizeButton, "warning")
    
    self.minimizeButton.Activated:Connect(function()
        self:toggleMinimize()
    end)
end

function Components.Window:makeDraggable()
    local dragStart = nil
    local startPos = nil
    
    self.titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.dragging = true
            dragStart = input.Position
            startPos = self.element.Position
        end
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if self.dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            self.element.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    game:GetService("UserInputService").InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.dragging = false
        end
    end)
end

function Components.Window:makeResizable()
    -- Add resize handle
    local resizeHandle = Instance.new("Frame")
    resizeHandle.Name = "ResizeHandle"
    resizeHandle.Size = UDim2.new(0, 20, 0, 20)
    resizeHandle.Position = UDim2.new(1, -20, 1, -20)
    resizeHandle.BackgroundColor3 = self.theme:getColor("border")
    resizeHandle.BackgroundTransparency = 0.5
    resizeHandle.Parent = self.content
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = resizeHandle
    
    -- Resize logic
    local resizeStart = nil
    local startSize = nil
    
    resizeHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.resizing = true
            resizeStart = input.Position
            startSize = self.element.Size
        end
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if self.resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - resizeStart
            local newSize = UDim2.new(
                0,
                math.max(400, startSize.X.Offset + delta.X),
                0,
                math.max(300, startSize.Y.Offset + delta.Y)
            )
            self.element.Size = newSize
        end
    end)
    
    game:GetService("UserInputService").InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self.resizing = false
        end
    end)
end

function Components.Window:toggleMinimize()
    self.minimized = not self.minimized
    
    local targetSize = self.minimized and 
        UDim2.new(0, self.element.Size.X.Offset, 0, 40) or
        UDim2.new(0, self.element.Size.X.Offset, 0, 600)
    
    self.theme:animateSize(self.element, targetSize, 0.3)
    self.contentArea.Visible = not self.minimized
end

function Components.Window:close()
    self:destroy()
end

-- Button Component
Components.Button = setmetatable({}, {__index = Component})
Components.Button.__index = Components.Button

function Components.Button.new(text, parent, theme, onClick)
    local self = setmetatable(Component.new("Button", parent, theme), Components.Button)
    self.text = text or "Button"
    self.onClick = onClick
    
    self:create()
    return self
end

function Components.Button:create()
    self:createElement("TextButton", {
        Name = self.name,
        Text = self.text,
        Size = UDim2.new(0, 100, 0, 30),
        Position = UDim2.new(0, 0, 0, 0)
    })
    
    self.theme:styleTextButton(self.element, "accent")
    
    if self.onClick then
        self.element.Activated:Connect(self.onClick)
    end
end

function Components.Button:setText(text)
    self.text = text
    if self.element then
        self.element.Text = text
    end
end

-- Input Component
Components.Input = setmetatable({}, {__index = Component})
Components.Input.__index = Components.Input

function Components.Input.new(placeholder, parent, theme, onChange)
    local self = setmetatable(Component.new("Input", parent, theme), Components.Input)
    self.placeholder = placeholder or ""
    self.onChange = onChange
    
    self:create()
    return self
end

function Components.Input:create()
    self:createElement("TextBox", {
        Name = self.name,
        PlaceholderText = self.placeholder,
        Text = "",
        Size = UDim2.new(0, 200, 0, 30),
        Position = UDim2.new(0, 0, 0, 0),
        ClearTextOnFocus = false
    })
    
    self.theme:styleTextBox(self.element)
    
    if self.onChange then
        self.element:GetPropertyChangedSignal("Text"):Connect(function()
            self.onChange(self.element.Text)
        end)
    end
end

function Components.Input:getValue()
    return self.element and self.element.Text or ""
end

function Components.Input:setValue(value)
    if self.element then
        self.element.Text = tostring(value)
    end
end

-- List Component
Components.List = setmetatable({}, {__index = Component})
Components.List.__index = Components.List

function Components.List.new(parent, theme)
    local self = setmetatable(Component.new("List", parent, theme), Components.List)
    self.items = {}
    
    self:create()
    return self
end

function Components.List:create()
    self:createElement("ScrollingFrame", {
        Name = self.name,
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 8,
        BorderSizePixel = 0,
        TopImage = "",
        MidImage = "",
        BottomImage = ""
    })
    
    self.theme:styleFrame(self.element, "surface")
    
    -- Layout
    self.layout = Instance.new("UIListLayout")
    self.layout.SortOrder = Enum.SortOrder.LayoutOrder
    self.layout.Padding = UDim.new(0, 2)
    self.layout.Parent = self.element
    
    -- Update canvas size when layout changes
    self.layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        self.element.CanvasSize = UDim2.new(0, 0, 0, self.layout.AbsoluteContentSize.Y)
    end)
end

function Components.List:addItem(text, data, onClick)
    local item = Instance.new("TextButton")
    item.Name = "Item" .. (#self.items + 1)
    item.Text = text
    item.Size = UDim2.new(1, -10, 0, 25)
    item.Position = UDim2.new(0, 5, 0, 0)
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.LayoutOrder = #self.items + 1
    item.Parent = self.element
    
    self.theme:styleTextButton(item, "surface")
    
    if onClick then
        item.Activated:Connect(function()
            onClick(data, item)
        end)
    end
    
    table.insert(self.items, {
        element = item,
        text = text,
        data = data
    })
    
    return item
end

function Components.List:clear()
    for _, item in ipairs(self.items) do
        item.element:Destroy()
    end
    self.items = {}
end

function Components.List:removeItem(index)
    if self.items[index] then
        self.items[index].element:Destroy()
        table.remove(self.items, index)
        
        -- Update layout orders
        for i, item in ipairs(self.items) do
            item.element.LayoutOrder = i
        end
    end
end

-- Tab Component
Components.TabContainer = setmetatable({}, {__index = Component})
Components.TabContainer.__index = Components.TabContainer

function Components.TabContainer.new(parent, theme)
    local self = setmetatable(Component.new("TabContainer", parent, theme), Components.TabContainer)
    self.tabs = {}
    self.activeTab = nil
    
    self:create()
    return self
end

function Components.TabContainer:create()
    self:createElement("Frame", {
        Name = self.name,
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1
    })
    
    -- Tab Bar
    self.tabBar = Instance.new("Frame")
    self.tabBar.Name = "TabBar"
    self.tabBar.Size = UDim2.new(1, 0, 0, 35)
    self.tabBar.Position = UDim2.new(0, 0, 0, 0)
    self.tabBar.Parent = self.element
    
    self.theme:styleFrame(self.tabBar, "secondary")
    
    -- Tab Bar Layout
    self.tabLayout = Instance.new("UIListLayout")
    self.tabLayout.FillDirection = Enum.FillDirection.Horizontal
    self.tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    self.tabLayout.Parent = self.tabBar
    
    -- Content Area
    self.contentArea = Instance.new("Frame")
    self.contentArea.Name = "ContentArea"
    self.contentArea.Size = UDim2.new(1, 0, 1, -35)
    self.contentArea.Position = UDim2.new(0, 0, 0, 35)
    self.contentArea.BackgroundTransparency = 1
    self.contentArea.Parent = self.element
end

function Components.TabContainer:addTab(name, content)
    local tabButton = Instance.new("TextButton")
    tabButton.Name = "Tab" .. name
    tabButton.Text = name
    tabButton.Size = UDim2.new(0, 100, 1, 0)
    tabButton.LayoutOrder = #self.tabs + 1
    tabButton.Parent = self.tabBar
    
    self.theme:styleTextButton(tabButton, "surface")
    
    local tabContent = Instance.new("Frame")
    tabContent.Name = "Content" .. name
    tabContent.Size = UDim2.new(1, 0, 1, 0)
    tabContent.Position = UDim2.new(0, 0, 0, 0)
    tabContent.BackgroundTransparency = 1
    tabContent.Visible = false
    tabContent.Parent = self.contentArea
    
    if content then
        content.Parent = tabContent
    end
    
    tabButton.Activated:Connect(function()
        self:setActiveTab(name)
    end)
    
    local tab = {
        name = name,
        button = tabButton,
        content = tabContent
    }
    
    table.insert(self.tabs, tab)
    
    -- Set as active if first tab
    if #self.tabs == 1 then
        self:setActiveTab(name)
    end
    
    return tabContent
end

function Components.TabContainer:setActiveTab(name)
    for _, tab in ipairs(self.tabs) do
        local isActive = tab.name == name
        tab.content.Visible = isActive
        
        if isActive then
            self.theme:styleTextButton(tab.button, "accent")
            self.activeTab = tab
        else
            self.theme:styleTextButton(tab.button, "surface")
        end
    end
end

function Components.TabContainer:getActiveTab()
    return self.activeTab
end

return Components