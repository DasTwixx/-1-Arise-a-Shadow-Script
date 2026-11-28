local queuedLoad = false
if getgenv then
    queuedLoad = getgenv().HushQueuedLoad == true
    getgenv().HushQueuedLoad = nil
    if getgenv().HushKillNextLoad then
        getgenv().HushKillNextLoad = nil
        if queuedLoad then return end
    end
end
if getgenv and getgenv().HushCleanup then
    pcall(getgenv().HushCleanup)
    getgenv().HushCleanup = nil
end
local THEME = {
    Accent = Color3.fromRGB(160, 110, 255),
    AccentSoft = Color3.fromRGB(190, 150, 255),
    Main = Color3.fromRGB(18, 15, 24),
    Sidebar = Color3.fromRGB(25, 21, 34),
    Panel = Color3.fromRGB(42, 36, 54),
    PanelHover = Color3.fromRGB(58, 50, 74),
    Text = Color3.fromRGB(245, 242, 255),
    Muted = Color3.fromRGB(170, 160, 190),
    Danger = Color3.fromRGB(255, 78, 100),
}
local killed = false
local killAll
local hideGuiBtn
local mainGui, tooltipGui, tooltipLabel
local function replaceLiteral(src, old, new)
    local startAt, endAt = string.find(src, old, 1, true)
    if not startAt then
        warn(("[Hush] Flux patch skipped: %s"):format(old:sub(1, 48)))
        return src
    end
    return src:sub(1, startAt - 1) .. new .. src:sub(endAt + 1)
end
local function replaceAllLiteral(src, old, new)
    local parts, pos = {}, 1
    while true do
        local startAt, endAt = string.find(src, old, pos, true)
        if not startAt then
            parts[#parts + 1] = src:sub(pos)
            break
        end
        parts[#parts + 1] = src:sub(pos, startAt - 1)
        parts[#parts + 1] = new
        pos = endAt + 1
    end
    return table.concat(parts)
end
local FLUX_URL =
    "https://raw.githubusercontent.com/ro0ti/Roblox-Scripting-UI/refs/heads/main/Flux%20Lib/Flux%20Lib%20Source.lua"
local fluxSource = game:HttpGet(FLUX_URL)
fluxSource = fluxSource:gsub("\r\n", "\n")
fluxSource = replaceLiteral(
    fluxSource,
    "local PresetColor = Color3.fromRGB(66, 134, 255)",
    "local PresetColor = Color3.fromRGB(160, 110, 255)"
)
fluxSource = replaceLiteral(fluxSource, "while wait() do", "while false do")
fluxSource = replaceLiteral(fluxSource, "TabIcon.ImageTransparency = .3", "TabIcon.ImageTransparency = 0")
fluxSource = replaceLiteral(
    fluxSource,
    "\tlocal uitoggled = false\n\tUserInputService.InputBegan:Connect(\n\t\tfunction(io, p)\n\t\t\tif io.KeyCode == CloseBind then\n\t\t\t\tif uitoggled == false then\n\t\t\t\t\tMainFrame:TweenSize(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .6, true)\n\t\t\t\t\tuitoggled = true\n\t\t\t\t\twait(.5)\n\t\t\t\t\tFluxLib.Enabled = false\n\t\t\t\telse\n\t\t\t\t\tMainFrame:TweenSize(UDim2.new(0, 706, 0, 484), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .6, true)\n\t\t\t\t\tFluxLib.Enabled = true\n\t\t\t\t\tuitoggled = false\n\t\t\t\tend\n\t\t\tend\n\t\tend\n\t)\n\t\n",
    '\tlocal uitoggled = false\n\tUserInputService.InputBegan:Connect(\n\t\tfunction(io, p)\n\t\t\tlocal ToggleKey = (getgenv and getgenv().HushToggleKey) or CloseBind\n\t\t\tif io.KeyCode == ToggleKey then\n\t\t\t\tlocal Gui = game.CoreGui:FindFirstChild("FluxLib")\n\t\t\t\tlocal hidden = getgenv and getgenv().HushGuiHidden == true\n\t\t\t\tif hidden then\n\t\t\t\t\tMainFrame:TweenSize(UDim2.new(0, 706, 0, 484), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .6, true)\n\t\t\t\t\tFluxLib.Enabled = true\n\t\t\t\t\tif Gui then Gui.Enabled = true end\n\t\t\t\t\tuitoggled = false\n\t\t\t\t\tif getgenv then getgenv().HushGuiHidden = false end\n\t\t\t\telseif uitoggled == false then\n\t\t\t\t\tMainFrame:TweenSize(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .6, true)\n\t\t\t\t\tuitoggled = true\n\t\t\t\t\twait(.5)\n\t\t\t\t\tFluxLib.Enabled = false\n\t\t\t\t\tif Gui then Gui.Enabled = false end\n\t\t\t\t\tif getgenv then getgenv().HushGuiHidden = true end\n\t\t\t\telse\n\t\t\t\t\tMainFrame:TweenSize(UDim2.new(0, 706, 0, 484), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .6, true)\n\t\t\t\t\tFluxLib.Enabled = true\n\t\t\t\t\tif Gui then Gui.Enabled = true end\n\t\t\t\t\tuitoggled = false\n\t\t\t\t\tif getgenv then getgenv().HushGuiHidden = false end\n\t\t\t\tend\n\t\t\tend\n\t\tend\n\t)\n\t\n'
)
for _, pair in ipairs({
    { "Color3.fromRGB(50, 53, 59)", "Color3.fromRGB(18, 15, 24)" },
    { "Color3.fromRGB(47, 49, 54)", "Color3.fromRGB(25, 21, 34)" },
    { "Color3.fromRGB(64, 68, 75)", "Color3.fromRGB(42, 36, 54)" },
    { "Color3.fromRGB(86, 86, 86)", "Color3.fromRGB(58, 50, 74)" },
    { "Color3.fromRGB(226, 227, 227)", "Color3.fromRGB(62, 54, 80)" },
    { "Color3.fromRGB(235, 234, 235)", "Color3.fromRGB(55, 47, 70)" },
    { "Color3.fromRGB(211, 211, 211)", "Color3.fromRGB(110, 100, 135)" },
    { "Color3.fromRGB(71, 76, 84)", "Color3.fromRGB(160, 110, 255)" },
    { "Color3.fromRGB(41, 42, 48)", "Color3.fromRGB(160, 110, 255)" },
    { "Color3.fromRGB(15, 15, 15)", "Color3.fromRGB(12, 10, 18)" },
}) do
    fluxSource = replaceAllLiteral(fluxSource, pair[1], pair[2])
end
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n\t\tend\n\t\tfunction ContainerContent:Toggle(text, desc,default, callback)",
    "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n"
        .. "\t\t\tlocal ButtonFunc = { AbsoluteObject = Button }\n"
        .. "\t\t\tfunction ButtonFunc:SetText(value)\n"
        .. '\t\t\t\tTitle.Text = tostring(value or "")\n'
        .. "\t\t\tend\n"
        .. "\t\t\treturn ButtonFunc\n"
        .. "\t\tend\n"
        .. "\t\tfunction ContainerContent:Toggle(text, desc,default, callback)"
)
local toggleStart = string.find(fluxSource, "\t\t\tToggle.MouseButton1Click:Connect(function()", 1, true)
local toggleEnd = toggleStart
    and string.find(fluxSource, "\t\t\tArrowBtn.MouseButton1Click:Connect(function()", toggleStart, true)
if toggleStart and toggleEnd then
    local applyToggle = "\t\t\tlocal function applyToggle(state)\n"
        .. "\t\t\t\tif Toggled == state then\n\t\t\t\t\treturn\n\t\t\t\tend\n"
        .. "\t\t\t\tif state then\n"
        .. "\t\t\t\t\tToggleCircle:TweenPosition(UDim2.new(0.37, 0,-0.273, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .3, true)\n"
        .. "\t\t\t\t\tTweenService:Create(ToggleCircle, TweenInfo.new(.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 =PresetColor}):Play()\n"
        .. "\t\t\t\telse\n"
        .. "\t\t\t\t\tToggleCircle:TweenPosition(UDim2.new(0, 0,-0.273, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .3, true)\n"
        .. "\t\t\t\t\tTweenService:Create(ToggleCircle, TweenInfo.new(.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(255,255,255)}):Play()\n"
        .. "\t\t\t\tend\n"
        .. "\t\t\t\tToggled = state\n"
        .. "\t\t\t\tpcall(callback, Toggled)\n"
        .. "\t\t\tend\n"
        .. "\t\t\tToggle.MouseButton1Click:Connect(function()\n\t\t\t\tapplyToggle(not Toggled)\n\t\t\tend)\n\t\t\t\n"
    fluxSource = fluxSource:sub(1, toggleStart - 1) .. applyToggle .. fluxSource:sub(toggleEnd)
end
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\t\tToggleCircle:TweenPosition(UDim2.new(0.37, 0,-0.273, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .3, true)\n"
        .. "\t\t\t\tTweenService:Create(\n"
        .. "\t\t\t\t\tToggleCircle,\n"
        .. "\t\t\t\t\tTweenInfo.new(.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),\n"
        .. "\t\t\t\t\t{BackgroundColor3 =PresetColor}\n"
        .. "\t\t\t\t):Play()\n"
        .. "\t\t\t\tToggled = not Toggled\n"
        .. "\t\t\t\tpcall(callback, Toggled)\n"
        .. "\t\t\tend\n"
        .. "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n"
        .. "\t\tend\n"
        .. "\t\t\n"
        .. "\t\tfunction ContainerContent:Slider(text,desc,min,max,start,callback)",
    "\t\t\t\tapplyToggle(true)\n"
        .. "\t\t\tend\n"
        .. "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n"
        .. "\t\t\tlocal ToggleFunc = { AbsoluteObject = Toggle }\n"
        .. "\t\t\tfunction ToggleFunc:SetState(value)\n"
        .. "\t\t\t\tapplyToggle(value == true)\n"
        .. "\t\t\tend\n"
        .. "\t\t\tfunction ToggleFunc:SetText(value)\n"
        .. '\t\t\t\tTitle.Text = tostring(value or "")\n'
        .. "\t\t\tend\n"
        .. "\t\t\treturn ToggleFunc\n"
        .. "\t\tend\n"
        .. "\t\t\n"
        .. "\t\tfunction ContainerContent:Slider(text,desc,min,max,start,callback)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\tfunction SliderFunc:Change(tochange)",
    "\t\t\tSliderFunc.AbsoluteObject = Slider\n"
        .. "\t\t\tfunction SliderFunc:Set(value)\n"
        .. "\t\t\t\tself:Change(value)\n"
        .. "\t\t\tend\n"
        .. "\t\t\tfunction SliderFunc:Change(tochange)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n\t\tend\n\t\tfunction ContainerContent:Textbox(text,desc,disapper,callback)",
    "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n"
        .. "\t\t\tlocal LabelFunc = { AbsoluteObject = Label }\n"
        .. "\t\t\tfunction LabelFunc:SetText(value)\n"
        .. '\t\t\t\tTitle.Text = tostring(value or "")\n'
        .. "\t\t\tend\n"
        .. "\t\t\treturn LabelFunc\n"
        .. "\t\tend\n"
        .. "\t\tfunction ContainerContent:Textbox(text,desc,disapper,callback)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "function ContainerContent:Dropdown(text,list,callback)",
    "function ContainerContent:Dropdown(text,list,callback,selected)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\tlocal Selected = text",
    '\t\t\tlocal Selected = selected or text\n\t\t\tlocal SelectedValue = Instance.new("TextLabel")'
)
fluxSource = replaceLiteral(
    fluxSource,
    '\t\t\tArrowIco.ImageTransparency = .3\n\n\t\t\tDropItemHolder.Name = "DropItemHolder"',
    "\t\t\tArrowIco.ImageTransparency = .3\n"
        .. '\t\t\tSelectedValue.Name = "SelectedValue"\n'
        .. "\t\t\tSelectedValue.Parent = Dropdown\n"
        .. "\t\t\tSelectedValue.BackgroundTransparency = 1\n"
        .. "\t\t\tSelectedValue.Font = Enum.Font.Gotham\n"
        .. "\t\t\tSelectedValue.Position = UDim2.new(0.52, 0, 0, 0)\n"
        .. "\t\t\tSelectedValue.Size = UDim2.new(0.42, 0, 1, 0)\n"
        .. "\t\t\tSelectedValue.Text = Selected\n"
        .. "\t\t\tSelectedValue.TextColor3 = Color3.fromRGB(190, 150, 255)\n"
        .. "\t\t\tSelectedValue.TextSize = 15\n"
        .. "\t\t\tSelectedValue.TextTransparency = 0.25\n"
        .. "\t\t\tSelectedValue.TextXAlignment = Enum.TextXAlignment.Right\n\n"
        .. '\t\t\tDropItemHolder.Name = "DropItemHolder"'
)
fluxSource = replaceAllLiteral(
    fluxSource,
    "\t\t\t\t\tTitle.Text = Selected",
    "\t\t\t\t\tTitle.Text = text\n\t\t\t\t\tSelectedValue.Text = Selected"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\t\tItem.MouseButton1Click:Connect(function()\n\t\t\t\t\tpcall(callback, v)\n\t\t\t\t\tTitle.Text = text",
    "\t\t\t\tItem.MouseButton1Click:Connect(function()\n\t\t\t\t\tpcall(callback, v)\n\t\t\t\t\tTitle.Text = text\n\t\t\t\t\tSelectedValue.Text = tostring(v)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\tfunction DropFunc:Add(addtext)",
    "\t\t\tDropFunc.AbsoluteObject = Dropdown\n" .. "\t\t\tfunction DropFunc:Add(addtext)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "function ContainerContent:Textbox(text,desc,disapper,callback)",
    "function ContainerContent:Textbox(text,desc,disapper,callback,preset,placeholder)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\t\tfunction(ep)\n"
        .. "\t\t\t\t\tif ep then\n"
        .. "\t\t\t\t\t\tif #TextBox.Text > 0 then\n"
        .. "\t\t\t\t\t\t\tpcall(callback, TextBox.Text)\n"
        .. "\t\t\t\t\t\t\tif disapper then\n"
        .. '\t\t\t\t\t\t\t\tTextBox.Text = ""\n'
        .. "\t\t\t\t\t\t\tend\n"
        .. "\t\t\t\t\t\tend\n"
        .. "\t\t\t\t\tend\n"
        .. "\t\t\t\tend",
    "\t\t\t\tfunction(ep)\n"
        .. "\t\t\t\t\tif ep then\n"
        .. "\t\t\t\t\t\tpcall(callback, TextBox.Text)\n"
        .. "\t\t\t\t\t\tif disapper then\n"
        .. '\t\t\t\t\t\t\tTextBox.Text = ""\n'
        .. "\t\t\t\t\t\tend\n"
        .. "\t\t\t\t\tend\n"
        .. "\t\t\t\tend"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\tTextBox.Parent = TextboxFrame\n"
        .. "\t\t\tTextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)\n"
        .. "\t\t\tTextBox.BackgroundTransparency = 1.000\n"
        .. "\t\t\tTextBox.Size = UDim2.new(0, 161, 0, 26)\n"
        .. "\t\t\tTextBox.Font = Enum.Font.Gotham\n"
        .. '\t\t\tTextBox.Text = ""',
    "\t\t\tTextBox.Parent = TextboxFrame\n"
        .. "\t\t\tTextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)\n"
        .. "\t\t\tTextBox.BackgroundTransparency = 1.000\n"
        .. "\t\t\tTextBox.Size = UDim2.new(0, 161, 0, 26)\n"
        .. "\t\t\tTextBox.Font = Enum.Font.Gotham\n"
        .. '\t\t\tTextBox.Text = preset or ""'
        .. "\t\t\tpcall(function()\n"
        .. '\t\t\t\tTextBox.PlaceholderText = placeholder or ""\n'
        .. "\t\t\t\tTextBox.PlaceholderColor3 = Color3.fromRGB(110, 100, 135)\n"
        .. "\t\t\tend)"
)
fluxSource = replaceLiteral(
    fluxSource,
    "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n\t\tend\n\t\tfunction ContainerContent:Bind(text,presetbind,callback)",
    "\t\t\tContainer.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y)\n"
        .. "\t\t\tlocal TextboxFunc = { AbsoluteObject = Textbox }\n"
        .. "\t\t\tfunction TextboxFunc:Set(value)\n"
        .. '\t\t\t\tTextBox.Text = tostring(value or "")\n'
        .. "\t\t\tend\n"
        .. "\t\t\treturn TextboxFunc\n"
        .. "\t\tend\n"
        .. "\t\tfunction ContainerContent:Bind(text,presetbind,callback)"
)
fluxSource = replaceAllLiteral(
    fluxSource,
    "MainFrame:TweenSize(UDim2.new(0, 706, 0, 484), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .6, true)",
    "TweenService:Create(MainFrame, TweenInfo.new(.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0, 706, 0, 484)}):Play()"
)
fluxSource = replaceAllLiteral(
    fluxSource,
    "MainFrame:TweenSize(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, .6, true)",
    "TweenService:Create(MainFrame, TweenInfo.new(.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0, 0, 0, 0)}):Play()"
)
local Flux = loadstring(fluxSource)()
local Tabs = Flux:Window("Hush Script", "Flux UI · Hush", THEME.Accent, Enum.KeyCode.Delete)
local function styleWindow()
    mainGui = game.CoreGui:FindFirstChild("FluxLib")
    local gui = mainGui
    if not gui then return end
    local main = gui:FindFirstChild("MainFrame")
    if main then
        main.BackgroundColor3 = THEME.Main
        local stroke = main:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
        stroke.Color = THEME.Accent
        stroke.Transparency = 0.85
        stroke.Parent = main
    end
    local left = main and main:FindFirstChild("LeftFrame")
    if left then
        left.BackgroundColor3 = THEME.Sidebar
        local title = left:FindFirstChild("Title")
        if title then title.TextColor3 = THEME.Accent end
        local bottom = left:FindFirstChild("BottomText")
        if bottom then bottom.TextColor3 = THEME.Muted end
        local glow = left:FindFirstChild("GlowTabHolder")
        if glow then glow.ImageColor3 = THEME.Main end
    end
    for _, object in ipairs(gui:GetDescendants()) do
        if object.Name == "Description" and object:IsA("TextLabel") then
            object.TextColor3 = THEME.Muted
        elseif object.Name == "SelectedValue" and object:IsA("TextLabel") then
            object.TextColor3 = THEME.AccentSoft
        elseif object.Name == "TabIcon" and object:IsA("ImageLabel") then
            object.ImageColor3 = Color3.new(1, 1, 1)
        elseif object:IsA("ScrollingFrame") then
            object.ScrollBarImageColor3 = THEME.Accent
        end
        if
            object.Name == "Button"
            or object.Name == "Toggle"
            or object.Name == "Slider"
            or object.Name == "Dropdown"
            or object.Name == "Textbox"
            or object.Name == "Label"
        then
            if object:IsA("GuiObject") and not object:FindFirstChildOfClass("UIStroke") then
                local stroke = Instance.new("UIStroke")
                stroke.Color = THEME.Accent
                stroke.Transparency = 0.88
                stroke.Parent = object
            end
        end
    end
end
styleWindow()
local function setGuiHidden(hide)
    if not mainGui then return end
    mainGui.Enabled = not hide
    if getgenv then getgenv().HushGuiHidden = hide == true end
    if hideGuiBtn then pcall(function() hideGuiBtn:SetText(hide and "Show GUI" or "Hide GUI") end) end
end
local function addTab(name, icon)
    local tab = Tabs:Tab(name, icon)
    local gui = game.CoreGui:FindFirstChild("FluxLib")
    local folder = gui and gui:FindFirstChild("MainFrame")
    folder = folder and folder:FindFirstChild("ContainerFolder")
    local children = folder and folder:GetChildren() or {}
    tab.Container = children[#children]
    return tab
end
local FarmTab = addTab("Farming", "rbxthumb://type=Asset&id=7246622305&w=150&h=150")
local ShadowsTab = addTab("Shadows", "rbxthumb://type=Asset&id=17460601407&w=150&h=150")
local PlayerTab = addTab("Player", "rbxthumb://type=Asset&id=18155310801&w=150&h=150")
local PerfTab = addTab("Performance", "rbxthumb://type=Asset&id=11385220714&w=150&h=150")
local StatsTab = addTab("Stats", "rbxthumb://type=Asset&id=7111475917&w=150&h=150")
local SettingsTab = addTab("Settings", "rbxthumb://type=Asset&id=11385220714&w=150&h=150")
local function makeSection(tab, title)
    local header = tab:Label("◆ " .. tostring(title))
    local object = header and header.AbsoluteObject
    if object then
        object.BackgroundColor3 = THEME.Main
        local label = object:FindFirstChild("Title")
        if label then
            label.TextColor3 = THEME.Accent
            label.TextSize = 15
        end
    end
    local section = { tab = tab, container = tab.Container }
    function section:_resize_tab()
        local layout = self.container and self.container:FindFirstChild("ContainerLayout")
        self.container.CanvasSize = UDim2.new(0, 0, 0, layout and layout.AbsoluteContentSize.Y or 0)
    end
    function section:object(className, properties)
        local instance = Instance.new(className)
        for key, value in pairs(properties or {}) do
            instance[key] = value
        end
        instance.Parent = self.container
        return instance
    end
    function section:Button(def)
        return self.tab:Button(def.Name or "", " ", def.Callback or function() end)
    end
    function section:Toggle(def)
        return self.tab:Toggle(def.Name or "", " ", def.StartingState == true, def.Callback or function() end)
    end
    function section:Slider(def)
        return self.tab:Slider(
            def.Name or "",
            " ",
            def.Min or 0,
            def.Max or 1,
            def.Default or def.Min or 0,
            def.Callback or function() end
        )
    end
    function section:Dropdown(def)
        return self.tab:Dropdown(
            def.Name or "",
            def.Items or {},
            def.Callback or function() end,
            def.StartingText or def.Name or ""
        )
    end
    function section:Textbox(def)
        return self.tab:Textbox(
            def.Name or "",
            " ",
            false,
            def.Callback or function() end,
            def.Preset or "",
            def.Placeholder or ""
        )
    end
    function section:Label(def) return self.tab:Label(type(def) == "string" and def or (def and def.Name) or "") end
    return section
end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local canSave = readfile and writefile and isfile
local SAVE_FILE = "HushSettings.json"
local saved = {}
if getgenv and type(getgenv().HushSettings) == "table" then
    saved = getgenv().HushSettings
elseif canSave and isfile(SAVE_FILE) then
    pcall(function()
        local decoded = HttpService:JSONDecode(readfile(SAVE_FILE))
        if type(decoded) == "table" then saved = decoded end
    end)
end
saved.toggles = type(saved.toggles) == "table" and saved.toggles or {}
if saved.toggles.antiAFK == nil then saved.toggles.antiAFK = true end
if saved.toggles.resumeFarmOnLoad == nil then saved.toggles.resumeFarmOnLoad = false end
if saved.toggles.showStats == nil then saved.toggles.showStats = true end
if saved.toggles.autoTrain == nil then saved.toggles.autoTrain = false end
if saved.toggles.autoRebirth == nil then saved.toggles.autoRebirth = false end
if saved.toggles.autoCleanNoMutation == nil then saved.toggles.autoCleanNoMutation = false end
saved.ariseFilter = type(saved.ariseFilter) == "table" and saved.ariseFilter or {}
if saved.ariseFilter.mutationAny == nil then
    local old = saved.ariseFilter.mutation
    if type(old) == "string" and old ~= "Any" and old ~= "None" and old ~= "" then
        saved.ariseFilter.mutationAny = false
        saved.ariseFilter.mutations = { old }
    else
        saved.ariseFilter.mutationAny = true
        saved.ariseFilter.mutations = {}
    end
    saved.ariseFilter.mutation = nil
end
if type(saved.ariseFilter.mutations) ~= "table" then saved.ariseFilter.mutations = {} end
local keepFilter = {
    minStars = tonumber(saved.ariseFilter.minStars) or 1,
    mutationAny = saved.ariseFilter.mutationAny ~= false,
    mutations = saved.ariseFilter.mutations,
    species = saved.ariseFilter.species or "",
    rarity = saved.ariseFilter.rarity or "Any",
}
saved.stats = type(saved.stats) == "table" and saved.stats or {}
if type(saved.stats.enabled) ~= "table" then saved.stats.enabled = {} end
local statDefaults = {
    farm = true,
    train = true,
    fused = true,
    deleted = true,
    essence = true,
    session = true,
}
for key, defaultValue in pairs(statDefaults) do
    if saved.stats.enabled[key] == nil then saved.stats.enabled[key] = defaultValue end
end
saved.stats.enabled.clicks = nil
saved.stats.enabled.autoFuser = nil
saved.stats.enabled.speed = nil
saved.stats.enabled.fps = nil
saved.clickCPS = nil
saved.toggles.autoClick = nil
saved.toggles.autoReload = nil
saved.toggles.fpsCounter = nil
if type(saved.toggleKey) ~= "string" or Enum.KeyCode[saved.toggleKey] == nil then saved.toggleKey = "Delete" end
if getgenv then getgenv().HushToggleKey = Enum.KeyCode[saved.toggleKey] end
local webhookIntervals = {
    ["5min"] = 300,
    ["15min"] = 900,
    ["30min"] = 1800,
    ["1Hour"] = 3600,
}
saved.webhook = type(saved.webhook) == "table" and saved.webhook or {}
if not webhookIntervals[saved.webhook.interval] then saved.webhook.interval = "15min" end
saved.webhook.events = nil
local function saveSettings()
    if not canSave then return end
    pcall(function() writefile(SAVE_FILE, HttpService:JSONEncode(saved)) end)
end
local function persistFilter(key, value)
    keepFilter[key] = value
    saved.ariseFilter[key] = value
    saveSettings()
end
local function persist(key, value)
    saved[key] = value
    saveSettings()
end
local function setToggleKey(name)
    local key = Enum.KeyCode[name] or Enum.KeyCode.Delete
    if getgenv then getgenv().HushToggleKey = key end
    saved.toggleKey = name
    saveSettings()
end
local function toggleKeyName()
    local key = getgenv and getgenv().HushToggleKey
    return (key and key.Name ~= "Unknown" and key.Name) or saved.toggleKey or "Delete"
end
local function ensureTooltipGui()
    if tooltipGui then return end
    tooltipGui = Instance.new("ScreenGui")
    tooltipGui.Name = "Hush Tooltip"
    tooltipGui.ResetOnSpawn = false
    tooltipGui.IgnoreGuiInset = true
    tooltipGui.DisplayOrder = 1000
    tooltipGui.Parent = game.CoreGui
    tooltipLabel = Instance.new("TextLabel")
    tooltipLabel.BackgroundColor3 = THEME.Main
    tooltipLabel.BackgroundTransparency = 0.12
    tooltipLabel.BorderSizePixel = 0
    tooltipLabel.Font = Enum.Font.Gotham
    tooltipLabel.TextColor3 = THEME.Text
    tooltipLabel.TextSize = 14
    tooltipLabel.TextWrapped = true
    tooltipLabel.TextXAlignment = Enum.TextXAlignment.Left
    tooltipLabel.TextYAlignment = Enum.TextYAlignment.Center
    tooltipLabel.ZIndex = 10000
    tooltipLabel.Visible = false
    tooltipLabel.Parent = tooltipGui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = tooltipLabel
    local stroke = Instance.new("UIStroke")
    stroke.Color = THEME.Accent
    stroke.Transparency = 0.55
    stroke.Parent = tooltipLabel
end
local function attachTooltip(row, text)
    if not row or not text then return end
    ensureTooltipGui()
    local hovered = false
    row.MouseEnter:Connect(function()
        hovered = true
        task.wait(0.2)
        if not hovered or not row.Parent then return end
        tooltipLabel.Text = text
        tooltipLabel.Size = UDim2.fromOffset(360, 0)
        local height = math.max(26, tooltipLabel.TextBounds.Y + 12)
        tooltipLabel.Size = UDim2.fromOffset(360, height)
        local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        local x = math.clamp(row.AbsolutePosition.X, 4, math.max(4, viewport.X - 364))
        local y = row.AbsolutePosition.Y - height - 6
        if y < 4 then y = row.AbsolutePosition.Y + row.AbsoluteSize.Y + 6 end
        tooltipLabel.Position = UDim2.fromOffset(x, y)
        tooltipLabel.Visible = true
    end)
    row.MouseLeave:Connect(function()
        hovered = false
        tooltipLabel.Visible = false
    end)
end
local function makeToggleKeyRow(parent, def)
    local row = parent:object("TextButton", {
        Name = "ToggleKey",
        BackgroundColor3 = THEME.Panel,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Size = UDim2.new(1, -20, 0, 43),
    })
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = row
    local stroke = Instance.new("UIStroke")
    stroke.Color = THEME.Accent
    stroke.Transparency = 0.7
    stroke.Parent = row
    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.Gotham
    title.Position = UDim2.fromOffset(10, 10)
    title.Size = UDim2.new(0.5, -10, 0, 22)
    title.Text = def.Name or "Toggle GUI Key"
    title.TextColor3 = THEME.Text
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = row
    local value = Instance.new("TextLabel")
    value.AnchorPoint = Vector2.new(1, 0.5)
    value.BackgroundColor3 = THEME.Main
    value.BackgroundTransparency = 0.2
    value.BorderSizePixel = 0
    value.Font = Enum.Font.Gotham
    value.Position = UDim2.new(1, -12, 0.5, 0)
    value.Size = UDim2.fromOffset(120, 24)
    value.Text = toggleKeyName()
    value.TextColor3 = THEME.AccentSoft
    value.TextSize = 14
    value.Parent = row
    local valueCorner = Instance.new("UICorner")
    valueCorner.CornerRadius = UDim.new(0, 5)
    valueCorner.Parent = value
    local valueStroke = Instance.new("UIStroke")
    valueStroke.Color = THEME.Accent
    valueStroke.Transparency = 0.75
    valueStroke.Parent = value
    local capturing = false
    row.MouseButton1Click:Connect(function()
        if capturing then return end
        capturing = true
        if getgenv then getgenv().HushToggleKey = Enum.KeyCode.Unknown end
        value.Text = "..."
        task.spawn(function()
            while not killed do
                local input = UserInputService.InputBegan:Wait()
                if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
                    setToggleKey(input.KeyCode.Name)
                    value.Text = input.KeyCode.Name
                    break
                end
            end
            if getgenv then getgenv().HushToggleKey = Enum.KeyCode[saved.toggleKey] or Enum.KeyCode.Delete end
            if value.Parent then value.Text = toggleKeyName() end
            capturing = false
        end)
    end)
    attachTooltip(row, def.Tooltip)
    return { AbsoluteObject = row }
end
local restoring = true
local function styleControl(obj, def)
    local row = obj and obj.AbsoluteObject
    if not row or not row:IsA("GuiObject") then return obj end
    row.BackgroundColor3 = THEME.Panel
    local title = row:FindFirstChild("Title")
    if title and title:IsA("TextLabel") then
        title.TextColor3 = def and def.Danger and THEME.Danger or THEME.Text
        local description = title:FindFirstChild("Description")
        if description and description:IsA("TextLabel") then description.TextColor3 = THEME.Muted end
        local circle = title:FindFirstChild("Circle")
        if circle and circle:IsA("GuiObject") then
            circle.BackgroundColor3 = def and def.Danger and THEME.Danger or THEME.Accent
        end
        local slideFrame = title:FindFirstChild("SlideFrame")
        if slideFrame then
            slideFrame.BackgroundColor3 = THEME.PanelHover
            local current = slideFrame:FindFirstChild("CurrentValueFrame")
            if current then current.BackgroundColor3 = THEME.Accent end
            local handle = slideFrame:FindFirstChild("SlideCircle")
            if handle then handle.ImageColor3 = THEME.Accent end
        end
        local value = title:FindFirstChild("Value")
        if value and value:IsA("TextLabel") then value.TextColor3 = THEME.AccentSoft end
    end
    return obj
end
local function addTip(_, text, create)
    local obj = create()
    local row = obj and obj.AbsoluteObject
    if row and text then attachTooltip(row, text) end
    return obj
end
local function element(parent, method, def)
    def = def or {}
    return addTip(parent, def.Tooltip, function() return styleControl(parent[method](parent, def), def) end)
end
local function savedToggle(parent, key, def)
    local callback = def.Callback or function() end
    local getInitial = def.GetInitial
    local setInitial = def.SetInitial
    local initial = getInitial and getInitial() or (saved.toggles[key] == true)
    if key == "autoFarm" and saved.toggles.resumeFarmOnLoad ~= true then initial = false end
    def.StartingState = initial
    def.Callback = function(state)
        if setInitial then
            setInitial(state)
        else
            saved.toggles[key] = state
        end
        if not restoring then saveSettings() end
        callback(state)
    end
    return addTip(parent, def.Tooltip, function() return styleControl(parent:Toggle(def), def) end)
end
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local HitEvent = Remotes and Remotes:WaitForChild("UseAbility", 10)
local ShadowRequest = Remotes and Remotes:WaitForChild("ShadowRequest", 10)
local Notify = Remotes and Remotes:WaitForChild("Notify", 10)
local Shared = ReplicatedStorage:FindFirstChild("Shared")
local Config = Shared and Shared:FindFirstChild("Config")
local ShadowStats = Shared and Shared:FindFirstChild("ShadowStats")
local StatsInstance = Shared and Shared:FindFirstChild("Stats")
local ZonesInstance = Shared and Shared:FindFirstChild("Zones")
local TrainingSpotsInstance = Shared and Shared:FindFirstChild("TrainingSpots")
local WorldOfInstance = Shared and Shared:FindFirstChild("WorldOf")
local okConfig, configModule = pcall(require, Config)
if okConfig and type(configModule) == "table" then
    Config = configModule
else
    Config = nil
end
local okStats, statsModule = pcall(require, ShadowStats)
if okStats and type(statsModule) == "table" then
    ShadowStats = statsModule
else
    ShadowStats = nil
end
local okPowerStats, powerStatsModule = pcall(require, StatsInstance)
local PowerStats = okPowerStats and type(powerStatsModule) == "table" and powerStatsModule or nil
local okZones, zonesModule = pcall(require, ZonesInstance)
local Zones = okZones and type(zonesModule) == "table" and zonesModule or nil
local okTrainingSpots, trainingSpotsModule = pcall(require, TrainingSpotsInstance)
local TrainingSpots = okTrainingSpots and type(trainingSpotsModule) == "table" and trainingSpotsModule or nil
local okWorldOf, worldOfModule = pcall(require, WorldOfInstance)
local WorldOf = okWorldOf and type(worldOfModule) == "table" and worldOfModule or nil
local remoteFolder = Remotes
if Config and type(Config.Remotes) == "table" and Config.Remotes.FolderName then
    remoteFolder = ReplicatedStorage:FindFirstChild(Config.Remotes.FolderName, true) or Remotes
end
local AriseResult = remoteFolder and remoteFolder:FindFirstChild("AriseResult")
local RebirthRequest
if Config and type(Config.Power) == "table" and type(Config.Power.Rebirth) == "table" then
    RebirthRequest = remoteFolder and remoteFolder:FindFirstChild(Config.Power.Rebirth.Remote or "")
end
RebirthRequest = RebirthRequest or (remoteFolder and remoteFolder:FindFirstChild("RebirthRequest"))
local GainedRemote
local SyncRemote
if Config and type(Config.Shadows) == "table" then
    GainedRemote = remoteFolder and remoteFolder:FindFirstChild(Config.Shadows.GainedRemote or "")
    SyncRemote = remoteFolder and remoteFolder:FindFirstChild(Config.Shadows.SyncRemote or "")
end
GainedRemote = GainedRemote or (remoteFolder and remoteFolder:FindFirstChild("GainedRemote"))
SyncRemote = SyncRemote or (remoteFolder and remoteFolder:FindFirstChild("SyncRemote"))
AriseResult = AriseResult or (Remotes and Remotes:FindFirstChild("AriseResult"))
local FARM_CPS = 8
local WIN_PAD_PATH = { "World3", "Route", "Zone75_DragonEmperorPalace5", "WinsPodPaid" }
local FARM_WIN_PAD = Vector3.new(15973, 2.5, -3604)
local startPos = Vector3.new(16000, 3, -103)
local destinations = {
    Vector3.new(15998, 2, -176),
    Vector3.new(16001, 2, -311),
    Vector3.new(16000, 2, -446),
    Vector3.new(16000, 2, -604),
    Vector3.new(16001, 2, -756),
    Vector3.new(16001, 2, -879),
    Vector3.new(16001, 2, -1007),
    Vector3.new(16000, 2, -1156),
    Vector3.new(15999, 2, -1293),
    Vector3.new(15998, 2, -1430),
    Vector3.new(15997, 2, -1567),
    Vector3.new(15996, 2, -1704),
    Vector3.new(15995, 2, -1841),
    Vector3.new(15994, 2, -1978),
    Vector3.new(15993, 2, -2115),
    Vector3.new(15992, 2, -2252),
    Vector3.new(15991, 2, -2389),
    Vector3.new(15990, 2, -2526),
    Vector3.new(15989, 2, -2663),
    Vector3.new(15988, 2, -2800),
    Vector3.new(15987, 2, -2937),
    Vector3.new(15986, 2, -3074),
    Vector3.new(15985, 2, -3211),
    Vector3.new(15984, 2, -3348),
    Vector3.new(15983, 2, -3485),
}
local active = true
local running, walkToken = false, 0
local autoTrain, trainToken = false, 0
local autoRebirth, rebirthToken = false, 0
local autoFuse, lastFuseAt = false, 0
local fuseToken = 0
local FUSE_COUNT = 8
local FUSE_DELAY = 0.5
local autoDeleter = false
local autoCleanNoMutation = false
local cleanupToken = 0
local gainQueue = {}
local confirmedGains = {}
local lastAriseAt = 0
local inventoryStacks
local inventorySnapshot
local handledCopies = {}
local trainCPS = math.clamp(saved.trainCPS or 8, 1, 8)
local selectedTrainingSpot = saved.trainingSpot or "Best available"
local scriptURL = (getgenv and getgenv().HushScriptURL) or saved.scriptURL or ""
local cfg = {
    walkSpeed = saved.walkSpeed or 70,
    jumpPower = saved.jumpPower or 50,
    flySpeed = saved.flySpeed or 60,
    fly = false,
    infiniteJump = false,
    noclip = false,
}
local FarmToggle, FlyToggle, TrainToggle, RebirthToggle
local connections = {}
local stats = {
    startedAt = os.clock(),
    stage = "Ready",
    train = "Idle",
    fuse = "Idle",
    fused = 0,
    totalDeleted = 0,
    sessionEssence = 0,
}
local statLabels = {}
local statRows = {}
local statsGui, statsFrame
local statNames = {
    farm = "AutoFarm",
    train = "Training",
    fused = "Total Fused",
    deleted = "Total Deleted",
    essence = "Session Essence",
    session = "Session Time",
}
local function formatDuration(seconds)
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = math.floor(seconds % 60)
    if h > 0 then return ("%dh %02dm"):format(h, m) end
    if m > 0 then return ("%dm %02ds"):format(m, s) end
    return ("%ds"):format(s)
end
local function statValue(key)
    if key == "farm" then
        return stats.stage
    elseif key == "train" then
        return stats.train
    elseif key == "fused" then
        return tostring(stats.fused)
    elseif key == "deleted" then
        return tostring(stats.totalDeleted)
    elseif key == "essence" then
        return tostring(stats.sessionEssence)
    elseif key == "session" then
        return formatDuration(os.clock() - stats.startedAt)
    end
    return ""
end
local function statsVisible()
    return saved.toggles.showStats
        and not (getgenv and getgenv().HushGuiHidden)
        and mainGui ~= nil
        and mainGui.Enabled ~= false
end
local function refreshStats()
    if statsGui then statsGui.Enabled = statsVisible() end
    if not statsFrame then return end
    local visible = 0
    for key, label in pairs(statLabels) do
        local enabled = saved.stats.enabled[key] == true
        label.Visible = enabled
        if statRows[key] then statRows[key].Visible = enabled end
        if enabled then
            visible += 1
            label.Text = statValue(key)
        end
    end
    statsFrame.Size = UDim2.fromOffset(250, 38 + visible * 25)
end
local function setStatText(key, value)
    stats[key] = value
    local label = statLabels[key]
    if label and saved.stats.enabled[key] then label.Text = statValue(key) end
end
local function persistStat(key, value)
    saved.stats.enabled[key] = value
    if not restoring then saveSettings() end
    refreshStats()
end
local function persistWebhook(key, value)
    saved.webhook[key] = value
    if not restoring then saveSettings() end
end
local webhookTimerToken = 0
local function sendStatusWebhook(manual)
    if not saved.webhook.enabled then return end
    local url = saved.webhook.url
    if type(url) ~= "string" or url == "" then return end
    local function has(text, pattern) return type(text) == "string" and text:lower():find(pattern, 1, true) ~= nil end
    local healthy = not (
        has(stats.stage, "error")
        or has(stats.train, "error")
        or has(stats.train, "locked:")
        or has(stats.train, "unavailable")
        or has(stats.train, "no open")
        or has(stats.fuse, "failed")
        or has(stats.deleted, "failed")
    )
    local statusText = healthy and "🟢 Working" or "🔴 Error"
    local order = { "farm", "train", "fused", "deleted", "essence", "session" }
    local fields = {}
    for _, key in ipairs(order) do
        if saved.stats.enabled[key] then
            local value = statValue(key)
            fields[#fields + 1] = {
                name = statNames[key] or key,
                value = value ~= "" and value or "-",
                inline = false,
            }
        end
    end
    if #fields == 0 then fields[1] = { name = "Status", value = "No stats enabled", inline = false } end
    local userId = tostring(saved.webhook.userId or "")
    local content = userId ~= "" and userId ~= "0" and ("<@%s>"):format(userId) or nil
    local embed = {
        title = "Hush Script Status",
        description = ("**Status:** %s"):format(statusText),
        color = 10514175,
        fields = fields,
        footer = { text = manual and "Manual request" or ("Auto update - " .. saved.webhook.interval) },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    }
    local ok, body = pcall(
        function()
            return HttpService:JSONEncode({
                content = content,
                username = "Hush Script",
                embeds = { embed },
            })
        end
    )
    if not ok then return end
    local req = getgenv
            and (getgenv().request or (type(getgenv().syn) == "table" and getgenv().syn.request) or getgenv().http_request)
        or (type(request) == "function" and request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        or (type(http_request) == "function" and http_request)
    task.spawn(function()
        if type(req) == "function" then
            pcall(req, {
                Url = url,
                Method = "POST",
                Body = body,
                Headers = { ["Content-Type"] = "application/json" },
            })
        else
            pcall(function() HttpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson, false) end)
        end
    end)
end
local function restartWebhookTimer()
    webhookTimerToken += 1
    local token = webhookTimerToken
    task.spawn(function()
        local seconds = webhookIntervals[saved.webhook.interval] or 900
        local nextSend = os.clock() + seconds
        while active and token == webhookTimerToken do
            if os.clock() >= nextSend then
                sendStatusWebhook(false)
                nextSend = os.clock() + seconds
            end
            task.wait(2)
        end
    end)
end
local function buildStatsGui()
    if statsGui then return end
    statsGui = Instance.new("ScreenGui")
    statsGui.Name = "Hush Status"
    statsGui.ResetOnSpawn = false
    statsGui.IgnoreGuiInset = true
    statsGui.DisplayOrder = 999
    statsGui.Parent = game.CoreGui
    statsFrame = Instance.new("Frame")
    statsFrame.Name = "Status"
    statsFrame.BackgroundColor3 = THEME.Main
    statsFrame.BackgroundTransparency = 0.08
    statsFrame.BorderSizePixel = 0
    statsFrame.Position = UDim2.fromOffset(14, 14)
    statsFrame.Size = UDim2.fromOffset(250, 38)
    statsFrame.Active = true
    statsFrame.Draggable = true
    statsFrame.Parent = statsGui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = statsFrame
    local stroke = Instance.new("UIStroke")
    stroke.Color = THEME.Accent
    stroke.Transparency = 0.55
    stroke.Parent = statsFrame
    local header = Instance.new("Frame")
    header.BackgroundTransparency = 1
    header.Size = UDim2.new(1, 0, 0, 30)
    header.Parent = statsFrame
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.Sidebar),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 32, 70)),
    })
    gradient.Parent = header
    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 10)
    headerCorner.Parent = header
    local dot = Instance.new("Frame")
    dot.BackgroundColor3 = THEME.Accent
    dot.Position = UDim2.fromOffset(12, 12)
    dot.Size = UDim2.fromOffset(7, 7)
    dot.Parent = header
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot
    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Position = UDim2.fromOffset(26, 4)
    title.Size = UDim2.new(1, -36, 0, 22)
    title.Text = "STATUS"
    title.TextColor3 = THEME.Text
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header
    local line = Instance.new("Frame")
    line.BackgroundColor3 = THEME.Accent
    line.BackgroundTransparency = 0.5
    line.Position = UDim2.new(0, 10, 0, 30)
    line.Size = UDim2.new(1, -20, 0, 1)
    line.Parent = statsFrame
    local rows = Instance.new("Frame")
    rows.BackgroundTransparency = 1
    rows.Position = UDim2.fromOffset(0, 34)
    rows.Size = UDim2.new(1, 0, 1, -34)
    rows.Parent = statsFrame
    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 4)
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = rows
    for index, key in ipairs({ "farm", "train", "fused", "deleted", "essence", "session" }) do
        local row = Instance.new("Frame")
        row.BackgroundColor3 = THEME.Panel
        row.BackgroundTransparency = 0.4
        row.BorderSizePixel = 0
        row.LayoutOrder = index
        row.Size = UDim2.new(1, -16, 0, 21)
        row.Parent = rows
        statRows[key] = row
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 5)
        rc.Parent = row
        local name = Instance.new("TextLabel")
        name.BackgroundTransparency = 1
        name.Font = Enum.Font.Gotham
        name.Position = UDim2.fromOffset(8, 0)
        name.Size = UDim2.new(0.48, -8, 1, 0)
        name.Text = statNames[key]
        name.TextColor3 = THEME.Muted
        name.TextSize = 11
        name.TextXAlignment = Enum.TextXAlignment.Left
        name.Parent = row
        local value = Instance.new("TextLabel")
        value.BackgroundTransparency = 1
        value.Font = Enum.Font.GothamBold
        value.Position = UDim2.new(0.5, 0, 0, 0)
        value.Size = UDim2.new(0.5, -8, 1, 0)
        value.Text = ""
        value.TextColor3 = THEME.AccentSoft
        value.TextSize = 11
        value.TextXAlignment = Enum.TextXAlignment.Right
        value.Parent = row
        statLabels[key] = value
    end
    refreshStats()
end
buildStatsGui()
task.spawn(function()
    while active do
        refreshStats()
        local hidden = getgenv and getgenv().HushGuiHidden == true
        if hideGuiBtn then pcall(function() hideGuiBtn:SetText(hidden and "Show GUI" or "Hide GUI") end) end
        task.wait(0.5)
    end
end)
local function listen(signal, fn)
    local conn = signal:Connect(fn)
    connections[#connections + 1] = conn
    return conn
end
local function getChar(waitFor)
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        if not waitFor then return end
        char = LocalPlayer.CharacterAdded:Wait()
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if waitFor then
        hum = hum or char:WaitForChild("Humanoid", 10)
        root = root or char:WaitForChild("HumanoidRootPart", 10)
    end
    return char, hum, root
end
local function disableTraining()
    if not autoTrain then return end
    autoTrain = false
    trainToken += 1
    setStatText("train", "Idle")
    if TrainToggle then pcall(function() TrainToggle:SetState(false) end) end
end
local function applyPlayer()
    local _, hum = getChar()
    if not hum or hum.Health <= 0 then return end
    if hum.WalkSpeed ~= cfg.walkSpeed then hum.WalkSpeed = cfg.walkSpeed end
    if hum.UseJumpPower ~= true then hum.UseJumpPower = true end
    if hum.JumpPower ~= cfg.jumpPower then hum.JumpPower = cfg.jumpPower end
end
local function setFpsCap(value)
    local fn = (getgenv and (getgenv().setfpscap or getgenv().setFpsCap))
        or (type(setfpscap) == "function" and setfpscap)
    if type(fn) ~= "function" then return false end
    return pcall(fn, value)
end
local function queueReload()
    if killed then return false end
    if not scriptURL or scriptURL == "" then return false end
    local fn = getgenv and (getgenv().queue_on_teleport or getgenv().queueonteleport)
        or (queue_on_teleport or queueonteleport)
    if type(fn) ~= "function" then return false end
    local payload = ("getgenv().HushQueuedLoad = true; getgenv().HushSettings = game:GetService('HttpService'):JSONDecode(%q); loadstring(game:HttpGet(%q))()"):format(
        HttpService:JSONEncode(saved),
        scriptURL
    )
    return pcall(fn, payload)
end
local function rejoin(newServer)
    queueReload()
    task.spawn(function()
        local ok = false
        if not newServer then
            ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
        end
        if not ok then pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end) end
    end)
end
local flyBV, flyBG, flyConn
local function stopFly()
    if flyConn then
        flyConn:Disconnect()
        flyConn = nil
    end
    if flyBV then
        flyBV:Destroy()
        flyBV = nil
    end
    if flyBG then
        flyBG:Destroy()
        flyBG = nil
    end
    local _, hum = getChar()
    if hum then hum.PlatformStand = false end
end
local function startFly()
    stopFly()
    local _, hum, root = getChar()
    if not hum or not root then return false end
    hum.PlatformStand = true
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBV.Parent = root
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyBG.P = 10000
    flyBG.Parent = root
    flyConn = listen(RunService.RenderStepped, function()
        if not cfg.fly or not flyBV or not flyBG or not root.Parent then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            move += camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            move -= camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            move -= camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            move += camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            move += Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            move -= Vector3.new(0, 1, 0)
        end
        flyBV.Velocity = move.Magnitude > 0 and (move.Unit * cfg.flySpeed) or Vector3.zero
        flyBG.CFrame = camera.CFrame
    end)
    return true
end
local noclipConn, noclipAddedConn
local noclipParts, noclipSaved = {}, {}
local function addNoclipPart(part)
    if not part:IsA("BasePart") or noclipParts[part] then return end
    noclipSaved[part] = part.CanCollide
    noclipParts[part] = true
    part.CanCollide = false
end
local function setNoclip(state)
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    if noclipAddedConn then
        noclipAddedConn:Disconnect()
        noclipAddedConn = nil
    end
    if state then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                addNoclipPart(part)
            end
            noclipAddedConn = listen(char.DescendantAdded, addNoclipPart)
        end
        noclipConn = listen(RunService.Stepped, function()
            for part in pairs(noclipParts) do
                if part.Parent and part.CanCollide then part.CanCollide = false end
            end
        end)
    else
        for part, canCollide in pairs(noclipSaved) do
            if part and part.Parent then part.CanCollide = canCollide end
        end
        noclipParts, noclipSaved = {}, {}
    end
end
local antiAfkConn
local function setAntiAfk(state)
    if antiAfkConn then
        antiAfkConn:Disconnect()
        antiAfkConn = nil
    end
    if state then
        antiAfkConn = listen(LocalPlayer.Idled, function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
    end
end
local kickConn
local lastKick = 0
local function setAutoRejoin(state)
    if kickConn then
        kickConn:Disconnect()
        kickConn = nil
    end
    if not state then return end
    kickConn = listen(GuiService.ErrorMessageChanged, function()
        if not saved.toggles.autoRejoin then return end
        local msg = (GuiService.ErrorMessage or ""):lower()
        if msg ~= "" and not (msg:find("kick") or msg:find("disconnect") or msg:find("lost")) then return end
        if os.clock() - lastKick < 5 then return end
        lastKick = os.clock()
        task.spawn(function()
            task.wait(2)
            rejoin(saved.toggles.kickNewServer == true)
        end)
    end)
end
listen(UserInputService.JumpRequest, function()
    if not cfg.infiniteJump then return end
    local _, hum = getChar()
    if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)
task.spawn(function()
    while active do
        applyPlayer()
        task.wait(0.5)
    end
end)
listen(LocalPlayer.CharacterAdded, function()
    if cfg.fly then
        cfg.fly = false
        stopFly()
        if FlyToggle then FlyToggle:SetState(false) end
    end
    if cfg.noclip then
        setNoclip(false)
        setNoclip(true)
    end
    task.wait(0.5)
    applyPlayer()
end)
local farmAuto = makeSection(FarmTab, "Automation")
local farmSession = makeSection(FarmTab, "Session")
local status = {
    SetDescription = function(_, text) setStatText("farm", text) end,
}
local function winPadPosition()
    local object = Workspace
    for _, name in ipairs(WIN_PAD_PATH) do
        object = object and object:FindFirstChild(name)
        if not object then return nil end
    end
    if object:IsA("BasePart") then return object.Position end
    if object:IsA("Model") then
        local part = object:FindFirstChildWhichIsA("BasePart", true)
        return part and part.Position or object:GetPivot().Position
    end
    return nil
end
local function waitForWinPad(token)
    local deadline = os.clock() + 8
    while running and walkToken == token do
        local position = winPadPosition()
        if position then return position end
        if os.clock() > deadline then return FARM_WIN_PAD end
        status:SetDescription("Waiting for win pad")
        task.wait(0.25)
    end
    return nil
end
local function walkTo(target, token, snapAll)
    local deadline = os.clock() + 12
    local nextMove = 0
    while running and walkToken == token do
        local _, hum, root = getChar(true)
        if not hum then
            task.wait(0.5)
            continue
        end
        if hum.Health <= 0 then return false end
        local arrived = (root.Position - target).Magnitude <= 2.5
        if arrived then
            if snapAll then root.CFrame = CFrame.new(target) end
            return true
        end
        if os.clock() > deadline then return false end
        if os.clock() >= nextMove then
            hum:MoveTo(target)
            nextMove = os.clock() + 0.5
        end
        task.wait(0.1)
    end
    return false
end
local function runOnce(token)
    status:SetDescription("Start")
    if not walkTo(startPos, token) then return false end
    for index, point in ipairs(destinations) do
        if not running or walkToken ~= token then return false end
        status:SetDescription(("Stage %d"):format(50 + index))
        if not walkTo(point, token) then return false end
    end
    status:SetDescription("Finish")
    local winPad = waitForWinPad(token)
    if not winPad then return false end
    status:SetDescription("Win pad")
    return walkTo(winPad, token, true)
end
FarmToggle = savedToggle(farmAuto, "autoFarm", {
    Name = "AutoFarm",
    Tooltip = "Runs Stage 51 to 75 without stopping, then walks to the win pad.",
    Callback = function(state)
        if state then disableTraining() end
        running = state
        walkToken += 1
        local token = walkToken
        if not state then
            status:SetDescription("Stopped")
            if not cfg.fly then
                local _, hum, root = getChar()
                if hum and root and hum.Health > 0 then hum:MoveTo(root.Position) end
            end
            return
        end
        if cfg.fly then
            cfg.fly = false
            stopFly()
            if FlyToggle then FlyToggle:SetState(false) end
        end
        status:SetDescription("Starting")
        task.spawn(function()
            while running and walkToken == token do
                if HitEvent then pcall(HitEvent.FireServer, HitEvent, "Basic") end
                task.wait(1 / FARM_CPS)
            end
        end)
        task.spawn(function()
            while running and walkToken == token do
                local ok, done = pcall(runOnce, token)
                if not running or walkToken ~= token then break end
                status:SetDescription(not ok and "Retrying" or (done and "Next round" or "Waiting for respawn"))
                task.wait(not ok and 2 or (done and 1 or 2))
            end
        end)
    end,
})
savedToggle(farmSession, "resumeFarmOnLoad", {
    Name = "Resume After Rejoin",
    Tooltip = "Keeps AutoFarm on after rejoining.",
    Callback = function() end,
})
local farmTraining = makeSection(FarmTab, "Training")
local BEST_TRAIN_SPOT = "Best available"
local trainStatus = {
    SetDescription = function(_, text) setStatText("train", text) end,
}
local function instancePosition(object)
    if not object then return nil end
    if type(object) == "userdata" and type(object.IsA) == "function" then
        if object:IsA("BasePart") then return object.Position end
        if object:IsA("Model") then return object:GetPivot().Position end
    end
    return nil
end
local function trainingUnlocked(spot)
    if type(spot) ~= "table" then return false end
    local training = Config and Config.Training
    if spot.PassId ~= nil then
        local ownedName = training and training.OwnedName
        if not ownedName then return false end
        local attribute = LocalPlayer:GetAttribute(ownedName)
        if type(attribute) ~= "string" then return false end
        return table.find(string.split(attribute, ","), tostring(spot.Id)) ~= nil
    end
    local worlds = Config and Config.Worlds
    local highestName = worlds and worlds.HighestAttribute
    if highestName then
        local highest = LocalPlayer:GetAttribute(highestName)
        if (tonumber(spot.World) or 1) > (tonumber(highest) or 1) then return false end
    end
    local rebirths = LocalPlayer:GetAttribute("Rebirths")
    return (type(rebirths) == "number" and rebirths or 0) >= (tonumber(spot.Rebirths) or 0)
end
local function trainingMultiplier(spot, footprint)
    if TrainingSpots and type(TrainingSpots.Multiplier) == "function" then
        local world
        local part = footprint and footprint.Part
        if WorldOf and type(WorldOf.Of) == "function" and part then
            local ok, value = pcall(WorldOf.Of, part)
            if ok then world = value end
        end
        local ok, value = pcall(TrainingSpots.Multiplier, spot, world)
        if ok and tonumber(value) then return tonumber(value) end
    end
    return tonumber(spot.Multiplier) or tonumber(spot.Rebirths) or 0
end
local function trainingSpotEntries()
    local entries = {}
    local footprints = {}
    if Zones and type(Zones.GetTrainingFootprints) == "function" then
        local ok, result = pcall(Zones.GetTrainingFootprints)
        if ok and type(result) == "table" then
            for _, footprint in pairs(result) do
                if type(footprint) == "userdata" and type(footprint.IsA) == "function" then
                    local id = footprint:GetAttribute("Id") or footprint.Name
                    footprints[tostring(id)] = { Id = id, Part = footprint }
                elseif type(footprint) == "table" and footprint.Id ~= nil then
                    footprints[tostring(footprint.Id)] = footprint
                end
            end
        end
    end
    local spots = Config and Config.Training and Config.Training.Spots or {}
    for _, spot in pairs(spots) do
        if type(spot) == "table" and spot.Id ~= nil then
            local id = tostring(spot.Id)
            local footprint = footprints[id]
            local part = footprint and footprint.Part
            local position = instancePosition(part)
            if position then
                local unlocked = trainingUnlocked(spot)
                local label = tostring(spot.Name or spot.Label or id)
                entries[#entries + 1] = {
                    id = id,
                    label = label,
                    display = ("%s (%s)"):format(label, unlocked and "unlocked" or "locked"),
                    spot = spot,
                    part = part,
                    position = position,
                    unlocked = unlocked,
                    multiplier = trainingMultiplier(spot, footprint),
                }
            end
        end
    end
    table.sort(entries, function(a, b)
        if a.unlocked ~= b.unlocked then return a.unlocked end
        if a.multiplier ~= b.multiplier then return a.multiplier > b.multiplier end
        return a.label < b.label
    end)
    return entries
end
local trainingSpotByDisplay = {}
local spotEntries = trainingSpotEntries()
local spotItems = { BEST_TRAIN_SPOT }
for _, entry in ipairs(spotEntries) do
    trainingSpotByDisplay[entry.display] = entry.id
    spotItems[#spotItems + 1] = entry.display
end
local function resolveSavedSpot()
    if selectedTrainingSpot == BEST_TRAIN_SPOT then return BEST_TRAIN_SPOT end
    for _, entry in ipairs(spotEntries) do
        if
            entry.id == selectedTrainingSpot
            or entry.label == selectedTrainingSpot
            or entry.display == selectedTrainingSpot
        then
            return entry.display
        end
    end
    return BEST_TRAIN_SPOT
end
local function findTrainingEntry()
    local entries = trainingSpotEntries()
    if #entries == 0 then return end
    if selectedTrainingSpot ~= BEST_TRAIN_SPOT then
        for _, entry in ipairs(entries) do
            if
                entry.id == selectedTrainingSpot
                or entry.label == selectedTrainingSpot
                or entry.display == selectedTrainingSpot
            then
                return entry
            end
        end
        return
    end
    for _, entry in ipairs(entries) do
        if entry.unlocked then return entry end
    end
    return nil
end
local function goToTrainingSpot(entry)
    local _, hum, root = getChar(true)
    if not hum or not root or hum.Health <= 0 then return false end
    local target = entry.position
    local training = Config and Config.Training
    local parent = entry.part and (entry.part.Parent or entry.part)
    local targetPart = parent and training and training.TargetName and parent:FindFirstChild(training.TargetName, true)
    target = instancePosition(targetPart) or target
    local ok = pcall(function() root.CFrame = CFrame.new(target + Vector3.new(0, 3, 0)) end)
    return ok
end
local function powerLevel()
    local level = LocalPlayer:GetAttribute("Level")
    if type(level) == "number" then return level end
    local strength = LocalPlayer:GetAttribute("Strength")
    if type(strength) ~= "number" then return 0 end
    if PowerStats and type(PowerStats.LevelOf) == "function" then
        local ok, info = pcall(PowerStats.LevelOf, strength)
        if ok and type(info) == "table" then return tonumber(info.Level) or 0 end
    end
    return 0
end
local function rebirthRequiredLevel()
    local required = LocalPlayer:GetAttribute("RebirthRequiredLevel")
    if type(required) == "number" then return required end
    local rebirth = Config and type(Config.Power) == "table" and Config.Power.Rebirth
    if type(rebirth) == "table" and type(rebirth.RequiredLevel) == "table" then
        return tonumber(rebirth.RequiredLevel.First) or 0
    end
    return 0
end
local function canRebirth()
    local required = rebirthRequiredLevel()
    return required > 0 and powerLevel() >= required
end
local function startAutoRebirth()
    rebirthToken += 1
    local token = rebirthToken
    task.spawn(function()
        while active and autoRebirth and token == rebirthToken do
            if canRebirth() then
                pcall(function() RebirthRequest:FireServer("Rebirth") end)
                task.wait(2)
            else
                task.wait(1)
            end
        end
    end)
end
TrainToggle = savedToggle(farmTraining, "autoTrain", {
    Name = "Auto Train",
    Tooltip = "Moves to a training spot and attacks. Turns off AutoFarm and Fly.",
    Callback = function(state)
        if state == autoTrain then return end
        autoTrain = state
        trainToken += 1
        local token = trainToken
        if not state then
            trainStatus:SetDescription("Idle")
            return
        end
        if not HitEvent then
            autoTrain = false
            trainStatus:SetDescription("Attack unavailable")
            pcall(function() TrainToggle:SetState(false) end)
            return
        end
        if running then
            running = false
            walkToken += 1
            pcall(function() FarmToggle:SetState(false) end)
        end
        if cfg.fly then
            cfg.fly = false
            stopFly()
            pcall(function() FlyToggle:SetState(false) end)
        end
        trainStatus:SetDescription("Finding a spot")
        task.spawn(function()
            while active and autoTrain and trainToken == token do
                local entry = findTrainingEntry()
                if not entry then
                    trainStatus:SetDescription("No open spot")
                    task.wait(2)
                    continue
                end
                if not entry.unlocked then
                    trainStatus:SetDescription(("Locked: %s"):format(entry.label))
                    task.wait(2)
                    continue
                end
                if not goToTrainingSpot(entry) then
                    task.wait(1)
                    continue
                end
                trainStatus:SetDescription(("Training: %s"):format(entry.label))
                task.wait(0.5)
                for _ = 1, math.max(math.floor(trainCPS * 5), 1) do
                    if not active or not autoTrain or trainToken ~= token then return end
                    pcall(HitEvent.FireServer, HitEvent, "Basic")
                    task.wait(1 / math.max(trainCPS, 1))
                end
            end
        end)
    end,
})
RebirthToggle = savedToggle(farmTraining, "autoRebirth", {
    Name = "Auto Rebirth",
    Tooltip = "Sends the Rebirth request as soon as the required level is reached.",
    Callback = function(state)
        if state == autoRebirth then return end
        autoRebirth = state
        if not state then
            rebirthToken += 1
            return
        end
        if not RebirthRequest then
            autoRebirth = false
            pcall(function() RebirthToggle:SetState(false) end)
            return
        end
        startAutoRebirth()
    end,
})
if not RebirthRequest then pcall(function() RebirthToggle:SetState(false) end) end
element(farmTraining, "Dropdown", {
    Name = "Training Spot",
    StartingText = resolveSavedSpot(),
    Items = spotItems,
    Tooltip = "Picks the available spot with the highest multiplier. Changes apply within a few seconds.",
    Callback = function(value)
        local id = trainingSpotByDisplay[value] or value
        if value == BEST_TRAIN_SPOT then id = BEST_TRAIN_SPOT end
        selectedTrainingSpot = id
        persist("trainingSpot", id)
    end,
})
element(farmTraining, "Slider", {
    Name = "CPS",
    Default = trainCPS,
    Min = 1,
    Max = 8,
    Tooltip = "Attack rate while Auto Train is active.",
    Callback = function(value)
        trainCPS = value
        persist("trainCPS", value)
    end,
})
local playerMovement = makeSection(PlayerTab, "Movement")
local playerSession = makeSection(PlayerTab, "Session")
element(playerMovement, "Slider", {
    Name = "Walk Speed",
    Default = cfg.walkSpeed,
    Min = 16,
    Max = 200,
    Tooltip = "Character walk speed. Independent from AutoFarm.",
    Callback = function(value)
        cfg.walkSpeed = value
        persist("walkSpeed", value)
        applyPlayer()
    end,
})
element(playerMovement, "Slider", {
    Name = "Jump Power",
    Default = cfg.jumpPower,
    Min = 50,
    Max = 250,
    Tooltip = "Character jump height.",
    Callback = function(value)
        cfg.jumpPower = value
        persist("jumpPower", value)
        applyPlayer()
    end,
})
FlyToggle = savedToggle(playerMovement, "fly", {
    Name = "Fly",
    Tooltip = "Toggle flight. Move with WASD, Space up, Ctrl down. AutoFarm is disabled while flying.",
    Callback = function(state)
        cfg.fly = state
        if state then
            disableTraining()
            if running then
                running = false
                walkToken += 1
                if FarmToggle then FarmToggle:SetState(false) end
                task.wait(0.1)
                if not cfg.fly then return end
                status:SetDescription("Stopped (Fly enabled)")
            end
            if not startFly() then
                cfg.fly = false
                if FlyToggle then FlyToggle:SetState(false) end
                return
            end
        else
            stopFly()
        end
    end,
})
element(playerMovement, "Slider", {
    Name = "Fly Speed",
    Default = cfg.flySpeed,
    Min = 20,
    Max = 200,
    Tooltip = "Movement speed while flying.",
    Callback = function(value)
        cfg.flySpeed = value
        persist("flySpeed", value)
    end,
})
savedToggle(playerMovement, "infiniteJump", {
    Name = "Infinite Jump",
    Tooltip = "Allows jumping again while in the air.",
    Callback = function(state) cfg.infiniteJump = state end,
})
savedToggle(playerMovement, "noclip", {
    Name = "Noclip",
    Tooltip = "Walk through walls and geometry.",
    Callback = function(state)
        cfg.noclip = state
        setNoclip(state)
    end,
})
savedToggle(playerMovement, "antiAFK", {
    Name = "Anti AFK",
    Tooltip = "Sends a small input when idle to avoid being kicked.",
    Callback = setAntiAfk,
})
element(playerSession, "Textbox", {
    Name = "Script URL",
    Placeholder = "https://.../hush.lua",
    Tooltip = "Loader URL used after teleports and rejoins.",
    Callback = function(text)
        scriptURL = text
        persist("scriptURL", text)
        queueReload()
    end,
})
savedToggle(playerSession, "autoRejoin", {
    Name = "Auto Rejoin on Kick",
    Tooltip = "Rejoins the game after a kick or disconnect.",
    Callback = setAutoRejoin,
})
savedToggle(playerSession, "kickNewServer", {
    Name = "Join New Server on Kick",
    Tooltip = "On kick, join a different server instead of the same one.",
    Callback = function() end,
})
element(playerSession, "Button", {
    Name = "Rejoin Server",
    Tooltip = "Reconnects to the current server immediately.",
    Callback = function() rejoin(false) end,
})
element(playerSession, "Button", {
    Name = "Reset Character",
    Tooltip = "Respawns your character.",
    Callback = function()
        local _, hum = getChar()
        if hum and hum.Health > 0 then hum.Health = 0 end
    end,
})
local perfEffects = makeSection(PerfTab, "Effects")
local perfPresets = makeSection(PerfTab, "Presets")
local perfFps = makeSection(PerfTab, "FPS Cap")
local tweaks = {}
local perfToggles = {}
local perfState = { noShadows = false, noParticles = false, noFog = false, noPost = false }
local perfGen = {}
local function tweak(tag, obj, prop, value)
    if not obj then return end
    local ok, old = pcall(function() return obj[prop] end)
    if not ok or old == nil then return end
    tweaks[tag] = tweaks[tag] or {}
    tweaks[tag][#tweaks[tag] + 1] = { obj, prop, old }
    pcall(function() obj[prop] = value end)
end
local function restore(tag)
    for _, entry in ipairs(tweaks[tag] or {}) do
        pcall(function() entry[1][entry[2]] = entry[3] end)
    end
    tweaks[tag] = nil
end
local function sweep(tag, list, gen, check, prop, value)
    for i = 1, #list do
        if gen ~= perfGen[tag] or not perfState[tag] then return end
        local obj = list[i]
        if check(obj) then tweak(tag, obj, prop, value) end
        if i % 250 == 0 then task.wait() end
    end
end
local particleClasses = {
    ParticleEmitter = true,
    Smoke = true,
    Fire = true,
    Sparkles = true,
    Trail = true,
    Beam = true,
}
local postProps = {
    BloomEffect = { "Intensity" },
    SunRaysEffect = { "Intensity" },
    ColorCorrectionEffect = { "Brightness", "Contrast", "Saturation" },
    DepthOfFieldEffect = { "NearIntensity", "FarIntensity" },
    Atmosphere = { "Density", "Glare", "Haze" },
}
local particleConn
local function setPerf(tag, state)
    perfGen[tag] = (perfGen[tag] or 0) + 1
    local gen = perfGen[tag]
    perfState[tag] = state
    if tag == "noShadows" then
        if state then
            tweak(tag, Lighting, "GlobalShadows", false)
            task.spawn(function()
                sweep(
                    tag,
                    workspace:GetDescendants(),
                    gen,
                    function(obj) return obj:IsA("BasePart") end,
                    "CastShadow",
                    false
                )
            end)
        else
            restore(tag)
        end
    elseif tag == "noParticles" then
        if state then
            task.spawn(function()
                sweep(
                    tag,
                    workspace:GetDescendants(),
                    gen,
                    function(obj) return particleClasses[obj.ClassName] == true end,
                    "Enabled",
                    false
                )
            end)
            particleConn = particleConn
                or listen(workspace.DescendantAdded, function(obj)
                    if gen == perfGen[tag] and perfState.noParticles and particleClasses[obj.ClassName] then
                        tweak(tag, obj, "Enabled", false)
                    end
                end)
        else
            restore(tag)
            if particleConn then
                particleConn:Disconnect()
                particleConn = nil
            end
        end
    elseif tag == "noFog" then
        if state then
            tweak(tag, Lighting, "FogEnd", 100000)
        else
            restore(tag)
        end
    elseif tag == "noPost" then
        if state then
            for _, fx in ipairs(Lighting:GetChildren()) do
                for _, prop in ipairs(postProps[fx.ClassName] or {}) do
                    tweak(tag, fx, prop, 0)
                end
            end
        else
            restore(tag)
        end
    end
end
for _, def in ipairs({
    { "noShadows", "No Shadows", "Disables lighting shadows and part shadows." },
    { "noParticles", "No Particles", "Disables emitters, smoke, fire and trails." },
    { "noFog", "No Fog", "Pushes the fog distance away." },
    { "noPost", "No Post FX", "Disables bloom, sunrays and atmosphere effects." },
}) do
    perfToggles[def[1]] = savedToggle(perfEffects, def[1], {
        Name = def[2],
        Tooltip = def[3],
        Callback = function(state) setPerf(def[1], state) end,
    })
end
local function syncPerf(key, state)
    perfState[key] = state
    local toggle = perfToggles[key]
    if toggle then toggle:SetState(state) end
end
local presets = {
    Low = { noShadows = true, noParticles = true, noFog = true, noPost = true },
    Balanced = { noShadows = true, noParticles = false, noFog = true, noPost = true },
    High = { noShadows = false, noParticles = false, noFog = false, noPost = false },
}
for _, name in ipairs({ "Low", "Balanced", "High" }) do
    element(perfPresets, "Button", {
        Name = name .. " Graphics",
        Tooltip = ("Applies the %s graphics preset."):format(name:lower()),
        Callback = function()
            for key, value in pairs(presets[name]) do
                if perfState[key] ~= value then syncPerf(key, value) end
            end
            if name == "Low" then
                pcall(function()
                    local quality = Enum.QualityLevel
                    tweak("quality", Lighting, "Technology", Enum.Technology.Legacy)
                    tweak("quality", settings().Rendering, "QualityLevel", quality.Level01 or quality.Automatic)
                end)
            else
                restore("quality")
            end
        end,
    })
end
local fpsCap = saved.fpsCap or 0
element(perfFps, "Slider", {
    Name = "FPS Cap",
    Default = fpsCap,
    Min = 0,
    Max = 240,
    Tooltip = "Caps the framerate if the executor supports setfpscap. 0 = uncapped.",
    Callback = function(value)
        persist("fpsCap", value)
        setFpsCap(value <= 0 and 999 or value)
    end,
})
local shadowFuse = makeSection(ShadowsTab, "AutoFuser")
local shadowFilter = makeSection(ShadowsTab, "Arise Filter")
local shadowStatus = {
    SetDescription = function(_, text) setStatText("fuse", text) end,
}
local function fuseAll()
    if not ShadowRequest then return false end
    local ok = pcall(function() ShadowRequest:FireServer("FuseAll", "All") end)
    if ok then
        lastFuseAt = os.clock()
        setStatText("fused", stats.fused + 1)
    end
    return ok
end
local function fuseBurst()
    if not ShadowRequest then return false end
    fuseToken += 1
    local token = fuseToken
    task.spawn(function()
        for i = 1, FUSE_COUNT do
            if not active or fuseToken ~= token or not autoFuse then return end
            if not fuseAll() then
                shadowStatus:SetDescription("Fusion failed")
                return
            end
            shadowStatus:SetDescription(("Fusing %d/%d"):format(i, FUSE_COUNT))
            if i < FUSE_COUNT then task.wait(FUSE_DELAY) end
        end
    end)
    return true
end
savedToggle(shadowFuse, "autoFuser", {
    Name = "AutoFuser",
    Tooltip = "Sends 8 fusion requests, 0.5 seconds apart, when storage is full.",
    Callback = function(state)
        autoFuse = state
        shadowStatus:SetDescription(state and "Watching storage" or "Idle")
    end,
})
element(shadowFuse, "Button", {
    Name = "Fuse All Now",
    Tooltip = "Fuses everything now.",
    Callback = function()
        if fuseAll() then shadowStatus:SetDescription("Fusion sent") end
    end,
})
if Notify and Notify:IsA("RemoteEvent") then
    listen(Notify.OnClientEvent, function(kind)
        if kind ~= "StorageFull" then return end
        shadowStatus:SetDescription("Storage full")
        if not autoFuse then return end
        if lastFuseAt > 0 and os.clock() - lastFuseAt < 3 then return end
        fuseBurst()
    end)
else
    warn("[Hush Script] Notify remote not found - AutoFuser disabled")
end
local deleterStatus = {
    SetDescription = function(_, text) setStatText("deleted", text) end,
}
local function parseKey(key)
    if type(key) ~= "string" then return end
    if ShadowStats and type(ShadowStats.ParseKey) == "function" then
        local ok, parsed = pcall(ShadowStats.ParseKey, key)
        if ok and type(parsed) == "table" then return parsed end
    end
    local species, stars, mutation = string.match(key, "^([^|]+)|(%d+)|(.+)$")
    if species then return { Species = species, Stars = tonumber(stars) or 1, Mutation = mutation } end
    return nil
end
local function listToSet(text)
    local set, count = {}, 0
    for token in tostring(text or ""):gmatch("[^,;]+") do
        local value = token:match("^%s*(.-)%s*$")
        if value ~= "" then
            set[value:lower()] = true
            count += 1
        end
    end
    return set, count
end
local function speciesInfo(parsed)
    if ShadowStats and type(ShadowStats.Species) == "function" then
        local ok, info = pcall(ShadowStats.Species, parsed.Species)
        if ok and type(info) == "table" then return info.Id or parsed.Species, info.Rarity end
    end
    return parsed.Species, nil
end
local function mutationId(parsed)
    local id = parsed.Mutation or "none"
    if ShadowStats and type(ShadowStats.Mutation) == "function" then
        local ok, info = pcall(ShadowStats.Mutation, id)
        if ok and type(info) == "table" and info.Id then return info.Id end
    end
    return id
end
local function hasNoMutation(parsed)
    local id = tostring(mutationId(parsed)):lower()
    return id == "" or id == "none" or id == "no mutation"
end
local function mutationAllowed(parsed)
    local id = tostring(mutationId(parsed)):lower()
    if keepFilter.mutationAny then return not hasNoMutation(parsed) end
    if #keepFilter.mutations == 0 then return true end
    for _, value in ipairs(keepFilter.mutations) do
        if tostring(value):lower() == id then return true end
    end
    return false
end
local function isMythicRarity(rarity)
    if type(rarity) ~= "string" then return false end
    return rarity:lower():find("myth", 1, true) ~= nil
end
local function matchesFilter(key)
    local parsed = parseKey(key)
    if not parsed then return true end
    local speciesId, rarity = speciesInfo(parsed)
    if rarity == nil or isMythicRarity(rarity) then return true end
    local speciesSet, speciesCount = listToSet(keepFilter.species)
    local checks = {}
    if keepFilter.minStars > 1 then checks[#checks + 1] = (tonumber(parsed.Stars) or 1) >= keepFilter.minStars end
    checks[#checks + 1] = mutationAllowed(parsed)
    if speciesCount > 0 then
        checks[#checks + 1] = speciesSet[tostring(speciesId):lower()] == true
            or speciesSet[tostring(parsed.Species):lower()] == true
    end
    if keepFilter.rarity ~= "Any" then
        checks[#checks + 1] = rarity ~= nil and tostring(rarity):lower() == tostring(keepFilter.rarity):lower()
    end
    if #checks == 0 then return true end
    for _, passed in ipairs(checks) do
        if not passed then return false end
    end
    return true
end
local function protectedCopies(key)
    local protected = {}
    local snapshot = inventorySnapshot
    if type(snapshot) ~= "table" then return protected end
    if type(snapshot.Squad) == "table" then
        for _, slot in pairs(snapshot.Squad) do
            if type(slot) == "table" and slot.Key == key then protected[tonumber(slot.Copy) or 1] = true end
        end
    end
    if type(snapshot.Locks) == "table" and type(snapshot.Locks[key]) == "string" then
        local locks = snapshot.Locks[key]
        for copy = 1, #locks do
            if locks:sub(copy, copy) == "1" then protected[copy] = true end
        end
    end
    return protected
end
local function deleteEssence(key)
    if ShadowStats and type(ShadowStats.DeleteEssence) == "function" then
        local ok, value = pcall(ShadowStats.DeleteEssence, key)
        if ok and type(value) == "number" then return value end
    end
    return 1
end
local function drainGainQueue()
    if not autoDeleter or not ShadowRequest then return end
    local now = os.clock()
    local fresh = {}
    for _, gain in ipairs(gainQueue) do
        if not gain.confirmed and now - gain.at <= 20 then fresh[#fresh + 1] = gain end
    end
    gainQueue = fresh
    if lastAriseAt == 0 or now - lastAriseAt > 15 then return end
    if #confirmedGains == 0 then return end
    local reserved = {}
    local payload = {}
    local keptCount, protectedCount = 0, 0
    for _, gain in ipairs(confirmedGains) do
        local key = gain.key
        if matchesFilter(key) then
            keptCount += 1
        else
            local count = tonumber(inventoryStacks and inventoryStacks[key]) or 0
            local protected = protectedCopies(key)
            local picked
            for copy = count, 1, -1 do
                local id = key .. "#" .. tostring(copy)
                if
                    not protected[copy]
                    and not reserved[id]
                    and not (handledCopies[id] and now - handledCopies[id] < 20)
                then
                    picked = copy
                    reserved[id] = true
                    break
                end
            end
            if picked then
                payload[key] = payload[key] or {}
                payload[key][#payload[key] + 1] = picked
            else
                protectedCount += 1
            end
        end
    end
    table.clear(confirmedGains)
    if keptCount > 0 then
        deleterStatus:SetDescription(("Kept %d"):format(keptCount))
    elseif protectedCount > 0 then
        deleterStatus:SetDescription(("Protected %d"):format(protectedCount))
    end
    if next(payload) == nil then return end
    local ok = pcall(function() ShadowRequest:FireServer("DeleteMany", payload) end)
    if not ok then
        deleterStatus:SetDescription("Delete failed")
        return
    end
    local deleted = 0
    for key, copies in pairs(payload) do
        deleted += #copies
        for _, copy in ipairs(copies) do
            handledCopies[key .. "#" .. tostring(copy)] = os.clock()
        end
        stats.sessionEssence += deleteEssence(key) * #copies
    end
    setStatText("totalDeleted", stats.totalDeleted + deleted)
    setStatText("deleted", ("Deleted %d"):format(deleted))
end
local function queuedGainCount(key)
    local count = 0
    for _, gain in ipairs(gainQueue) do
        if gain.key == key and not gain.confirmed then
            count += 1
        end
    end
    return count
end
local function sweepNoMutation()
    if not autoCleanNoMutation or not ShadowRequest then return end
    if type(inventoryStacks) ~= "table" or type(inventorySnapshot) ~= "table" then return end
    local now = os.clock()
    local payload = {}
    for key, count in pairs(inventoryStacks) do
        local parsed = parseKey(key)
        if parsed and hasNoMutation(parsed) then
            local _, rarity = speciesInfo(parsed)
            if rarity ~= nil and not isMythicRarity(rarity) then
                local protected = protectedCopies(key)
                local copies = {}
                for copy = 1, tonumber(count) or 0 do
                    local id = key .. "#" .. tostring(copy)
                    if not protected[copy] and not (handledCopies[id] and now - handledCopies[id] < 20) then
                        copies[#copies + 1] = copy
                        handledCopies[id] = now
                    end
                end
                if #copies > 0 then payload[key] = copies end
            end
        end
    end
    if next(payload) == nil then return end
    local ok = pcall(function() ShadowRequest:FireServer("DeleteMany", payload) end)
    if not ok then
        deleterStatus:SetDescription("Delete failed")
        for key, copies in pairs(payload) do
            for _, copy in ipairs(copies) do
                handledCopies[key .. "#" .. tostring(copy)] = nil
            end
        end
        return
    end
    local deleted = 0
    for key, copies in pairs(payload) do
        deleted += #copies
        stats.sessionEssence += deleteEssence(key) * #copies
    end
    setStatText("totalDeleted", stats.totalDeleted + deleted)
    setStatText("deleted", ("Cleaned %d plain"):format(deleted))
end
local function startNoMutationCleanup()
    cleanupToken += 1
    local token = cleanupToken
    task.spawn(function()
        while active and autoCleanNoMutation and token == cleanupToken do
            sweepNoMutation()
            task.wait(3)
        end
    end)
end
local function mutationItems()
    local seen = { ["any mutation"] = true }
    local items = { "Any mutation" }
    if Config and type(Config.Mutations) == "table" and type(Config.Mutations.List) == "table" then
        for _, entry in ipairs(Config.Mutations.List) do
            local id = type(entry) == "table" and entry.Id or entry
            if type(id) == "string" and id ~= "" and id:lower() ~= "none" and not seen[id:lower()] then
                seen[id:lower()] = true
                items[#items + 1] = id
            end
        end
    end
    table.sort(items, function(a, b)
        if a == b then return false end
        if a == "Any mutation" then return true end
        if b == "Any mutation" then return false end
        return a < b
    end)
    return items
end
local function mutationLabelText()
    if keepFilter.mutationAny or #keepFilter.mutations == 0 then return "Any mutation" end
    if #keepFilter.mutations == 1 then return tostring(keepFilter.mutations[1]) end
    return ("%d selected"):format(#keepFilter.mutations)
end
local function mutationSelected(value)
    for _, id in ipairs(keepFilter.mutations) do
        if tostring(id):lower() == tostring(value):lower() then return true end
    end
    return false
end
local function mutationMultiSelect(parent, text)
    local items = mutationItems()
    local entries = {}
    local open = false
    local suppressToggle = false
    local columns = 2
    local menuHeight = math.ceil(#items / columns) * 27 + 5
    local function tween(instance, properties, duration)
        pcall(
            function()
                TweenService:Create(
                    instance,
                    TweenInfo.new(duration or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    properties
                ):Play()
            end
        )
    end
    local function addCorner(instance, radius)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius or 5)
        corner.Parent = instance
        return instance
    end
    local function addStroke(instance, transparency)
        local stroke = Instance.new("UIStroke")
        stroke.Color = THEME.Accent
        stroke.Transparency = transparency or 0.65
        stroke.Parent = instance
        return instance
    end
    local container = Instance.new("TextButton")
    container.Name = "MutationMultiSelect"
    container.Text = ""
    container.BackgroundColor3 = THEME.Panel
    container.BorderSizePixel = 0
    container.AutoButtonColor = false
    container.ClipsDescendants = true
    container.Size = UDim2.new(1, -20, 0, 52)
    container.Parent = parent.container
    addCorner(container, 7)
    addStroke(container, 0.7)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Gotham
    label.Position = UDim2.fromOffset(10, 15)
    label.Size = UDim2.new(0.5, -10, 0, 22)
    label.Text = "Mutations"
    label.TextColor3 = THEME.Text
    label.TextSize = 15
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container
    local selected = Instance.new("TextLabel")
    selected.AnchorPoint = Vector2.new(1, 0)
    selected.BackgroundColor3 = THEME.Main
    selected.BackgroundTransparency = 0.2
    selected.BorderSizePixel = 0
    selected.Font = Enum.Font.Gotham
    selected.Position = UDim2.new(1, -50, 0, 16)
    selected.Size = UDim2.fromOffset(120, 20)
    selected.Text = mutationLabelText()
    selected.TextColor3 = THEME.Muted
    selected.TextSize = 14
    selected.Parent = container
    addCorner(selected, 5)
    addStroke(selected, 0.75)
    local icon = Instance.new("ImageLabel")
    icon.AnchorPoint = Vector2.new(1, 0)
    icon.BackgroundTransparency = 1
    icon.Position = UDim2.new(1, -11, 0, 12)
    icon.Size = UDim2.fromOffset(26, 26)
    icon.Image = "rbxassetid://8498840035"
    icon.ImageColor3 = THEME.Accent
    icon.Parent = container
    local itemContainer = Instance.new("Frame")
    itemContainer.BackgroundTransparency = 1
    itemContainer.Position = UDim2.new(0, 5, 0, 55)
    itemContainer.Size = UDim2.new(1, -10, 0, 0)
    itemContainer.ClipsDescendants = true
    itemContainer.Parent = container
    local grid = Instance.new("UIGridLayout")
    grid.CellPadding = UDim2.fromOffset(6, 5)
    grid.CellSize = UDim2.new(0.5, -4, 0, 22)
    grid.FillDirection = Enum.FillDirection.Horizontal
    grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
    grid.VerticalAlignment = Enum.VerticalAlignment.Top
    grid.Parent = itemContainer
    local function isActive(entry)
        return (entry.any and keepFilter.mutationAny) or (not keepFilter.mutationAny and mutationSelected(entry.value))
    end
    local function refresh()
        selected.Text = mutationLabelText()
        task.spawn(function()
            task.wait()
            if selected.Parent then
                selected.Size = UDim2.fromOffset(math.clamp(selected.TextBounds.X + 20, 80, 150), 20)
            end
        end)
        for _, entry in ipairs(entries) do
            entry.button.Text = isActive(entry) and ("✓ " .. entry.value) or entry.value
        end
    end
    for _, value in ipairs(items) do
        local isAny = value == "Any mutation"
        local button = Instance.new("TextButton")
        button.BackgroundColor3 = THEME.PanelHover
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Font = Enum.Font.Gotham
        button.Text = value
        button.TextColor3 = THEME.Text
        button.TextSize = 14
        button.Parent = itemContainer
        addCorner(button, 5)
        entries[#entries + 1] = { button = button, value = value, any = isAny }
        button.MouseButton1Down:Connect(function() suppressToggle = true end)
        button.MouseButton1Up:Connect(function()
            task.spawn(function()
                task.wait()
                suppressToggle = false
            end)
        end)
        button.MouseEnter:Connect(function() tween(button, { BackgroundColor3 = THEME.Accent }, 0.12) end)
        button.MouseLeave:Connect(function() tween(button, { BackgroundColor3 = THEME.PanelHover }, 0.12) end)
        button.MouseButton1Click:Connect(function()
            if isAny then
                keepFilter.mutationAny = true
                table.clear(keepFilter.mutations)
            else
                if keepFilter.mutationAny then
                    keepFilter.mutationAny = false
                    table.clear(keepFilter.mutations)
                end
                local found, index = false, 0
                for i, id in ipairs(keepFilter.mutations) do
                    if tostring(id):lower() == value:lower() then
                        found, index = true, i
                        break
                    end
                end
                if found then
                    table.remove(keepFilter.mutations, index)
                else
                    keepFilter.mutations[#keepFilter.mutations + 1] = value
                end
                if #keepFilter.mutations == 0 then keepFilter.mutationAny = true end
            end
            persistFilter("mutationAny", keepFilter.mutationAny)
            persistFilter("mutations", keepFilter.mutations)
            refresh()
            task.spawn(function()
                task.wait()
                suppressToggle = false
            end)
        end)
    end
    local function resize() parent:_resize_tab() end
    local function toggleOpen()
        if suppressToggle then return end
        open = not open
        local height = open and menuHeight or 0
        tween(itemContainer, { Size = UDim2.new(1, -10, 0, height) }, 0.22)
        tween(container, { Size = UDim2.new(1, -20, 0, open and (52 + height) or 52) }, 0.22)
        tween(icon, { Rotation = open and 180 or 0 }, 0.22)
        task.spawn(function()
            task.wait(0.24)
            resize()
        end)
    end
    local hovered, down = false, false
    container.MouseEnter:Connect(function()
        hovered = true
        tween(container, { BackgroundColor3 = THEME.PanelHover }, 0.12)
    end)
    container.MouseLeave:Connect(function()
        hovered = false
        if not down then tween(container, { BackgroundColor3 = THEME.Panel }, 0.12) end
    end)
    container.MouseButton1Down:Connect(function()
        down = true
        tween(container, { BackgroundColor3 = THEME.Accent }, 0.12)
    end)
    listen(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            down = false
            tween(container, { BackgroundColor3 = hovered and THEME.PanelHover or THEME.Panel }, 0.12)
        end
    end)
    container.MouseButton1Click:Connect(toggleOpen)
    attachTooltip(container, text)
    refresh()
    resize()
    return {}
end
local function rarityItems()
    local items = { "Any Rarity" }
    if Config and type(Config.Shadows) == "table" and type(Config.Shadows.Rarities) == "table" then
        for name in pairs(Config.Shadows.Rarities) do
            if type(name) == "string" then items[#items + 1] = name end
        end
    end
    table.sort(items, function(a, b)
        if a == b then return false end
        if a == "Any Rarity" then return true end
        if b == "Any Rarity" then return false end
        return a < b
    end)
    return items
end
if AriseResult and AriseResult:IsA("RemoteEvent") then
    listen(AriseResult.OnClientEvent, function(result)
        if type(result) ~= "table" or not result.Worked or result.Expired then return end
        lastAriseAt = os.clock()
        deleterStatus:SetDescription("Watching for new shadow")
        task.delay(0.25, drainGainQueue)
    end)
end
if GainedRemote and GainedRemote:IsA("RemoteEvent") then
    listen(GainedRemote.OnClientEvent, function(arguments)
        local key = type(arguments) == "table" and arguments.Key or nil
        if type(key) ~= "string" or not parseKey(key) then return end
        gainQueue[#gainQueue + 1] = { key = key, at = os.clock() }
        deleterStatus:SetDescription("New shadow gained")
        task.delay(0.25, drainGainQueue)
    end)
end
if SyncRemote and SyncRemote:IsA("RemoteEvent") then
    listen(SyncRemote.OnClientEvent, function(snapshot)
        if type(snapshot) ~= "table" or type(snapshot.Stacks) ~= "table" then return end
        local stacks = {}
        for key, value in pairs(snapshot.Stacks) do
            stacks[key] = tonumber(value) or 0
        end
        if inventoryStacks then
            for key, count in pairs(stacks) do
                local diff = count - (inventoryStacks[key] or 0)
                if diff > 0 then
                    local take = math.min(diff, queuedGainCount(key))
                    for _, gain in ipairs(gainQueue) do
                        if take <= 0 then break end
                        if gain.key == key and not gain.confirmed then
                            gain.confirmed = true
                            confirmedGains[#confirmedGains + 1] = gain
                            take -= 1
                        end
                    end
                end
            end
        end
        inventoryStacks = stacks
        inventorySnapshot = snapshot
        drainGainQueue()
    end)
end
savedToggle(shadowFilter, "autoDeleter", {
    Name = "Auto Deleter",
    Tooltip = "Deletes only the shadow from the latest successful Arise when it fails the filter. Equipped and locked copies are skipped.",
    Callback = function(state)
        autoDeleter = state
        deleterStatus:SetDescription(state and "Watching Arise results" or "Idle")
        if not state then
            table.clear(gainQueue)
            table.clear(confirmedGains)
            lastAriseAt = 0
        end
    end,
})
element(shadowFilter, "Slider", {
    Name = "Minimum Stars",
    Default = keepFilter.minStars,
    Min = 1,
    Max = 5,
    Tooltip = "Minimum star count to keep. 1 = any star count.",
    Callback = function(value) persistFilter("minStars", math.floor(value)) end,
})
mutationMultiSelect(
    shadowFilter,
    "Any mutation keeps mutated shadows and deletes plain ones. Pick specific mutations to keep only those."
)
element(shadowFilter, "Dropdown", {
    Name = "Rarity",
    StartingText = keepFilter.rarity == "Any" and "Any Rarity" or keepFilter.rarity,
    Items = rarityItems(),
    Tooltip = "Required species rarity.",
    Callback = function(value) persistFilter("rarity", value == "Any Rarity" and "Any" or value) end,
})
local speciesBox = element(shadowFilter, "Textbox", {
    Name = "Species IDs",
    Placeholder = "Any",
    Tooltip = "Comma-separated species ID whitelist. Empty = any species.",
    Callback = function(text) persistFilter("species", text) end,
})
speciesBox:Set(keepFilter.species)
local shadowCleanup = makeSection(ShadowsTab, "Cleanup")
savedToggle(shadowCleanup, "autoCleanNoMutation", {
    Name = "Auto Delete Everything Without a Mutation",
    Tooltip = "Deletes every unequipped shadow without a mutation. Mythics and locked copies are kept.",
    Callback = function(state)
        autoCleanNoMutation = state
        if state then
            deleterStatus:SetDescription("Cleaning plain shadows")
            pcall(function() ShadowRequest:FireServer("Refresh") end)
            startNoMutationCleanup()
        else
            cleanupToken += 1
            deleterStatus:SetDescription("Idle")
        end
    end,
})
local statsSection = makeSection(StatsTab, "Statistics")
local webhookSection = makeSection(StatsTab, "Discord")
local settingsSection = makeSection(SettingsTab, "General")
hideGuiBtn = element(settingsSection, "Button", {
    Name = "Hide GUI",
    Tooltip = "Hides the menu and status panel. Press the configured toggle key to bring it back.",
    Callback = function() setGuiHidden(not (getgenv and getgenv().HushGuiHidden == true)) end,
})
makeToggleKeyRow(settingsSection, {
    Name = "Toggle GUI Key",
    Tooltip = "Click, then press a keyboard key to change the show/hide key. Default: Delete.",
})
element(settingsSection, "Button", {
    Name = "Kill GUI",
    Tooltip = "Destroys the menu and status panel and stops every running script and loop.",
    Danger = true,
    Callback = function()
        if killAll then pcall(killAll) end
    end,
})
savedToggle(statsSection, "showStats", {
    Name = "Show Status GUI",
    Tooltip = "Shows the small transparent status panel outside the main menu.",
    Callback = function(state) refreshStats() end,
})
for _, def in ipairs({
    { "farm", "AutoFarm", "Current route step or status." },
    { "train", "Training", "Current Auto Train spot or status." },
    { "fused", "Total Fused", "Fusion requests sent in this session." },
    { "deleted", "Total Deleted", "Shadows deleted by Auto Deleter and cleanup in this session." },
    { "essence", "Session Essence", "Essence gained from deletes in this session." },
    { "session", "Session Time", "Time since this script started." },
}) do
    savedToggle(statsSection, "stat_" .. def[1], {
        Name = def[2],
        Tooltip = def[3],
        GetInitial = function() return saved.stats.enabled[def[1]] == true end,
        SetInitial = function(state) saved.stats.enabled[def[1]] = state end,
        Callback = function(state) persistStat(def[1], state) end,
    })
end
savedToggle(webhookSection, "webhookEnabled", {
    Name = "Enable Webhook",
    Tooltip = "Sends a status message to Discord at the selected interval.",
    GetInitial = function() return saved.webhook.enabled == true end,
    SetInitial = function(state) saved.webhook.enabled = state end,
    Callback = function(state) persistWebhook("enabled", state) end,
})
local webhookUrl = element(webhookSection, "Textbox", {
    Name = "Webhook URL",
    Placeholder = "https://discord.com/api/webhooks/...",
    Tooltip = "Discord webhook URL.",
    Callback = function(text) persistWebhook("url", text) end,
})
webhookUrl:Set(saved.webhook.url or "")
local userIdBox = element(webhookSection, "Textbox", {
    Name = "Ping User ID",
    Placeholder = "Optional Discord user ID",
    Tooltip = "Discord user ID to mention in webhook messages.",
    Callback = function(text) persistWebhook("userId", text) end,
})
userIdBox:Set(saved.webhook.userId or "")
element(webhookSection, "Dropdown", {
    Name = "Interval",
    StartingText = saved.webhook.interval,
    Items = { "5min", "15min", "30min", "1Hour" },
    Tooltip = "How often the status message is sent. Changing it restarts the timer.",
    Callback = function(value)
        persistWebhook("interval", value)
        restartWebhookTimer()
    end,
})
element(webhookSection, "Button", {
    Name = "Send Status Now",
    Tooltip = "Sends a status message now. Needs the webhook enabled and a URL.",
    Callback = function() sendStatusWebhook(true) end,
})
styleWindow()
local function stopAll()
    active = false
    running = false
    walkToken += 1
    autoTrain = false
    trainToken += 1
    autoRebirth = false
    rebirthToken += 1
    autoFuse = false
    fuseToken += 1
    autoDeleter = false
    autoCleanNoMutation = false
    cleanupToken += 1
    webhookTimerToken += 1
    table.clear(gainQueue)
    table.clear(confirmedGains)
    lastAriseAt = 0
    inventoryStacks = nil
    inventorySnapshot = nil
    table.clear(handledCopies)
    for _, conn in ipairs(connections) do
        pcall(function() conn:Disconnect() end)
    end
    pcall(stopFly)
    pcall(setNoclip, false)
    pcall(setAntiAfk, false)
    pcall(setAutoRejoin, false)
    for key in pairs(perfState) do
        perfState[key] = false
        perfGen[key] = (perfGen[key] or 0) + 1
    end
    pcall(setPerf, "noParticles", false)
    for _, tag in ipairs({ "noShadows", "noParticles", "noFog", "noPost", "quality" }) do
        pcall(restore, tag)
    end
    pcall(setFpsCap, 60)
    cfg.fly = false
    cfg.noclip = false
    cfg.infiniteJump = false
end
if getgenv then getgenv().HushCleanup = stopAll end
killAll = function()
    if killed then return end
    killed = true
    if getgenv then
        getgenv().HushKillNextLoad = true
        getgenv().HushCleanup = nil
        getgenv().HushGuiHidden = false
    end
    pcall(stopAll)
    for _, gui in ipairs({ mainGui, statsGui, tooltipGui }) do
        if gui then pcall(function() gui:Destroy() end) end
    end
    local leftover = game.CoreGui:FindFirstChild("FluxLib")
    if leftover then pcall(function() leftover:Destroy() end) end
end
task.wait(0.3)
restoring = false
if fpsCap > 0 then setFpsCap(fpsCap) end
queueReload()
restartWebhookTimer()
