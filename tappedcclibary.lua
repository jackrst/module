--[[
    tapped.cc UI Library
    Linoria-compatible API — full visual restyle.
    Credits to Linoria dev(s) for the original base.
]]

local clonerefFunction = cloneref or clone_ref or clonereference or clone_reference
local function ncr(Object)
    if not clonerefFunction then return Object end
    local ok, res = pcall(clonerefFunction, Object)
    return ok and res or Object
end

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

local RenderStepped = RunService.RenderStepped
local LocalPlayer = Players.LocalPlayer
local Mouse = ncr(LocalPlayer:GetMouse())

local ScreenGui = ncr(Instance.new("ScreenGui"))
ScreenGui.Name = "tappedcc_ui"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.DisplayOrder = 999
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local Toggles = {}
local Options = {}
local ModalElement
local GetPlayersString, GetTeamsString

local Library = {
    Toggled = false,

    Toggles = Toggles,
    Options = Options,

    OpenedFrames = {},
    DependencyBoxes = {},
    ModeSelectOuters = {},

    FontColor = Color3.fromRGB(232, 234, 240),
    DimColor = Color3.fromRGB(122, 130, 150),
    MainColor = Color3.fromRGB(21, 24, 33),
    BackgroundColor = Color3.fromRGB(13, 15, 21),
    AccentColor = Color3.fromRGB(80, 175, 255),
    OutlineColor = Color3.fromRGB(40, 45, 62),
    RiskColor = Color3.fromRGB(255, 80, 80),
    TrackColor = Color3.fromRGB(34, 38, 52),

    Black = Color3.new(0, 0, 0),
    Font = Enum.Font.Gotham,

    ScreenGui = ScreenGui,
    NotifyOnError = true,
}
function Library:GetDarkerColor(Color)
    local H, S, V = Color3.toHSV(Color)
    return Color3.fromHSV(H, S, V / 1.6)
end
Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor)

-- ══════════════════════════════════════════════════════════════════════
-- Theme system: presets + live recolor of every themed element
-- ══════════════════════════════════════════════════════════════════════
Library.Themes = {
    ["tapped.cc"] = {
        Accent = Color3.fromRGB(80, 175, 255), Main = Color3.fromRGB(21, 24, 33),
        Background = Color3.fromRGB(13, 15, 21), Outline = Color3.fromRGB(40, 45, 62),
        Track = Color3.fromRGB(34, 38, 52), Font = Color3.fromRGB(232, 234, 240),
        Dim = Color3.fromRGB(122, 130, 150), Risk = Color3.fromRGB(255, 80, 80),
    },
    ["Arctic"] = {
        Accent = Color3.fromRGB(120, 225, 255), Main = Color3.fromRGB(16, 22, 30),
        Background = Color3.fromRGB(10, 14, 20), Outline = Color3.fromRGB(35, 50, 70),
        Track = Color3.fromRGB(28, 40, 55), Font = Color3.fromRGB(230, 242, 255),
        Dim = Color3.fromRGB(115, 140, 165), Risk = Color3.fromRGB(255, 90, 90),
    },
    ["Crimson"] = {
        Accent = Color3.fromRGB(255, 85, 85), Main = Color3.fromRGB(28, 18, 22),
        Background = Color3.fromRGB(18, 12, 15), Outline = Color3.fromRGB(65, 38, 45),
        Track = Color3.fromRGB(48, 30, 36), Font = Color3.fromRGB(245, 232, 235),
        Dim = Color3.fromRGB(160, 120, 128), Risk = Color3.fromRGB(255, 60, 60),
    },
    ["Emerald"] = {
        Accent = Color3.fromRGB(70, 230, 140), Main = Color3.fromRGB(16, 26, 20),
        Background = Color3.fromRGB(10, 17, 13), Outline = Color3.fromRGB(32, 60, 42),
        Track = Color3.fromRGB(26, 48, 34), Font = Color3.fromRGB(232, 245, 238),
        Dim = Color3.fromRGB(115, 150, 125), Risk = Color3.fromRGB(255, 80, 80),
    },
    ["Violet"] = {
        Accent = Color3.fromRGB(170, 120, 255), Main = Color3.fromRGB(22, 18, 32),
        Background = Color3.fromRGB(14, 11, 22), Outline = Color3.fromRGB(48, 38, 70),
        Track = Color3.fromRGB(38, 30, 56), Font = Color3.fromRGB(238, 234, 248),
        Dim = Color3.fromRGB(135, 125, 160), Risk = Color3.fromRGB(255, 80, 80),
    },
    ["Mono"] = {
        Accent = Color3.fromRGB(220, 220, 225), Main = Color3.fromRGB(22, 22, 24),
        Background = Color3.fromRGB(13, 13, 15), Outline = Color3.fromRGB(55, 55, 60),
        Track = Color3.fromRGB(40, 40, 45), Font = Color3.fromRGB(235, 235, 238),
        Dim = Color3.fromRGB(135, 135, 142), Risk = Color3.fromRGB(255, 80, 80),
    },
}

function Library:SetTheme(Theme)
    Theme = Library.Themes[Theme] or Theme
    if type(Theme) ~= "table" then return end

    local Swap = {}
    for _, Key in ipairs({ "Accent", "Main", "Background", "Outline", "Track", "Font", "Dim", "Risk" }) do
        local Old, New = Library[Key .. "Color"], Theme[Key]
        if Old and New then
            Swap[Old] = New
            Library[Key .. "Color"] = New
        end
    end
    Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor)

    for _, D in ScreenGui:GetDescendants() do
        for _, P in ipairs({ "BackgroundColor3", "BorderColor3", "TextColor3", "ImageColor3", "ScrollBarImageColor3", "Color", "PlaceholderColor3" }) do
            local ok, C = pcall(function() return D[P] end)
            if ok and typeof(C) == "Color3" and Swap[C] then
                pcall(function() D[P] = Swap[C] end)
            end
        end
    end

    -- refresh dynamic elements so accents/fills pick up the new theme
    for _, T in next, Toggles do pcall(function() T:Display() end) end
    for _, O in next, Options do
        pcall(function()
            if O.Type == "Slider" then O:Display()
            elseif O.Type == "Dropdown" then O:BuildDropdownList(); O:Display() end
        end)
    end
end

function Library:SafeCallback(f, ...)
    if not f then return end
    if not Library.NotifyOnError then return f(...) end
    local ok, err = pcall(f, ...)
    if not ok then
        local _, i = tostring(err):find(":%d+: ")
        return Library:Notify(i and tostring(err):sub(i + 1) or tostring(err), 4)
    end
end

function Library:AttemptSave()
    if Library.SaveManager then Library.SaveManager:Save() end
end

function Library:Create(Class, Properties)
    local Inst = Class
    if type(Class) == "string" then Inst = ncr(Instance.new(Class)) end
    for Prop, Val in next, Properties do Inst[Prop] = Val end
    return Inst
end

function Library:CreateLabel(Properties)
    local L = Library:Create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Library.Font,
        TextColor3 = Library.FontColor,
        TextSize = 13,
        TextStrokeTransparency = 1,
    })
    return Library:Create(L, Properties)
end

function Library:Round(Object, Radius)
    return Library:Create("UICorner", {CornerRadius = UDim.new(0, Radius or 4), Parent = Object})
end

function Library:MakeDraggable(Inst, Cutoff)
    Inst.Active = true
    Inst.InputBegan:Connect(function(Input)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local ObjPos = Vector2.new(Mouse.X - Inst.AbsolutePosition.X, Mouse.Y - Inst.AbsolutePosition.Y)
        if ObjPos.Y > (Cutoff or 30) then return end
        while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
            Inst.Position = UDim2.new(0, Mouse.X - ObjPos.X + (Inst.Size.X.Offset * Inst.AnchorPoint.X), 0, Mouse.Y - ObjPos.Y + (Inst.Size.Y.Offset * Inst.AnchorPoint.Y))
            RenderStepped:Wait()
        end
    end)
end

function Library:GetTextBounds(Text, Font, Size, Resolution)
    local B = TextService:GetTextSize(Text, Size, Font or Library.Font, Resolution or Vector2.new(1920, 1080))
    return B.X, B.Y
end

function Library:MapValue(Value, MinA, MaxA, MinB, MaxB)
    return (1 - ((Value - MinA) / (MaxA - MinA))) * MinB + ((Value - MinA) / (MaxA - MinA)) * MaxB
end

function Library:MouseIsOverOpenedFrame()
    for Frame in next, Library.OpenedFrames do
        local AP, AS = Frame.AbsolutePosition, Frame.AbsoluteSize
        if Mouse.X >= AP.X and Mouse.X <= AP.X + AS.X and Mouse.Y >= AP.Y and Mouse.Y <= AP.Y + AS.Y then
            return true
        end
    end
    return false
end

function Library:IsMouseOverFrame(Frame)
    local AP, AS = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AP.X and Mouse.X <= AP.X + AS.X and Mouse.Y >= AP.Y and Mouse.Y <= AP.Y + AS.Y
end

function Library:UpdateDependencyBoxes()
    for _, Depbox in next, Library.DependencyBoxes do
        Depbox:Update()
    end
end

function Library:AddToolTip(InfoStr, HoverInstance)
    local X, Y = Library:GetTextBounds(InfoStr, Library.Font, 12)
    local Tip = Library:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(20, 20, 26),
        BorderColor3 = Library.OutlineColor,
        Size = UDim2.fromOffset(X + 10, Y + 6),
        ZIndex = 500,
        Visible = false,
        Parent = ScreenGui,
    })
    Library:Round(Tip, 4)
    Library:Create("UISizeConstraint", {MaxSize = Vector2.new(350, 400), Parent = Tip})

    local Label = Library:CreateLabel({
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(5, 3),
        Size = UDim2.new(1, -10, 1, -6),
        TextSize = 12,
        TextColor3 = Library.DimColor,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 501,
        Text = InfoStr,
        Parent = Tip,
    })

    local Hovering = false
    HoverInstance.MouseEnter:Connect(function()
        if Library:MouseIsOverOpenedFrame() then return end
        Hovering = true
        Tip.Position = UDim2.fromOffset(Mouse.X + 14, Mouse.Y + 10)
        Tip.Visible = true
        while Hovering do
            RunService.Heartbeat:Wait()
            Tip.Position = UDim2.fromOffset(Mouse.X + 14, Mouse.Y + 10)
        end
    end)
    HoverInstance.MouseLeave:Connect(function()
        Hovering = false
        Tip.Visible = false
    end)
end

-- ══════════════════════════════════════════════════════════════════════
-- Loading screen (tapped.cc)
-- ══════════════════════════════════════════════════════════════════════
function Library:ShowLoadingScreen(Duration, OnComplete)
    Duration = Duration or 2.2

    local LS = Library:Create("Frame", {
        Name = "LoadingScreen",
        BackgroundColor3 = Color3.fromRGB(10, 10, 13),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 10000,
        Parent = ScreenGui,
    })

    local Stack = Library:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(520, 180),
        ZIndex = 10002,
        Parent = LS,
    })

    local function BrandLabel(Text, XAlign, Color, AnchorX, XOff)
        return Library:CreateLabel({
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 44,
            Text = Text,
            TextColor3 = Color,
            TextXAlignment = XAlign,
            TextYAlignment = Enum.TextYAlignment.Center,
            AnchorPoint = Vector2.new(AnchorX, 0.5),
            Position = UDim2.new(0.5, XOff, 0, 34),
            Size = UDim2.new(0, 260, 0, 60),
            TextTransparency = 1,
            ZIndex = 10003,
            Parent = Stack,
        })
    end

    local NameL = BrandLabel("tapped", Enum.TextXAlignment.Right, Color3.fromRGB(240, 240, 245), 1, -30)
    local TLD = BrandLabel(".cc", Enum.TextXAlignment.Left, Library.AccentColor, 0, 30)

    local Underline = Library:Create("Frame", {
        BackgroundColor3 = Library.AccentColor,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 76),
        Size = UDim2.new(0, 0, 0, 2),
        ZIndex = 10003,
        Parent = Stack,
    })
    Library:Round(Underline, 1)

    local Status = Library:CreateLabel({
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        Text = "initializing",
        TextColor3 = Color3.fromRGB(150, 150, 165),
        TextXAlignment = Enum.TextXAlignment.Center,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 118),
        Size = UDim2.new(0, 400, 0, 20),
        TextTransparency = 1,
        ZIndex = 10003,
        Parent = Stack,
    })

    local BarOuter = Library:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(30, 30, 40),
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 152),
        Size = UDim2.new(0, 340, 0, 3),
        BackgroundTransparency = 1,
        ZIndex = 10003,
        Parent = Stack,
    })
    Library:Round(BarOuter, 2)

    local BarFill = Library:Create("Frame", {
        BackgroundColor3 = Library.AccentColor,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 1, 0),
        ZIndex = 10004,
        Parent = BarOuter,
    })
    Library:Round(BarFill, 2)

    local Version = Library:CreateLabel({
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        Text = "tapped.cc",
        TextColor3 = Color3.fromRGB(90, 90, 105),
        TextXAlignment = Enum.TextXAlignment.Right,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -24, 1, -18),
        Size = UDim2.new(0, 160, 0, 18),
        TextTransparency = 1,
        ZIndex = 10003,
        Parent = LS,
    })

    task.spawn(function()
        task.wait(0.1)
        TweenService:Create(NameL, TweenInfo.new(0.45, Enum.EasingStyle.Quart), { TextTransparency = 0 }):Play()
        TweenService:Create(TLD, TweenInfo.new(0.45, Enum.EasingStyle.Quart), { TextTransparency = 0 }):Play()
        task.wait(0.3)
        local TW = NameL.TextBounds.X + TLD.TextBounds.X
        TweenService:Create(Underline, TweenInfo.new(0.6, Enum.EasingStyle.Quart), { Size = UDim2.new(0, TW, 0, 2) }):Play()
        TweenService:Create(BarOuter, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(Status, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
        TweenService:Create(Version, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
    end)

    local Messages = { "initializing", "loading modules", "building interface", "ready" }
    task.spawn(function()
        local Start = os.clock()
        local Last = 1
        while true do
            local El = os.clock() - Start
            if El >= Duration then break end
            local Pct = math.clamp(El / Duration, 0, 1)
            local Eased = 1 - (1 - Pct) ^ 3
            BarFill.Size = UDim2.new(Eased, 0, 1, 0)
            local Idx = math.min(#Messages, math.floor(Pct * #Messages) + 1)
            if Idx ~= Last then Last = Idx; Status.Text = Messages[Idx] end
            RenderStepped:Wait()
        end
        BarFill.Size = UDim2.new(1, 0, 1, 0)
        Status.Text = "ready"
    end)

    task.spawn(function()
        task.wait(Duration + 0.15)
        local FT = 0.4
        for _, o in ipairs({ NameL, TLD, Status, Version }) do
            TweenService:Create(o, TweenInfo.new(FT, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
        end
        TweenService:Create(Underline, TweenInfo.new(FT, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 2) }):Play()
        TweenService:Create(BarOuter, TweenInfo.new(FT * 0.6), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(BarFill, TweenInfo.new(FT * 0.6), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(LS, TweenInfo.new(FT, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
        task.wait(FT + 0.05)
        LS:Destroy()
        if OnComplete then OnComplete() end
    end)
end

-- ══════════════════════════════════════════════════════════════════════
-- Addons: ColorPicker + KeyPicker
-- ══════════════════════════════════════════════════════════════════════
local BaseAddons = {}

do
    local Funcs = {}

    function Funcs:AddColorPicker(Index, Info)
        assert(Info.Default, "AddColorPicker: Missing default value.")

        local Picker = {
            Value = Info.Default,
            Transparency = Info.Transparency or 0,
            Type = "ColorPicker",
            Title = type(Info.Title) == "string" and Info.Title or "Color picker",
            Callback = Info.Callback or function() end,
        }

        function Picker:SetHSVFromRGB(Color)
            local H, S, V = Color3.toHSV(Color)
            Picker.Hue, Picker.Saturation, Picker.Vib = H, S, V
        end
        Picker:SetHSVFromRGB(Picker.Value)

        -- swatch on the element label
        local Swatch = Library:Create("Frame", {
            BackgroundColor3 = Picker.Value,
            Size = UDim2.new(0, 26, 0, 13),
            ZIndex = 12,
            Parent = self.TextLabel,
        })
        Library:Round(Swatch, 3)
        if Picker.Transparency > 0 then
            Library:Create("ImageLabel", {
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                Image = "rbxassetid://12977615774",
                ZIndex = 11,
                Parent = Swatch,
            })
        end
        Picker.DisplayFrame = Swatch

        -- popup
        local Outer = Library:Create("Frame", {
            Name = "Color",
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Position = UDim2.fromOffset(Swatch.AbsolutePosition.X, Swatch.AbsolutePosition.Y + 18),
            Size = UDim2.fromOffset(236, Info.Transparency and 288 or 268),
            Visible = false,
            ZIndex = 60,
            Parent = ScreenGui,
        })
        Library:Round(Outer, 6)

        local Inner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 61,
            Parent = Outer,
        })
        Library:Round(Inner, 5)

        Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 16),
            TextSize = 12,
            Text = Picker.Title,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Library.DimColor,
            ZIndex = 62,
            Parent = Inner,
        })

        local function updPos()
            Outer.Position = UDim2.fromOffset(Swatch.AbsolutePosition.X, Swatch.AbsolutePosition.Y + 18)
        end
        Swatch:GetPropertyChangedSignal("AbsolutePosition"):Connect(updPos)
        task.spawn(updPos)

        -- SV map
        local SVOuter = Library:Create("Frame", {
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.fromOffset(6, 22),
            Size = UDim2.new(0, 196, 0, 196),
            ZIndex = 62,
            Parent = Inner,
        })
        local SVInner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 63,
            Parent = SVOuter,
        })
        Library:Round(SVInner, 3)
        local SVMap = Library:Create("ImageLabel", {
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            Image = "rbxassetid://4155801252",
            ZIndex = 64,
            Parent = SVInner,
        })
        local SVCursor = Library:Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(0, 7, 0, 7),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderColor3 = Color3.new(0, 0, 0),
            ZIndex = 65,
            Parent = SVMap,
        })
        Library:Round(SVCursor, 4)

        -- hue slider
        local HueOuter = Library:Create("Frame", {
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.fromOffset(208, 22),
            Size = UDim2.new(0, 14, 0, 196),
            ZIndex = 62,
            Parent = Inner,
        })
        local HueInner = Library:Create("Frame", {
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 63,
            Parent = HueOuter,
        })
        Library:Round(HueInner, 3)
        local Seq = {}
        for H = 0, 1, 0.05 do table.insert(Seq, ColorSequenceKeypoint.new(H, Color3.fromHSV(H, 1, 1))) end
        Library:Create("UIGradient", {Color = ColorSequence.new(Seq), Rotation = 90, Parent = HueInner})
        local HueCursor = Library:Create("Frame", {
            BackgroundColor3 = Color3.new(1, 1, 1),
            AnchorPoint = Vector2.new(0, 0.5),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 2),
            ZIndex = 64,
            Parent = HueInner,
        })

        -- hex + rgb boxes
        local function mkBox(X, W, Placeholder)
            local B = Library:Create("TextBox", {
                BackgroundColor3 = Library.MainColor,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Position = UDim2.fromOffset(X, 226),
                Size = UDim2.new(0, W, 0, 18),
                Font = Library.Font,
                PlaceholderColor3 = Color3.fromRGB(110, 110, 125),
                PlaceholderText = Placeholder,
                TextSize = 12,
                TextColor3 = Library.FontColor,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                ZIndex = 64,
                Parent = Inner,
            })
            Library:Round(B, 3)
            return B
        end
        local HexBox = mkBox(6, 108, "Hex")
        local RGBBox = mkBox(120, 110, "R, G, B")

        local TransOuter, TransInner, TransCursor
        if Info.Transparency then
            TransOuter = Library:Create("Frame", {
                BorderColor3 = Color3.new(0, 0, 0),
                Position = UDim2.fromOffset(6, 250),
                Size = UDim2.new(1, -12, 0, 12),
                ZIndex = 62,
                Parent = Inner,
            })
            TransInner = Library:Create("Frame", {
                BackgroundColor3 = Picker.Value,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 63,
                Parent = TransOuter,
            })
            Library:Round(TransInner, 3)
            Library:Create("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Image = "rbxassetid://12978095818",
                ZIndex = 64,
                Parent = TransInner,
            })
            TransCursor = Library:Create("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                AnchorPoint = Vector2.new(0.5, 0),
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(0, 1, 1, 0),
                ZIndex = 65,
                Parent = TransInner,
            })
        end

        -- context menu (right click swatch)
        local Ctx = {Container = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.fromOffset(90, 0),
            Visible = false,
            ZIndex = 70,
            Parent = ScreenGui,
        })}
        Library:Round(Ctx.Container, 4)
        local CtxLayout = Library:Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Ctx.Container,
        })
        local function CtxAdd(Str, Fn)
            local B = Library:CreateLabel({
                Active = true,
                Size = UDim2.new(1, -6, 0, 16),
                TextSize = 12,
                Text = Str,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 71,
                Parent = Ctx.Container,
            })
            B.InputBegan:Connect(function(I)
                if I.UserInputType == Enum.UserInputType.MouseButton1 then Fn(); Ctx.Container.Visible = false end
            end)
        end
        CtxAdd("Copy HEX", function()
            pcall(setclipboard, Picker.Value:ToHex())
            Library:Notify("Copied hex: #" .. Picker.Value:ToHex(), 2)
        end)
        CtxAdd("Copy RGB", function()
            pcall(setclipboard, table.concat({ math.floor(Picker.Value.R * 255), math.floor(Picker.Value.G * 255), math.floor(Picker.Value.B * 255) }, ", "))
            Library:Notify("Copied RGB values", 2)
        end)
        CtxAdd("Paste", function()
            if not Library.ColorClipboard then return Library:Notify("No color copied yet", 2) end
            Picker:SetValueRGB(Library.ColorClipboard)
        end)
        CtxAdd("Copy color", function()
            Library.ColorClipboard = Picker.Value
            Library:Notify("Color saved to clipboard", 2)
        end)

        function Picker:Display()
            Picker.Value = Color3.fromHSV(Picker.Hue, Picker.Saturation, Picker.Vib)
            SVInner.BackgroundColor3 = Color3.fromHSV(Picker.Hue, 1, 1)
            Swatch.BackgroundColor3 = Color3.new(Picker.Value.R, Picker.Value.G, Picker.Value.B)
            Swatch.BackgroundTransparency = Picker.Transparency

            if TransInner then
                TransInner.BackgroundColor3 = Picker.Value
                TransCursor.Position = UDim2.new(1 - Picker.Transparency, 0, 0, 0)
            end

            SVCursor.Position = UDim2.new(Picker.Saturation, 0, 1 - Picker.Vib, 0)
            HueCursor.Position = UDim2.new(0, 0, Picker.Hue, 0)
            HexBox.Text = "#" .. Picker.Value:ToHex()
            RGBBox.Text = table.concat({ math.floor(Picker.Value.R * 255), math.floor(Picker.Value.G * 255), math.floor(Picker.Value.B * 255) }, ", ")

            Library:SafeCallback(Picker.Callback, Picker.Value)
            Library:SafeCallback(Picker.Changed, Picker.Value)
        end

        function Picker:OnChanged(Func)
            Picker.Changed = Func
            Func(Picker.Value)
        end

        function Picker:Show()
            for F in next, Library.OpenedFrames do
                if F.Name == "Color" then F.Visible = false; Library.OpenedFrames[F] = nil end
            end
            Outer.Visible = true
            Library.OpenedFrames[Outer] = true
        end
        function Picker:Hide()
            Outer.Visible = false
            Library.OpenedFrames[Outer] = nil
        end

        function Picker:SetValue(HSV, Transparency)
            Picker.Transparency = Transparency or 0
            Picker:SetHSVFromRGB(Color3.fromHSV(HSV[1], HSV[2], HSV[3]))
            Picker:Display()
            Library:UpdateDependencyBoxes()
        end
        function Picker:SetValueRGB(Color, Transparency)
            Picker.Transparency = Transparency or 0
            Picker:SetHSVFromRGB(Color)
            Picker:Display()
            Library:UpdateDependencyBoxes()
        end

        SVMap.InputBegan:Connect(function(I)
            if I.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                local MinX, MaxX = SVMap.AbsolutePosition.X, SVMap.AbsolutePosition.X + SVMap.AbsoluteSize.X
                local MinY, MaxY = SVMap.AbsolutePosition.Y, SVMap.AbsolutePosition.Y + SVMap.AbsoluteSize.Y
                Picker.Saturation = (math.clamp(Mouse.X, MinX, MaxX) - MinX) / (MaxX - MinX)
                Picker.Vib = 1 - ((math.clamp(Mouse.Y, MinY, MaxY) - MinY) / (MaxY - MinY))
                Picker:Display()
                RenderStepped:Wait()
            end
            Library:AttemptSave()
        end)

        HueInner.InputBegan:Connect(function(I)
            if I.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                local MinY = HueInner.AbsolutePosition.Y
                local MaxY = MinY + HueInner.AbsoluteSize.Y
                Picker.Hue = (math.clamp(Mouse.Y, MinY, MaxY) - MinY) / (MaxY - MinY)
                Picker:Display()
                RenderStepped:Wait()
            end
            Library:AttemptSave()
        end)

        if TransInner then
            TransInner.InputBegan:Connect(function(I)
                if I.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                    local MinX = TransInner.AbsolutePosition.X
                    local MaxX = MinX + TransInner.AbsoluteSize.X
                    Picker.Transparency = 1 - ((math.clamp(Mouse.X, MinX, MaxX) - MinX) / (MaxX - MinX))
                    Picker:Display()
                    RenderStepped:Wait()
                end
                Library:AttemptSave()
            end)
        end

        HexBox.FocusLost:Connect(function(Enter)
            if Enter then
                local ok, c = pcall(Color3.fromHex, HexBox.Text)
                if ok and typeof(c) == "Color3" then Picker.Hue, Picker.Saturation, Picker.Vib = Color3.toHSV(c) end
            end
            Picker:Display()
        end)
        RGBBox.FocusLost:Connect(function(Enter)
            if Enter then
                local r, g, b = RGBBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
                if r and g and b then Picker.Hue, Picker.Saturation, Picker.Vib = Color3.toHSV(Color3.fromRGB(r, g, b)) end
            end
            Picker:Display()
        end)

        Swatch.InputBegan:Connect(function(I)
            if I.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                if Outer.Visible then Picker:Hide() else Ctx.Container.Visible = false; Picker:Show() end
            elseif I.UserInputType == Enum.UserInputType.MouseButton2 and not Library:MouseIsOverOpenedFrame() then
                Ctx.Container.Position = UDim2.fromOffset(Swatch.AbsolutePosition.X + Swatch.AbsoluteSize.X + 4, Swatch.AbsolutePosition.Y)
                Ctx.Container.Visible = true
                Picker:Hide()
            end
        end)

        UserInputService.InputBegan:Connect(function(I)
            if I.UserInputType == Enum.UserInputType.MouseButton1 then
                local AP, AS = Outer.AbsolutePosition, Outer.AbsoluteSize
                if Mouse.X < AP.X or Mouse.X > AP.X + AS.X or Mouse.Y < AP.Y - 20 or Mouse.Y > AP.Y + AS.Y then
                    Picker:Hide()
                end
                if not Library:IsMouseOverFrame(Ctx.Container) then Ctx.Container.Visible = false end
            end
        end)

        Options[Index] = Picker
        Picker:Display()
        return Picker
    end

    function Funcs:AddKeyPicker(Index, Info)
        assert(Info.Default, "AddKeyPicker: Missing default value.")

        local KeyPicker = {
            Value = Info.Default,
            Toggled = false,
            Mode = Info.Mode or "Toggle",
            Type = "KeyPicker",
            Callback = Info.Callback or function() end,
            ChangedCallback = Info.ChangedCallback or function() end,
            SyncToggleState = Info.SyncToggleState or false,
        }
        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle" }
            KeyPicker.Mode = "Toggle"
        end

        local PickOuter = Library:Create("Frame", {
            BackgroundColor3 = Library.TrackColor,
            Size = UDim2.new(0, 30, 0, 15),
            ZIndex = 12,
            Parent = self.TextLabel,
        })
        Library:Round(PickOuter, 4)

        local PickInner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 13,
            Parent = PickOuter,
        })
        Library:Round(PickInner, 3)

        local KeyLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 11,
            Text = Info.Default,
            ZIndex = 14,
            Parent = PickInner,
        })

        -- mode select popup
        local ModeOuter = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Position = UDim2.fromOffset(self.TextLabel.AbsolutePosition.X + self.TextLabel.AbsoluteSize.X + 4, self.TextLabel.AbsolutePosition.Y),
            Size = UDim2.new(0, 70, 0, 0),
            Visible = false,
            ZIndex = 70,
            Parent = ScreenGui,
        })
        Library:Round(ModeOuter, 4)
        Library.ModeSelectOuters[ModeOuter] = true
        self.TextLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            ModeOuter.Position = UDim2.fromOffset(self.TextLabel.AbsolutePosition.X + self.TextLabel.AbsoluteSize.X + 4, self.TextLabel.AbsolutePosition.Y)
        end)
        local ModeLayout = Library:Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ModeOuter,
        })
        Library:Create("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), Parent = ModeOuter})

        -- HUD bind row (shown only while active)
        local HudLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 16),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = false,
            ZIndex = 110,
            Parent = Library.KeybindContainer,
        }, true)

        function KeyPicker:Update()
            if Info.NoUI then return end
            local Active = KeyPicker:GetState()
            HudLabel.Visible = Active
            if Active then
                HudLabel.Text = string.format("[%s] %s (%s)", KeyPicker.Value, Info.Text or Index, KeyPicker.Mode)
                HudLabel.TextColor3 = Library.AccentColor
            else
                HudLabel.TextColor3 = Library.FontColor
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then return true
            elseif KeyPicker.Mode == "Hold" then
                if KeyPicker.Value == "None" then return false end
                if KeyPicker.Value == "MB2" then
                    return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
                end
                return UserInputService:IsKeyDown(Enum.KeyCode[KeyPicker.Value])
            else
                return KeyPicker.Toggled
            end
        end

        local ModeButtons = {}

        function KeyPicker:SetValue(Data)
            if type(Data) ~= "table" then Data = { Data, KeyPicker.Mode or "Toggle" } end
            local Key = Data[1]
            if typeof(Key) ~= "string" or Key == "" then Key = Info.Default or "None" end
            local Mode = Data[2]
            if typeof(Mode) ~= "string" or not ModeButtons[Mode] then Mode = KeyPicker.Mode or "Toggle" end
            KeyLabel.Text = Key
            KeyPicker.Value = Key
            ModeButtons[Mode]:Select()
            Library:SafeCallback(KeyPicker.Callback, Key)
            KeyPicker:Update()
            Library:UpdateDependencyBoxes()
        end

        function KeyPicker:OnClick(Func) KeyPicker.Clicked = Func end
        function KeyPicker:OnChanged(Func) KeyPicker.Changed = Func; Func(KeyPicker.Value) end

        if self.Addons then table.insert(self.Addons, KeyPicker) end

        function KeyPicker:DoClick()
            if self.Type == "Toggle" and KeyPicker.SyncToggleState then
                self:SetValue(not self.Value)
            end
            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)
        end

        local Picking = false
        PickOuter.InputBegan:Connect(function(I)
            if I.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                Picking = true
                KeyLabel.Text = ""
                local Break, Text = false, ""
                task.spawn(function()
                    while not Break do
                        if Text == "..." then Text = "" end
                        Text = Text .. "."
                        KeyLabel.Text = Text
                        task.wait(0.35)
                    end
                end)
                task.wait(0.15)
                local Ev
                Ev = UserInputService.InputBegan:Connect(function(Inp)
                    local Key
                    if Inp.UserInputType == Enum.UserInputType.Keyboard then Key = Inp.KeyCode.Name
                    elseif Inp.UserInputType == Enum.UserInputType.MouseButton2 then Key = "MB2"
                    elseif Inp.UserInputType == Enum.UserInputType.MouseButton1 then Key = "None" end
                    Break = true; Picking = false
                    KeyLabel.Text = Key
                    KeyPicker.Value = Key
                    Library:SafeCallback(KeyPicker.Callback, Key)
                    KeyPicker:Update()
                    Library:SafeCallback(KeyPicker.ChangedCallback, Key)
                    Library:SafeCallback(KeyPicker.Changed, Key)
                    Library:AttemptSave()
                    Ev:Disconnect()
                end)
            elseif I.UserInputType == Enum.UserInputType.MouseButton2 and not Library:MouseIsOverOpenedFrame() and not Picking then
                ModeOuter.Visible = true
            end
        end)

        -- mode buttons
        local Modes = Info.Modes or { "Always", "Toggle", "Hold" }
        for _, Mode in next, Modes do
            local MB = {}
            local L = Library:CreateLabel({
                Active = true,
                Size = UDim2.new(1, 0, 0, 16),
                TextSize = 12,
                Text = Mode,
                ZIndex = 71,
                Parent = ModeOuter,
            })
            function MB:Select()
                local Old = KeyPicker.Mode
                for _, B in next, ModeButtons do B:Deselect() end
                KeyPicker.Mode = Mode
                if Old ~= Mode then
                    if Mode == "Hold" and Old == "Toggle" and KeyPicker.Toggled then
                        KeyPicker.Toggled = false
                        Library:SafeCallback(KeyPicker.Callback, false)
                    elseif Mode == "Toggle" and Old == "Hold" then
                        if KeyPicker.Value ~= "None" then
                            local Held = KeyPicker.Value == "MB2" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or UserInputService:IsKeyDown(Enum.KeyCode[KeyPicker.Value])
                            if Held then
                                KeyPicker.Toggled = true
                                Library:SafeCallback(KeyPicker.Callback, true)
                            end
                        end
                    end
                end
                L.TextColor3 = Library.AccentColor
            end
            function MB:Deselect() KeyPicker.Mode = nil; L.TextColor3 = Library.FontColor end
            L.InputBegan:Connect(function(I)
                if I.UserInputType == Enum.UserInputType.MouseButton1 then
                    MB:Select()
                    ModeOuter.Visible = false
                    Library:AttemptSave()
                end
            end)
            if Mode == KeyPicker.Mode then MB:Select() end
            ModeButtons[Mode] = MB
        end
        ModeLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            ModeOuter.Size = UDim2.new(0, 70, 0, ModeLayout.AbsoluteContentSize.Y + 8)
        end)

        local BeganConn = UserInputService.InputBegan:Connect(function(I, Processed)
            if Processed then return end
            if not Picking then
                if KeyPicker.Mode == "Toggle" and I.UserInputType == Enum.UserInputType.Keyboard and I.KeyCode.Name == KeyPicker.Value then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    if (I.UserInputType == Enum.UserInputType.Keyboard and I.KeyCode.Name == KeyPicker.Value) or (KeyPicker.Value == "MB2" and I.UserInputType == Enum.UserInputType.MouseButton2) then
                        Library:SafeCallback(KeyPicker.Callback, true)
                        if KeyPicker.Clicked then Library:SafeCallback(KeyPicker.Clicked, true) end
                    end
                end
                KeyPicker:Update()
            end
            if I.UserInputType == Enum.UserInputType.MouseButton1 then
                local AP, AS = ModeOuter.AbsolutePosition, ModeOuter.AbsoluteSize
                if Mouse.X < AP.X or Mouse.X > AP.X + AS.X or Mouse.Y < AP.Y or Mouse.Y > AP.Y + AS.Y then
                    ModeOuter.Visible = false
                end
            end
        end)

        local EndedConn = UserInputService.InputEnded:Connect(function(I, Processed)
            if Processed then return end
            if not Picking then
                if KeyPicker.Mode == "Hold" and ((I.UserInputType == Enum.UserInputType.Keyboard and I.KeyCode.Name == KeyPicker.Value) or (KeyPicker.Value == "MB2" and I.UserInputType == Enum.UserInputType.MouseButton2)) then
                    Library:SafeCallback(KeyPicker.Callback, false)
                    if KeyPicker.Clicked then Library:SafeCallback(KeyPicker.Clicked, false) end
                end
                KeyPicker:Update()
            end
        end)

        function KeyPicker:Destroy()
            BeganConn:Disconnect(); EndedConn:Disconnect()
            Library.ModeSelectOuters[ModeOuter] = nil
            ModeOuter:Destroy()
        end
        PickOuter.Destroying:Connect(function() KeyPicker:Destroy() end)

        KeyPicker:Update()
        Options[Index] = KeyPicker
        return KeyPicker
    end

    BaseAddons.__index = Funcs
end

-- ══════════════════════════════════════════════════════════════════════
-- Groupbox elements
-- ══════════════════════════════════════════════════════════════════════
local BaseGroupbox = {}

do
    local Funcs = {}

    function Funcs:AddBlank(Size)
        Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Size),
            ZIndex = 1,
            Parent = self.Container,
        })
    end

    function Funcs:AddLabel(Text, DoesWrap, ToolTip)
        local Label = {}
        local Container = self.Container

        local TL = Library:CreateLabel({
            Size = UDim2.new(1, -4, 0, 15),
            TextSize = 13,
            Text = Text,
            TextWrapped = DoesWrap or false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Library.DimColor,
            ZIndex = 5,
            Parent = Container,
        })

        if DoesWrap then
            TL.Size = UDim2.new(1, -4, 0, select(2, Library:GetTextBounds(Text, Library.Font, 13, Vector2.new(TL.AbsoluteSize.X, math.huge))))
        else
            Library:Create("UIListLayout", {
                Padding = UDim.new(0, 4),
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = TL,
            })
        end

        Label.TextLabel = TL
        Label.Container = Container
        local ParentGB = self

        function Label:SetText(T)
            TL.Text = T
            if DoesWrap then
                TL.Size = UDim2.new(1, -4, 0, select(2, Library:GetTextBounds(T, Library.Font, 13, Vector2.new(TL.AbsoluteSize.X, math.huge))))
            end
            ParentGB:Resize()
        end

        if not DoesWrap then setmetatable(Label, BaseAddons) end

        self:AddBlank(4)
        self:Resize()
        if type(ToolTip) == "string" then Library:AddToolTip(ToolTip, TL) end
        return Label
    end

    function Funcs:AddButton(...)
        local Button = {}
        local function Params(Obj, ...)
            local P = select(1, ...)
            if type(P) == "table" then
                Obj.Text, Obj.Func, Obj.DoubleClick, Obj.Tooltip = P.Text, P.Func, P.DoubleClick, P.Tooltip
            else
                Obj.Text, Obj.Func = select(1, ...), select(2, ...)
            end
            assert(type(Obj.Func) == "function", "AddButton: `Func` callback is missing.")
        end
        Params(Button, ...)

        local function BaseBtn(B)
            local Outer = Library:Create("Frame", {
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Size = UDim2.new(1, -4, 0, 20),
                ZIndex = 5,
            })
            local Inner = Library:Create("Frame", {
                BackgroundColor3 = Library.MainColor,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 6,
                Parent = Outer,
            })
            Library:Round(Inner, 4)
            local Label = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0),
                TextSize = 13,
                Text = B.Text,
                ZIndex = 7,
                Parent = Inner,
            })
            Outer.MouseEnter:Connect(function() Inner.BackgroundColor3 = Color3.fromRGB(38, 38, 50) end)
            Outer.MouseLeave:Connect(function() Inner.BackgroundColor3 = Library.MainColor end)
            return Outer, Inner, Label
        end

        local function Events(B)
            local function WaitEv(Event, timeout, validator)
                local Bind = ncr(Instance.new("BindableEvent"))
                local Conn = Event:Once(function(...)
                    if type(validator) == "function" and validator(...) then Bind:Fire(true) else Bind:Fire(false) end
                end)
                task.delay(timeout, function() Conn:Disconnect(); Bind:Fire(false) end)
                return Bind.Event:Wait()
            end
            local function Valid(I)
                return I.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame()
            end
            B.Outer.InputBegan:Connect(function(I)
                if not Valid(I) or B.Locked then return end
                if B.DoubleClick then
                    B.Label.TextColor3 = Library.RiskColor
                    B.Label.Text = "Are you sure?"
                    B.Locked = true
                    local Yes = WaitEv(B.Outer.InputBegan, 0.5, Valid)
                    B.Label.TextColor3 = Library.FontColor
                    B.Label.Text = B.Text
                    task.defer(rawset, B, "Locked", false)
                    if Yes then Library:SafeCallback(B.Func) end
                    return
                end
                Library:SafeCallback(B.Func)
            end)
        end

        Button.Outer, Button.Inner, Button.Label = BaseBtn(Button)
        Button.Outer.Parent = self.Container
        Events(Button)

        function Button:AddTooltip(T)
            if type(T) == "string" then Library:AddToolTip(T, self.Outer) end
            return self
        end

        function Button:AddButton(...)
            local Sub = {}
            Params(Sub, ...)
            self.Outer.Size = UDim2.new(0.5, -2, 0, 20)
            Sub.Outer, Sub.Inner, Sub.Label = BaseBtn(Sub)
            Sub.Outer.Position = UDim2.new(0.5, 2, 0, 0)
            Sub.Outer.Size = UDim2.new(0.5, -2, 0, 20)
            Sub.Outer.Parent = self.Outer
            function Sub:AddTooltip(T)
                if type(T) == "string" then Library:AddToolTip(T, self.Outer) end
                return Sub
            end
            if type(Sub.Tooltip) == "string" then Sub:AddTooltip(Sub.Tooltip) end
            Events(Sub)
            return Sub
        end

        if type(Button.Tooltip) == "string" then Button:AddTooltip(Button.Tooltip) end
        self:AddBlank(5)
        self:Resize()
        return Button
    end

    function Funcs:AddDivider()
        self:AddBlank(3)
        local Outer = Library:Create("Frame", {
            BackgroundColor3 = Library.OutlineColor,
            BorderSizePixel = 0,
            Size = UDim2.new(1, -4, 0, 1),
            ZIndex = 5,
            Parent = self.Container,
        })
        Library:Create("UIPadding", {PaddingLeft = UDim.new(0, 0), Parent = Outer})
        self:AddBlank(7)
        self:Resize()
    end

    function Funcs:AddInput(Index, Info)
        assert(Info.Text, "AddInput: Missing `Text` string.")

        local Box = {
            Value = Info.Default or "",
            Numeric = Info.Numeric or false,
            Finished = Info.Finished or false,
            Type = "Input",
            Callback = Info.Callback or function() end,
        }

        Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 14),
            TextSize = 13,
            Text = Info.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Library.DimColor,
            ZIndex = 5,
            Parent = self.Container,
        })
        self:AddBlank(2)

        local Outer = Library:Create("Frame", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            Size = UDim2.new(1, -4, 0, 20),
            ZIndex = 5,
            Parent = self.Container,
        })
        local Inner = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = Outer,
        })
        Library:Round(Inner, 4)

        local TB = Library:Create("TextBox", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(7, 0),
            Size = UDim2.new(1, -14, 1, 0),
            Font = Library.Font,
            PlaceholderColor3 = Color3.fromRGB(100, 100, 115),
            PlaceholderText = Info.Placeholder or "",
            Text = Info.Default or "",
            TextColor3 = Library.FontColor,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 7,
            Parent = Inner,
        })

        if type(Info.Tooltip) == "string" then Library:AddToolTip(Info.Tooltip, Outer) end

        function Box:SetValue(T)
            if Info.MaxLength and #T > Info.MaxLength then T = T:sub(1, Info.MaxLength) end
            if Box.Numeric and (not tonumber(T)) and #T > 0 then T = Box.Value end
            Box.Value = T
            TB.Text = T
            Library:SafeCallback(Box.Callback, Box.Value)
            Library:SafeCallback(Box.Changed, Box.Value)
        end

        if Box.Finished then
            TB.FocusLost:Connect(function(Enter)
                if Enter then Box:SetValue(TB.Text); Library:AttemptSave() end
            end)
        else
            TB:GetPropertyChangedSignal("Text"):Connect(function()
                Box:SetValue(TB.Text)
            end)
        end

        function Box:OnChanged(F)
            Box.Changed = F
            F(Box.Value)
        end

        self:AddBlank(5)
        self:Resize()
        Options[Index] = Box
        return Box
    end

    function Funcs:AddToggle(Index, Info)
        assert(Info.Text, "AddToggle: Missing `Text` string.")

        local Toggle = {
            Value = Info.Default or false,
            Type = "Toggle",
            Callback = Info.Callback or function() end,
            Addons = {},
            Risky = Info.Risky,
        }

        -- pill toggle (right side) + click region over full row
        local Row = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -4, 0, 18),
            ZIndex = 5,
            Parent = self.Container,
        })

        local Track = Library:Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0, 30, 0, 15),
            BackgroundColor3 = Library.TrackColor,
            ZIndex = 6,
            Parent = Row,
        })
        Library:Round(Track, 8)
        local Knob = Library:Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.new(0, 11, 0, 11),
            BackgroundColor3 = Color3.fromRGB(200, 200, 210),
            ZIndex = 7,
            Parent = Track,
        })
        Library:Round(Knob, 6)

        local TL = Library:CreateLabel({
            Size = UDim2.new(1, -40, 1, 0),
            TextSize = 13,
            Text = Info.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = Row,
        })
        if Toggle.Risky then TL.TextColor3 = Library.RiskColor end

        Library:Create("UIListLayout", {
            Padding = UDim.new(0, 4),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TL,
        })

        local Click = Library:Create("TextButton", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Text = "",
            ZIndex = 8,
            Parent = Row,
        })

        if type(Info.Tooltip) == "string" then Library:AddToolTip(Info.Tooltip, Click) end

        function Toggle:Display()
            local On = Toggle.Value
            Track.BackgroundColor3 = On and Library.AccentColor or Library.TrackColor
            Knob.BackgroundColor3 = On and Color3.new(1, 1, 1) or Color3.fromRGB(170, 170, 185)
            TweenService:Create(Knob, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
                Position = UDim2.new(0, On and 22 or 8, 0.5, 0),
            }):Play()
        end


        function Toggle:UpdateColors() Toggle:Display() end

        function Toggle:OnChanged(F)
            Toggle.Changed = F
            F(Toggle.Value)
        end

        function Toggle:SetValue(B)
            B = not not B
            Toggle.Value = B
            Toggle:Display()
            for _, Ad in next, Toggle.Addons do
                if Ad.Type == "KeyPicker" and Ad.SyncToggleState then
                    Ad.Toggled = B
                    Ad:Update()
                end
            end
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
            Library:UpdateDependencyBoxes()
        end

        Click.InputBegan:Connect(function(I)
            if I.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                Toggle:SetValue(not Toggle.Value)
                Library:AttemptSave()
            end
        end)

        Toggle:Display()
        self:AddBlank(Info.BlankSize or 4)
        self:Resize()

        Toggle.TextLabel = TL
        Toggle.Container = self.Container
        setmetatable(Toggle, BaseAddons)

        Toggles[Index] = Toggle
        Library:UpdateDependencyBoxes()
        return Toggle
    end

    function Funcs:AddSlider(Index, Info)
        assert(Info.Default, "AddSlider: Missing default value.")
        assert(Info.Text, "AddSlider: Missing slider Text.")
        assert(Info.Min, "AddSlider: Missing minimum value.")
        assert(Info.Max, "AddSlider: Missing maximum value.")
        assert(Info.Rounding ~= nil, "AddSlider: Missing rounding value.")

        local Slider = {
            Value = Info.Default,
            Min = Info.Min,
            Max = Info.Max,
            Rounding = Info.Rounding,
            Type = "Slider",
            Callback = Info.Callback or function() end,
        }

        -- label + value row
        local TopRow = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -4, 0, 14),
            ZIndex = 5,
            Parent = self.Container,
        })
        local NameL = Library:CreateLabel({
            Size = UDim2.new(0.55, 0, 1, 0),
            TextSize = 13,
            Text = Info.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = TopRow,
        })
        local ValL = Library:CreateLabel({
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0.45, 0, 1, 0),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextColor3 = Library.DimColor,
            ZIndex = 6,
            Parent = TopRow,
        })
        self:AddBlank(2)

        -- track
        local Track = Library:Create("Frame", {
            BackgroundColor3 = Library.TrackColor,
            BorderSizePixel = 0,
            Size = UDim2.new(1, -4, 0, 6),
            ZIndex = 5,
            Parent = self.Container,
        })
        Library:Round(Track, 3)
        local Fill = Library:Create("Frame", {
            BackgroundColor3 = Library.AccentColor,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 0, 1, 0),
            ZIndex = 6,
            Parent = Track,
        })
        Library:Round(Fill, 3)
        Library:Create("UISizeConstraint", {MinSize = Vector2.new(4, 0), Parent = Fill})

        local Click = Library:Create("TextButton", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 10),
            Position = UDim2.new(0, 0, 0.5, -5),
            Text = "",
            ZIndex = 7,
            Parent = Track,
        })

        if type(Info.Tooltip) == "string" then Library:AddToolTip(Info.Tooltip, Track) end

        function Slider:UpdateColors()
            Fill.BackgroundColor3 = Library.AccentColor
        end

        function Slider:Display()
            local Suffix = Info.Suffix or ""
            ValL.Text = tostring(Slider.Value) .. Suffix
            local Pct = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.new(math.clamp(Pct, 0, 1), 0, 1, 0)
        end

        function Slider:OnChanged(F)
            Slider.Changed = F
            F(Slider.Value)
        end

        local function Round(V)
            if Slider.Rounding == 0 then return math.floor(V + 0.5) end
            return tonumber(string.format("%." .. Slider.Rounding .. "f", V))
        end

        function Slider:GetValueFromX(x)
            local rel = math.clamp((x - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
            return Round(Library:MapValue(rel, 0, 1, Slider.Min, Slider.Max))
        end

        function Slider:SetValue(S)
            local N = tonumber(S)
            if not N then return end
            N = math.clamp(N, Slider.Min, Slider.Max)
            Slider.Value = N
            Slider:Display()
            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
            Library:UpdateDependencyBoxes()
        end

        Click.InputBegan:Connect(function(I)
            if I.UserInputType ~= Enum.UserInputType.MouseButton1 or Library:MouseIsOverOpenedFrame() then return end
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                local nv = Slider:GetValueFromX(Mouse.X)
                local ov = Slider.Value
                Slider.Value = nv
                Slider:Display()
                if nv ~= ov then
                    Library:SafeCallback(Slider.Callback, Slider.Value)
                    Library:SafeCallback(Slider.Changed, Slider.Value)
                end
                RenderStepped:Wait()
            end
            Library:AttemptSave()
        end)

        Slider:Display()
        self:AddBlank(Info.BlankSize or 5)
        self:Resize()

        Options[Index] = Slider
        return Slider
    end

    function Funcs:AddDropdown(Index, Info)
        if Info.SpecialType == "Player" then
            Info.Values = GetPlayersString()
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeamsString()
            Info.AllowNull = true
        end

        assert(Info.Values, "AddDropdown: Missing dropdown value list.")
        assert(Info.AllowNull or Info.Default, "AddDropdown: Missing default value.")
        if not Info.Text then Info.Compact = true end

        local Dropdown = {
            Values = Info.Values,
            Value = Info.Multi and {} or nil,
            Multi = Info.Multi,
            Type = "Dropdown",
            SpecialType = Info.SpecialType,
            Callback = Info.Callback or function() end,
        }

        -- default resolution (robust: array of names, map name->true, or indices)
        local function ApplyDefault()
            local D = Info.Default
            if Dropdown.Multi then
                if type(D) == "table" then
                    for k, v in next, D do
                        local name = (type(k) == "number" and type(v) == "string") and v
                            or (type(k) == "string" and v == true and k)
                            or (type(k) == "number" and Dropdown.Values[k])
                        if name and table.find(Dropdown.Values, name) then Dropdown.Value[name] = true end
                    end
                end
            else
                if type(D) == "string" then
                    if table.find(Dropdown.Values, D) then Dropdown.Value = D end
                elseif type(D) == "number" and Dropdown.Values[D] ~= nil then
                    Dropdown.Value = Dropdown.Values[D]
                end
            end
        end
        ApplyDefault()

        local Container = self.Container

        if not Info.Compact then
            Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 13),
                TextSize = 13,
                Text = Info.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Library.DimColor,
                ZIndex = 5,
                Parent = Container,
            })
            self:AddBlank(2)
        end

        local Outer = Library:Create("Frame", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            Size = UDim2.new(1, -4, 0, 20),
            ZIndex = 5,
            Parent = Container,
        })
        local Inner = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = Outer,
        })
        Library:Round(Inner, 4)

        local Arrow = Library:CreateLabel({
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.new(0, 12, 1, 0),
            TextSize = 11,
            Text = "v",
            TextColor3 = Library.DimColor,
            ZIndex = 8,
            Parent = Inner,
        })

        local ItemList = Library:CreateLabel({
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -30, 1, 0),
            TextSize = 13,
            Text = "--",
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 7,
            Parent = Inner,
        })

        if type(Info.Tooltip) == "string" then Library:AddToolTip(Info.Tooltip, Outer) end

        local MAX_ITEMS = 8
        local ListOuter = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Position = UDim2.fromOffset(Outer.AbsolutePosition.X, Outer.AbsolutePosition.Y + Outer.Size.Y.Offset + 2),
            Size = UDim2.new(0, Outer.AbsoluteSize.X, 0, 0),
            Visible = false,
            ZIndex = 60,
            Parent = ScreenGui,
        })
        Library:Round(ListOuter, 5)
        local Count = 0
        local updListPos = function()
            ListOuter.Position = UDim2.fromOffset(Outer.AbsolutePosition.X, Outer.AbsolutePosition.Y + Outer.Size.Y.Offset + 2)
            ListOuter.Size = UDim2.new(0, Outer.AbsoluteSize.X, 0, math.clamp(Count * 20, 0, MAX_ITEMS * 20) + 4)
        end
        Outer:GetPropertyChangedSignal("AbsolutePosition"):Connect(updListPos)
        Outer:GetPropertyChangedSignal("AbsoluteSize"):Connect(updListPos)

        local ListInner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 61,
            Parent = ListOuter,
        })
        Library:Round(ListInner, 4)

        local Scrolling = Library:Create("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Library.AccentColor,
            ZIndex = 62,
            Parent = ListInner,
        })
        Library:Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Scrolling,
        })

        function Dropdown:Display()
            local Str = ""
            if Dropdown.Multi then
                for _, V in next, Dropdown.Values do
                    if Dropdown.Value[V] then Str = Str .. V .. ", " end
                end
                Str = Str:sub(1, #Str - 2)
            else
                Str = Dropdown.Value or ""
            end
            ItemList.Text = (Str == "" and "--" or Str)
        end

        function Dropdown:GetActiveValues()
            if Dropdown.Multi then
                local T = {}
                for V in next, Dropdown.Value do table.insert(T, V) end
                return T
            end
            return Dropdown.Value and 1 or 0
        end

        local Buttons = {}
        function Dropdown:BuildDropdownList()
            for _, E in next, Scrolling:GetChildren() do
                if not E:IsA("UIListLayout") then E:Destroy() end
            end
            Count = 0
            for _, Value in next, Dropdown.Values do
                Count = Count + 1
                local Sel
                if Dropdown.Multi then Sel = Dropdown.Value[Value] else Sel = Dropdown.Value == Value end

                local Btn = Library:Create("Frame", {
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, -2, 0, 20),
                    ZIndex = 63,
                    Active = true,
                    Parent = Scrolling,
                })
                local BtnLbl = Library:CreateLabel({
                    Size = UDim2.new(1, -8, 1, 0),
                    Position = UDim2.fromOffset(8, 0),
                    TextSize = 13,
                    Text = Value,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = Sel and Library.AccentColor or Library.FontColor,
                    ZIndex = 64,
                    Parent = Btn,
                })

                local function Refresh()
                    local s
                    if Dropdown.Multi then s = Dropdown.Value[Value] else s = Dropdown.Value == Value end
                    BtnLbl.TextColor3 = s and Library.AccentColor or Library.FontColor
                end

                Btn.InputBegan:Connect(function(I)
                    if I.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                    local Cur
                    if Dropdown.Multi then Cur = Dropdown.Value[Value] else Cur = Dropdown.Value == Value end
                    local Try = not Cur
                    if Dropdown:GetActiveValues() ~= 1 or Try or Info.AllowNull then
                        if Dropdown.Multi then
                            if Try then Dropdown.Value[Value] = true else Dropdown.Value[Value] = nil end
                        else
                            if Try then Dropdown.Value = Value else Dropdown.Value = nil end
                            for _, OB in next, Buttons do OB() end
                        end
                        Refresh()
                        Dropdown:Display()
                        Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                        Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
                        Library:AttemptSave()
                        Library:UpdateDependencyBoxes()
                    end
                end)
                Btn.MouseEnter:Connect(function() Btn.BackgroundTransparency = 0; Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 48) end)
                Btn.MouseLeave:Connect(function() Btn.BackgroundColor3 = Color3.new(0, 0, 0) end)
                Buttons[Btn] = Refresh
            end
            Scrolling.CanvasSize = UDim2.fromOffset(0, Count * 20 + 1)
            updListPos()
        end

        function Dropdown:SetValues(NewValues)
            if NewValues then Dropdown.Values = NewValues end
            Dropdown:BuildDropdownList()
        end

        function Dropdown:OpenDropdown()
            ListOuter.Visible = true
            Library.OpenedFrames[ListOuter] = true
            Arrow.Text = "^"
        end
        function Dropdown:CloseDropdown()
            ListOuter.Visible = false
            Library.OpenedFrames[ListOuter] = nil
            Arrow.Text = "v"
        end

        function Dropdown:OnChanged(F)
            Dropdown.Changed = F
            F(Dropdown.Value)
        end

        function Dropdown:SetValue(V)
            if Dropdown.Multi then
                local NT = {}
                for _, Name in next, V do
                    if table.find(Dropdown.Values, Name) then NT[Name] = true end
                end
                Dropdown.Value = NT
            else
                if not V then Dropdown.Value = nil
                elseif table.find(Dropdown.Values, V) then Dropdown.Value = V end
            end
            Dropdown:BuildDropdownList()
            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
            Library:UpdateDependencyBoxes()
        end

        Outer.InputBegan:Connect(function(I)
            if I.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                if ListOuter.Visible then Dropdown:CloseDropdown() else Dropdown:OpenDropdown() end
            end
        end)

        UserInputService.InputBegan:Connect(function(I)
            if I.UserInputType == Enum.UserInputType.MouseButton1 then
                local AP, AS = ListOuter.AbsolutePosition, ListOuter.AbsoluteSize
                if Mouse.X < AP.X or Mouse.X > AP.X + AS.X or Mouse.Y < AP.Y - 20 or Mouse.Y > AP.Y + AS.Y then
                    Dropdown:CloseDropdown()
                end
            end
        end)

        Dropdown:BuildDropdownList()
        Dropdown:Display()
        self:AddBlank(Info.BlankSize or 5)
        self:Resize()

        Library:UpdateDependencyBoxes()
        Options[Index] = Dropdown
        return Dropdown
    end

    function Funcs:AddDependencyBox()
        local Depbox = { Dependencies = {} }
        local ParentGB = self
        local Container = self.Container

        local Holder = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Visible = false,
            Parent = Container,
        })
        local Frame = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = true,
            Parent = Holder,
        })
        local Layout = Library:Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Frame,
        })

        function Depbox:Resize()
            Holder.Size = UDim2.new(1, 0, 0, Layout.AbsoluteContentSize.Y)
            ParentGB:Resize()
        end
        Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() Depbox:Resize() end)
        Holder:GetPropertyChangedSignal("Visible"):Connect(function() Depbox:Resize() end)

        local function Match(Elem, Value)
            if type(Value) == "table" then
                if type(Elem.Value) == "table" then
                    for K in pairs(Elem.Value) do
                        for _, V in ipairs(Value) do if K == V then return true end end
                    end
                    return false
                end
                for _, V in ipairs(Value) do if Elem.Value == V then return true end end
                return false
            end
            if type(Elem.Value) == "table" then return Elem.Value[Value] == true end
            return Elem.Value == Value
        end

        function Depbox:Update()
            for _, Dep in next, Depbox.Dependencies do
                local Elem, Value = Dep[1], Dep[2]
                if not Match(Elem, Value) then
                    Holder.Visible = false
                    Depbox:Resize()
                    return
                end
            end
            Holder.Visible = true
            Depbox:Resize()
            if not Holder.Visible then Library:UpdateDependencyBoxes() end
        end

        function Depbox:SetupDependencies(Deps)
            for _, Dep in next, Deps do
                assert(type(Dep) == "table", "SetupDependencies: Dependency is not a table.")
                assert(Dep[1] and Dep[2] ~= nil, "SetupDependencies: Dependency missing element or value.")
            end
            Depbox.Dependencies = Deps
            Depbox:Update()
            return self
        end

        Depbox.Container = Frame
        setmetatable(Depbox, BaseGroupbox)
        table.insert(Library.DependencyBoxes, Depbox)
        return Depbox
    end

    function Funcs:CreateConfigurationManager(BasePath, Extension, TablesToSave)
        local ConfigurationFolder = BasePath .. "/Configs"
        local AutoloadFile = BasePath .. "/Autoload" .. Extension
        local Manager = { CurrentConfigurationProfile = "", Buttons = {} }

        local function SerializeValue(V)
            if type(V) == "table" then
                local D = {}
                for k, v in next, V do D[k] = SerializeValue(v) end
                return D
            end
            return typeof(V) == "Color3" and { Type = "Color3", Hex = V:ToHex() } or V
        end

        local function Deserialize(Current, Decoded)
            if type(Decoded) == "table" and Decoded.Type == "Color3" and Decoded.Hex then
                return Color3.fromHex(Decoded.Hex)
            elseif type(Current) == "table" and type(Decoded) == "table" then
                table.clear(Current)
                for K, V in next, Decoded do Current[K] = Deserialize(Current[K], V) end
                return Current
            end
            return Decoded
        end

        local function GetConfigs()
            pcall(function() if not isfolder(ConfigurationFolder) then makefolder(ConfigurationFolder) end end)
            local C = {}
            pcall(function()
                for _, FP in ipairs(listfiles(ConfigurationFolder)) do
                    local Name = FP:match("([^/\\]+)$")
                    if Name and Name:match("%" .. Extension .. "$") then
                        table.insert(C, (Name:gsub("%" .. Extension .. "$", "")))
                    end
                end
            end)
            return C
        end

        local function LoadProfile(Name)
            local Path = ConfigurationFolder .. "/" .. Name .. Extension
            local Content = isfile(Path) and readfile(Path)
            if not Content or #Content <= 0 then return end
            local ok, Data = pcall(HttpService.JSONDecode, HttpService, Content)
            if not ok then return end
            for _, Conf in ipairs(TablesToSave) do
                for Setting in next, Conf do
                    if not string.find(string.lower(Setting), "inactive") then
                        local Value = Data[Setting]
                        if Value ~= nil then
                            Conf[Setting] = Deserialize(Conf[Setting], Value)
                            task.defer(function()
                                if Toggles[Setting] then
                                    Toggles[Setting]:SetValue(Conf[Setting])
                                elseif Options[Setting] then
                                    if Options[Setting].Type == "ColorPicker" then
                                        Options[Setting]:SetValueRGB(Conf[Setting], Data[Setting .. "Transparency"])
                                    elseif Options[Setting].Type == "KeyPicker" then
                                        Options[Setting]:SetValue({ Conf[Setting], Data[Setting .. "Mode"] or "Toggle" })
                                    else
                                        Options[Setting]:SetValue(Conf[Setting])
                                    end
                                end
                            end)
                        end
                    end
                end
            end
        end

        self:AddInput("ConfigurationInput", {
            Text = "Configuration Profile",
            Default = "",
            Placeholder = "Name",
            Callback = function(V) Manager.CurrentConfigurationProfile = V end,
        })

        self:AddDropdown("ConfigurationDropdown", {
            Text = "Profiles",
            AllowNull = true,
            Values = GetConfigs(),
            Callback = function(V)
                Manager.CurrentConfigurationProfile = V
                if Options.ConfigurationInput then Options.ConfigurationInput:SetValue(V) end
                if Manager.Buttons.SetAutoload and Manager.Buttons.RemoveAutoload then
                    local IsAuto = isfile(AutoloadFile) and readfile(AutoloadFile) == V
                    Manager.Buttons.SetAutoload.Outer.Visible = not IsAuto
                    Manager.Buttons.RemoveAutoload.Outer.Visible = IsAuto
                end
            end,
        })

        local function SaveProfile()
            local Name = Manager.CurrentConfigurationProfile
            if Name == "" then return end
            local Data = {}
            for _, Tbl in ipairs(TablesToSave) do
                for Setting, Value in next, Tbl do
                    if Setting ~= "MenuToggleKeybind" then Data[Setting] = SerializeValue(Value) end
                end
            end
            for Index, Opt in next, Options do
                if type(Opt) == "table" and type(Opt.Type) == "string" then
                    if Opt.Type == "KeyPicker" and type(Opt.Mode) == "string" then
                        Data[Index .. "Mode"] = Opt.Mode
                    elseif Opt.Type == "ColorPicker" then
                        Data[Index .. "Transparency"] = Opt.Transparency or 0
                    end
                end
            end
            pcall(function() if not isfolder(ConfigurationFolder) then makefolder(ConfigurationFolder) end end)
            writefile(ConfigurationFolder .. "/" .. Name .. Extension, HttpService:JSONEncode(Data))
            Library:Notify("Saved config: " .. Name, 3)
            Options.ConfigurationDropdown:SetValues(GetConfigs())
            Options.ConfigurationDropdown:SetValue(Name)
        end

        self:AddButton({ Text = "Save", Func = SaveProfile }):AddButton({ Text = "Load", Func = function()
            local Name = Manager.CurrentConfigurationProfile
            if Name == "" then return end
            LoadProfile(Name)
            Library:Notify("Loaded config: " .. Name, 3)
        end })

        self:AddButton({ Text = "Delete", Func = function()
            local Name = Manager.CurrentConfigurationProfile
            if Name == "" then return end
            local Path = ConfigurationFolder .. "/" .. Name .. Extension
            if isfile(Path) then
                delfile(Path)
                Library:Notify("Deleted config: " .. Name, 3)
                if isfile(AutoloadFile) and readfile(AutoloadFile) == Name then delfile(AutoloadFile) end
                Manager.CurrentConfigurationProfile = ""
                Options.ConfigurationInput:SetValue("")
                Options.ConfigurationDropdown:SetValues(GetConfigs())
                Options.ConfigurationDropdown:SetValue(nil)
            end
        end }):AddButton({ Text = "Refresh", Func = function()
            Options.ConfigurationDropdown:SetValues(GetConfigs())
        end })

        Manager.Buttons.SetAutoload = self:AddButton({ Text = "Set Autoload", Func = function()
            local Name = Manager.CurrentConfigurationProfile
            if Name == "" then return end
            writefile(AutoloadFile, Name)
            Library:Notify("Set " .. Name .. " as autoload", 3)
            Manager.Buttons.SetAutoload.Outer.Visible = false
            Manager.Buttons.RemoveAutoload.Outer.Visible = true
        end })

        Manager.Buttons.RemoveAutoload = self:AddButton({ Text = "Remove Autoload", Func = function()
            if isfile(AutoloadFile) then
                delfile(AutoloadFile)
                Library:Notify("Removed autoload config", 3)
            end
            Manager.Buttons.SetAutoload.Outer.Visible = true
            Manager.Buttons.RemoveAutoload.Outer.Visible = false
        end })
        Manager.Buttons.RemoveAutoload.Outer.Visible = false

        return function()
            if isfile(AutoloadFile) then
                local Name = readfile(AutoloadFile)
                if Name and Name ~= "" then
                    LoadProfile(Name)
                    Library:Notify("Autoloaded config: " .. Name, 3)
                    Options.ConfigurationDropdown:SetValue(Name)
                end
            end
        end
    end

    BaseGroupbox.__index = Funcs
end

-- ══════════════════════════════════════════════════════════════════════
-- HUD: notifications, watermark, keybind list
-- ══════════════════════════════════════════════════════════════════════
do
    Library.NotificationArea = Library:Create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 12),
        Size = UDim2.new(0, 320, 0, 400),
        ZIndex = 400,
        Parent = ScreenGui,
    })
    Library:Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Library.NotificationArea,
    })

    -- watermark (draggable, hidden by default)
    local WMOuter = Library:Create("Frame", {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.AccentColor,
        BorderMode = Enum.BorderMode.Inset,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 12),
        Size = UDim2.new(0, 90, 0, 20),
        Visible = false,
        ZIndex = 300,
        Parent = ScreenGui,
    })
    Library:Round(WMOuter, 4)
    local WMInner = Library:Create("Frame", {
        BackgroundColor3 = Library.BackgroundColor,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 301,
        Parent = WMOuter,
    })
    Library:Round(WMInner, 3)
    Library.Watermark = WMOuter
    Library.WatermarkText = Library:CreateLabel({
        Position = UDim2.fromOffset(6, 0),
        Size = UDim2.new(1, -10, 1, 0),
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 302,
        Text = "tapped.cc",
        Parent = WMInner,
    })
    Library:MakeDraggable(WMOuter)

    -- keybind HUD (bottom-left)
    local KBOuter = Library:Create("Frame", {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10),
        Size = UDim2.new(0, 200, 0, 20),
        Visible = false,
        ZIndex = 300,
        Parent = ScreenGui,
    })
    Library:Round(KBOuter, 4)
    Library.KeybindFrame = KBOuter
    Library.KeybindContainer = Library:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, -16),
        Position = UDim2.new(0, 0, 0, 16),
        ZIndex = 1,
        Parent = KBOuter,
    })
    Library:Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Library.KeybindContainer,
    })
    Library:Create("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), Parent = Library.KeybindContainer})
    Library:CreateLabel({
        Size = UDim2.new(1, 0, 0, 14),
        TextSize = 11,
        Text = "keybinds",
        TextColor3 = Library.DimColor,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
        Parent = KBOuter,
    })

    -- resize keybind frame to content
    task.spawn(function()
        while true do
            local h = Library.KeybindContainer.UIListLayout.AbsoluteContentSize.Y
            KBOuter.Size = UDim2.new(0, math.max(140, Library.KeybindContainer.UIListLayout.AbsoluteContentSize.X + 14), 0, math.clamp(h + 18, 20, 300))
            KBOuter.Visible = h > 0
            task.wait(0.25)
        end
    end)
end

function Library:SetWatermarkVisibility(V) Library.Watermark.Visible = V end
function Library:SetWatermark(Text)
    local X = Library:GetTextBounds(Text, Library.Font, 12)
    Library.Watermark.Size = UDim2.new(0, X + 18, 0, 20)
    Library:SetWatermarkVisibility(true)
    Library.WatermarkText.Text = Text
end

function Library:Notify(Text, Time)
    local XSize = Library:GetTextBounds(Text, Library.Font, 13)
    local Outer = Library:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.new(0, XSize + 22, 0, 26),
        ClipsDescendants = true,
        ZIndex = 400,
        Parent = Library.NotificationArea,
    })
    Library:Round(Outer, 5)
    local Inner = Library:Create("Frame", {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 401,
        Parent = Outer,
    })
    Library:Round(Inner, 4)

    local Bar = Library:Create("Frame", {
        BackgroundColor3 = Library.AccentColor,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 3, 1, -4),
        Position = UDim2.new(0, 2, 0, 2),
        ZIndex = 403,
        Parent = Outer,
    })
    Library:Round(Bar, 2)

    Library:CreateLabel({
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -12, 1, 0),
        Text = Text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 402,
        Parent = Inner,
    })

    task.spawn(function()
        task.wait(Time or 4)
        local Tween = TweenService:Create(Outer, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
        })
        for _, D in Outer:GetDescendants() do
            if D:IsA("TextLabel") then D.TextTransparency = 1 end
            if D:IsA("Frame") and D ~= Bar then D.BackgroundTransparency = 1 end
        end
        Tween:Play()
        task.wait(0.4)
        Outer:Destroy()
    end)
end

-- ══════════════════════════════════════════════════════════════════════
-- Window / Tabs
-- ══════════════════════════════════════════════════════════════════════
function Library:CreateWindow(Configuration)
    Configuration.Title = type(Configuration.Title) == "string" and Configuration.Title or "tapped.cc"
    Configuration.TabPadding = Configuration.TabPadding or 0
    Configuration.MenuFadeTime = Configuration.MenuFadeTime or 0.2

    local Window = { Tabs = {} }

    local Outer = Library:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(10, 10, 14),
        BorderSizePixel = 0,
        Position = typeof(Configuration.Position) == "UDim2" and Configuration.Position or UDim2.fromScale(0.5, 0.5),
        Size = typeof(Configuration.Size) == "UDim2" and Configuration.Size or UDim2.fromOffset(680, 560),
        Visible = false,
        ZIndex = 1,
        Parent = ScreenGui,
    })
    Library:Round(Outer, 8)
    Library:Create("UIStroke", {Color = Library.OutlineColor, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Outer})
    Library:MakeDraggable(Outer, 28)

    -- title bar
    local TitleBar = Library:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
        ZIndex = 2,
        Parent = Outer,
    })
    Library:Create("Frame", {
        BackgroundColor3 = Library.AccentColor,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 11),
        Size = UDim2.new(0, 8, 0, 8),
        ZIndex = 3,
        Parent = TitleBar,
    })
    local TitleLbl = Library:CreateLabel({
        Position = UDim2.fromOffset(24, 0),
        Size = UDim2.new(1, -30, 1, 0),
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        Text = Configuration.Title,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
        Parent = TitleBar,
    })
    Library:CreateLabel({
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 7),
        Size = UDim2.new(0, 60, 0, 14),
        TextSize = 10,
        Text = "right shift",
        TextColor3 = Library.DimColor,
        ZIndex = 3,
        Parent = TitleBar,
    })

    function Window:SetWindowTitle(T) TitleLbl.Text = T end

    -- sidebar
    local SideBar = Library:Create("Frame", {
        BackgroundColor3 = Library.BackgroundColor,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 38),
        Size = UDim2.new(0, 118, 1, -46),
        ZIndex = 2,
        Parent = Outer,
    })
    Library:Round(SideBar, 6)
    local SideLayout = Library:Create("UIListLayout", {
        Padding = UDim.new(0, 3),
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SideBar,
    })
    Library:Create("UIPadding", {
        PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
        Parent = SideBar,
    })

    -- content area
    local Content = Library:Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 134, 0, 38),
        Size = UDim2.new(1, -142, 1, -46),
        ZIndex = 2,
        Parent = Outer,
    })

    function Window:AddTab(Name)
        local Tab = { Groupboxes = {}, Tabboxes = {} }

        -- sidebar button
        local BtnOuter = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 26),
            ZIndex = 3,
            Parent = SideBar,
        })
        Library:Round(BtnOuter, 5)
        local BtnBar = Library:Create("Frame", {
            BackgroundColor3 = Library.AccentColor,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 5),
            Size = UDim2.new(0, 2, 1, -10),
            Visible = false,
            ZIndex = 4,
            Parent = BtnOuter,
        })
        Library:Round(BtnBar, 1)
        local BtnLbl = Library:CreateLabel({
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -14, 1, 0),
            TextSize = 13,
            Text = Name,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 4,
            Parent = BtnOuter,
        })

        -- tab content: two scroll columns
        local TabFrame = Library:Create("Frame", {
            Name = "TabFrame",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false,
            ZIndex = 2,
            Parent = Content,
        })

        local function MkScroll(X, W)
            local SF = Library:Create("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.new(X, 0, 0, 0),
                Size = UDim2.new(W, 0, 1, 0),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = Library.AccentColor,
                ZIndex = 2,
                Parent = TabFrame,
            })
            Library:Create("UIListLayout", {
                Padding = UDim.new(0, 6),
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Parent = SF,
            })
            SF.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                SF.CanvasSize = UDim2.fromOffset(0, SF.UIListLayout.AbsoluteContentSize.Y)
            end)
            return SF
        end
        local LeftSide = MkScroll(0, 0.5)
        local RightSide = MkScroll(0.5, 0.5)

        function Tab:ShowTab()
            for _, T in next, Window.Tabs do T:HideTab() end
            BtnOuter.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
            BtnBar.Visible = true
            BtnLbl.TextColor3 = Library.FontColor
            TabFrame.Visible = true
        end
        function Tab:HideTab()
            BtnOuter.BackgroundColor3 = Library.MainColor
            BtnBar.Visible = false
            BtnLbl.TextColor3 = Library.DimColor
            TabFrame.Visible = false
        end
        function Tab:SetLayoutOrder(P) BtnOuter.LayoutOrder = P; SideLayout:ApplyLayout() end

        BtnOuter.InputBegan:Connect(function(I)
            if I.UserInputType == Enum.UserInputType.MouseButton1 then Tab:ShowTab() end
        end)

        function Tab:AddGroupbox(Info)
            local Groupbox = {}
            local BoxOuter = Library:Create("Frame", {
                BackgroundColor3 = Library.MainColor,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 0, 0),
                ZIndex = 3,
                Parent = Info.Side == 1 and LeftSide or RightSide,
            })
            Library:Round(BoxOuter, 6)

            local BoxInner = Library:Create("Frame", {
                BackgroundColor3 = Library.BackgroundColor,
                BorderColor3 = Color3.new(0, 0, 0),
                BorderMode = Enum.BorderMode.Inset,
                Position = UDim2.new(0, 1, 0, 1),
                Size = UDim2.new(1, -2, 1, -2),
                ZIndex = 4,
                Parent = BoxOuter,
            })
            Library:Round(BoxInner, 5)

            local HL = Library:Create("Frame", {
                BackgroundColor3 = Library.AccentColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 1),
                ZIndex = 5,
                Parent = BoxInner,
            })

            local GL = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 18),
                Position = UDim2.new(0, 8, 0, 3),
                TextSize = 13,
                Font = Enum.Font.GothamMedium,
                Text = Info.Name,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
                Parent = BoxInner,
            })

            local Container = Library:Create("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 8, 0, 24),
                Size = UDim2.new(1, -16, 1, -28),
                ZIndex = 1,
                Parent = BoxInner,
            })
            Library:Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = Container,
            })

            function Groupbox:Resize()
                local Size = 0
                for _, El in next, Groupbox.Container:GetChildren() do
                    if not El:IsA("UIListLayout") and El.Visible then
                        Size = Size + El.Size.Y.Offset
                    end
                end
                BoxOuter.Size = UDim2.new(1, 0, 0, 24 + Size + 6 + 2)
            end

            Groupbox.Container = Container
            setmetatable(Groupbox, BaseGroupbox)
            Groupbox:AddBlank(2)
            Groupbox:Resize()

            Tab.Groupboxes[Info.Name] = Groupbox
            return Groupbox
        end

        function Tab:AddLeftGroupbox(Name) return Tab:AddGroupbox({ Side = 1, Name = Name }) end
        function Tab:AddRightGroupbox(Name) return Tab:AddGroupbox({ Side = 2, Name = Name }) end

        function Tab:AddTabbox(Info)
            local Tabbox = { Tabs = {} }
            local BoxOuter = Library:Create("Frame", {
                BackgroundColor3 = Library.MainColor,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 0, 0),
                ZIndex = 3,
                Parent = Info.Side == 1 and LeftSide or RightSide,
            })
            Library:Round(BoxOuter, 6)
            local BoxInner = Library:Create("Frame", {
                BackgroundColor3 = Library.BackgroundColor,
                BorderColor3 = Color3.new(0, 0, 0),
                BorderMode = Enum.BorderMode.Inset,
                Position = UDim2.new(0, 1, 0, 1),
                Size = UDim2.new(1, -2, 1, -2),
                ZIndex = 4,
                Parent = BoxOuter,
            })
            Library:Round(BoxInner, 5)
            local HL = Library:Create("Frame", {
                BackgroundColor3 = Library.AccentColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 1),
                ZIndex = 10,
                Parent = BoxInner,
            })
            local BtnRow = Library:Create("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 6, 0, 4),
                Size = UDim2.new(1, -12, 0, 20),
                ZIndex = 5,
                Parent = BoxInner,
            })
            Library:Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
                Parent = BtnRow,
            })

            function Tabbox:AddTab(Name)
                local T = {}
                local Btn = Library:Create("Frame", {
                    BackgroundColor3 = Library.TrackColor,
                    BorderSizePixel = 0,
                    Size = UDim2.new(0, Library:GetTextBounds(Name, Library.Font, 13) + 16, 0, 20),
                    ZIndex = 6,
                    Parent = BtnRow,
                })
                Library:Round(Btn, 4)
                local BtnLbl = Library:CreateLabel({
                    Size = UDim2.new(1, 0, 1, 0),
                    TextSize = 13,
                    Text = Name,
                    ZIndex = 7,
                    Parent = Btn,
                })
                local Container = Library:Create("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 6, 0, 28),
                    Size = UDim2.new(1, -12, 1, -34),
                    Visible = false,
                    ZIndex = 1,
                    Parent = BoxInner,
                })
                Library:Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Vertical,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = Container,
                })

                function T:Show()
                    for _, TT in next, Tabbox.Tabs do TT:Hide() end
                    Container.Visible = true
                    Btn.BackgroundColor3 = Library.AccentColor
                    BtnLbl.TextColor3 = Color3.new(1, 1, 1)
                    T:Resize()
                end
                function T:Hide()
                    Container.Visible = false
                    Btn.BackgroundColor3 = Library.TrackColor
                    BtnLbl.TextColor3 = Library.FontColor
                end
                function T:Resize()
                    if not Container.Visible then return end
                    local Size = 0
                    for _, El in next, T.Container:GetChildren() do
                        if not El:IsA("UIListLayout") and El.Visible then Size = Size + El.Size.Y.Offset end
                    end
                    BoxOuter.Size = UDim2.new(1, 0, 0, 28 + Size + 8 + 2)
                end

                Btn.InputBegan:Connect(function(I)
                    if I.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                        T:Show(); T:Resize()
                    end
                end)

                T.Container = Container
                Tabbox.Tabs[Name] = T
                setmetatable(T, BaseGroupbox)
                T:AddBlank(2)
                T:Resize()
                if #BtnRow:GetChildren() == 2 then T:Show() end -- layout + first btn
                return T
            end

            Tab.Tabboxes[Info.Name or ""] = Tabbox
            return Tabbox
        end

        function Tab:AddLeftTabbox(Name) return Tab:AddTabbox({ Name = Name, Side = 1 }) end
        function Tab:AddRightTabbox(Name) return Tab:AddTabbox({ Name = Name, Side = 2 }) end

        Window.Tabs[Name] = Tab
        if #Content:GetChildren() == 1 then task.defer(Tab.ShowTab, Tab) end
        return Tab
    end

    -- toggle
    local TransparencyCache = {}
    local Toggled = false
    local Fading = false

    function Library:Toggle()
        if Fading then return end
        for ModeSel in next, Library.ModeSelectOuters do ModeSel.Visible = false end

        local Fade = Configuration.MenuFadeTime
        Fading = true
        Toggled = not Toggled
        Library.Toggled = Toggled
        ModalElement.Modal = Toggled

        if Toggled then
            Outer.Visible = true
            task.spawn(function()
                local State = UserInputService.MouseIconEnabled
                local Cur = Drawing.new("Triangle")
                Cur.Thickness = 1; Cur.Filled = true; Cur.Visible = true
                local CurO = Drawing.new("Triangle")
                CurO.Thickness = 1; CurO.Filled = false; CurO.Color = Color3.new(0, 0, 0); CurO.Visible = true
                while Toggled and ScreenGui.Parent do
                    UserInputService.MouseIconEnabled = false
                    local ML = UserInputService:GetMouseLocation()
                    Cur.Color = Library.AccentColor
                    Cur.PointA = Vector2.new(ML.X, ML.Y)
                    Cur.PointB = Vector2.new(ML.X + 16, ML.Y + 6)
                    Cur.PointC = Vector2.new(ML.X + 6, ML.Y + 16)
                    CurO.PointA, CurO.PointB, CurO.PointC = Cur.PointA, Cur.PointB, Cur.PointC
                    RenderStepped:Wait()
                end
                UserInputService.MouseIconEnabled = State
                Cur:Remove(); CurO:Remove()
            end)
        end

        for _, Desc in next, Outer:GetDescendants() do
            local Props = {}
            if Desc:IsA("ImageLabel") then
                table.insert(Props, "ImageTransparency"); table.insert(Props, "BackgroundTransparency")
            elseif Desc:IsA("TextLabel") or Desc:IsA("TextBox") then
                table.insert(Props, "TextTransparency")
            elseif Desc:IsA("Frame") or Desc:IsA("ScrollingFrame") then
                table.insert(Props, "BackgroundTransparency")
            elseif Desc:IsA("UIStroke") then
                table.insert(Props, "Transparency")
            end
            local Cache = TransparencyCache[Desc]
            if not Cache then Cache = {}; TransparencyCache[Desc] = Cache end
            for _, P in next, Props do
                if not Cache[P] then Cache[P] = Desc[P] end
                if Cache[P] ~= 1 then
                    TweenService:Create(Desc, TweenInfo.new(Fade, Enum.EasingStyle.Linear), { [P] = Toggled and Cache[P] or 1 }):Play()
                end
            end
        end

        task.wait(Fade)
        Outer.Visible = Toggled
        Fading = false
    end

    UserInputService.InputBegan:Connect(function(I, Processed)
        if type(Library.ToggleKeybind) == "table" and Library.ToggleKeybind.Type == "KeyPicker" then
            if I.UserInputType == Enum.UserInputType.Keyboard and I.KeyCode.Name == Library.ToggleKeybind.Value then
                task.spawn(Library.Toggle)
            end
        elseif I.KeyCode == Enum.KeyCode.RightControl or (I.KeyCode == Enum.KeyCode.RightShift and not Processed) then
            task.spawn(Library.Toggle)
        end
    end)

    -- auto "Interface" tab with live theme options (added last, deferred so it lands after script tabs)
    task.defer(function()
        local ok, err = pcall(function()
            local Tab = Window:AddTab("Interface")
            local GB = Tab:AddLeftGroupbox("Theme")

            local PresetNames = {}
            for Name in next, Library.Themes do table.insert(PresetNames, Name) end
            table.sort(PresetNames)

            GB:AddDropdown("UI_ThemePreset", {
                Text = "Preset",
                Values = PresetNames,
                Default = "tapped.cc",
                Callback = function(V)
                    Library:SetTheme(V)
                    for _, Key in ipairs({ "Accent", "Main", "Background", "Outline", "Track", "Font", "Dim", "Risk" }) do
                        local Opt = Options["UI_c_" .. Key]
                        if Opt then pcall(function() Opt:SetValueRGB(Library[Key .. "Color"]) end) end
                    end
                end,
            })

            local function ThemePick(Key, Title)
                local Holder = GB:AddToggle("UI_c_" .. Key .. "_h", { Text = Title, Default = false })
                Holder:AddColorPicker("UI_c_" .. Key, {
                    Default = Library[Key .. "Color"],
                    Title = Title,
                    Callback = function(C)
                        Library:SetTheme({ [Key] = C })
                    end,
                })
            end
            ThemePick("Accent", "Accent Color")
            ThemePick("Main", "Panel Color")
            ThemePick("Background", "Background Color")
            ThemePick("Outline", "Border Color")
            ThemePick("Track", "Track Color")
            ThemePick("Font", "Text Color")
            ThemePick("Dim", "Dim Text Color")

            GB:AddButton({ Text = "Reset Theme", Func = function()
                Library:SetTheme("tapped.cc")
                if Options.UI_ThemePreset then Options.UI_ThemePreset:SetValue("tapped.cc") end
                Library:Notify("Theme reset to tapped.cc", 2)
            end })
        end)
        if not ok then warn("[tapped.cc] Interface tab error:", err) end
    end)

    Window.Holder = Outer
    return Window
end

ModalElement = Library:Create("TextButton", {
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 0, 0, 0),
    Visible = true,
    Text = "",
    Modal = false,
    Parent = ScreenGui,
})

-- player/team dropdown refresh
GetPlayersString = function()
    local L = Players:GetPlayers()
    for i = 1, #L do L[i] = L[i].Name end
    table.sort(L)
    return L
end
GetTeamsString = function()
    local L = Teams:GetTeams()
    for i = 1, #L do L[i] = L[i].Name end
    table.sort(L)
    return L
end
local function OnPlayerChange()
    local L = GetPlayersString()
    for _, V in next, Options do
        if V.Type == "Dropdown" and V.SpecialType == "Player" then V:SetValues(L) end
    end
end
Players.PlayerAdded:Connect(OnPlayerChange)
Players.PlayerRemoving:Connect(OnPlayerChange)

task.spawn(function()
    task.wait(0.5)
    Library:ShowLoadingScreen(2.0)
end)

getgenv().Library = Library
return Library
