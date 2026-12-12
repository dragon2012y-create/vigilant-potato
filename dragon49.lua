--==================================================
-- DRAGON HUB  |  UI อย่างเดียว (ยังไม่มีฟังก์ชัน)
--  - รันแล้ว UI จะยังไม่ขึ้น
--  - มือถือ: แตะ 3 นิ้วพร้อมกัน 2 ครั้ง เพื่อเปิด/ปิด
--  - คอม: กด RightControl เพื่อเปิด/ปิด
--  - ลากหน้าต่างได้ที่แถบด้านบน หรือไอคอนลูกศร 4 ทาง
--==================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "DragonHubUI"

--------------------------------------------------
-- ลบของเก่าที่อาจรันค้างอยู่
--------------------------------------------------
local parentGui = (gethui and gethui()) or CoreGui
pcall(function()
    for _, n in ipairs({ GUI_NAME, GUI_NAME .. "_Cursor" }) do
        local old = parentGui:FindFirstChild(n)
        if old then old:Destroy() end
    end
end)
if getgenv and getgenv().DragonHubCleanup then
    pcall(getgenv().DragonHubCleanup)
end

local connections = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

--------------------------------------------------
-- สี / ขนาด
--------------------------------------------------
local C = {
    Bg        = Color3.fromRGB(22, 22, 22),
    Sidebar   = Color3.fromRGB(18, 18, 18),
    Line      = Color3.fromRGB(40, 40, 40),
    TabActive = Color3.fromRGB(34, 34, 34),
    Text      = Color3.fromRGB(235, 235, 235),
    SubText   = Color3.fromRGB(150, 150, 150),
    Red       = Color3.fromRGB(255, 95, 87),
    Yellow    = Color3.fromRGB(254, 188, 46),
    Gray      = Color3.fromRGB(70, 70, 70),
}
local W, H       = 760, 560
local SIDEBAR_W  = 250
local HEADER_H   = 60

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, ch in ipairs(children or {}) do ch.Parent = o end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(col, t) return new("UIStroke", { Color = col, Thickness = t or 1 }) end

--------------------------------------------------
-- ScreenGui + หน้าต่างหลัก
--------------------------------------------------
local ScreenGui = new("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, ScreenGui) end
ScreenGui.Parent = parentGui

local Main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(W, H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.Bg,
    BorderSizePixel = 0,
    Visible = false,                 -- รันแล้วยังไม่ขึ้น
    ClipsDescendants = true,
    Parent = ScreenGui,
}, { corner(14), stroke(C.Line, 1) })

-- ย่อ/ขยายให้พอดีจอ (มือถือ)
local UIPrefs = { Size = 100, Locked = false }   -- Size = % ขนาดหน้าต่าง, Locked = ล็อกไม่ให้ลาก
local Scale = new("UIScale", { Parent = Main })
local function updateScale()
    local vp  = workspace.CurrentCamera.ViewportSize
    local fit = math.min((vp.X - 40) / W, (vp.Y - 40) / H)
    local base = math.clamp(fit, 0.45, 1.2)
    -- คูณตามที่ผู้ใช้ปรับ แต่ไม่ให้ใหญ่เกินจอ
    Scale.Scale = math.clamp(base * UIPrefs.Size / 100, 0.3, math.max(fit, 0.3))
end
updateScale()
connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)

--------------------------------------------------
-- แถบซ้าย (Sidebar)
--------------------------------------------------
local Sidebar = new("Frame", {
    Size = UDim2.new(0, SIDEBAR_W, 1, 0),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
    Parent = Main,
})
new("Frame", { -- เส้นแบ่งขวา
    Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ปุ่มไฟ 3 ดวง
local lights = new("Frame", {
    Size = UDim2.fromOffset(70, 14), Position = UDim2.fromOffset(16, 14),
    BackgroundTransparency = 1, Parent = Sidebar,
}, { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })
local function light(col)
    return new("TextButton", {
        Size = UDim2.fromOffset(13, 13), BackgroundColor3 = col, Text = "",
        AutoButtonColor = false, BorderSizePixel = 0, Parent = lights,
    }, { corner(7) })
end
local CloseBtn = light(C.Red)
local MinBtn   = light(C.Yellow)
light(C.Gray)

new("Frame", { -- เส้นใต้ปุ่มไฟ
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 40),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ชื่อสคริปต์
local TitleArea = new("Frame", {
    Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 41),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("TextLabel", {
    Text = "DRAGON HUB V.1", Font = Enum.Font.GothamBold, TextSize = 18,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1, Size = UDim2.new(1, -60, 0, 22),
    Position = UDim2.fromOffset(20, 24), Parent = TitleArea,
})
new("TextLabel", {
    Text = "🌐", TextSize = 20, BackgroundTransparency = 1,
    Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -44, 0, 20),
    TextColor3 = C.SubText, Parent = TitleArea,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 111),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- รายการแท็บ
local TabList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -112 - 80), Position = UDim2.fromOffset(0, 120),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    Parent = Sidebar,
}, {
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
})

-- โปรไฟล์ผู้เล่น
local Profile = new("Frame", {
    Size = UDim2.new(1, 0, 0, 80), Position = UDim2.new(0, 0, 1, -80),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("Frame", {
    Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Profile,
})
local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(20, 18),
    BackgroundColor3 = C.TabActive, BorderSizePixel = 0, Image = "", Parent = Profile,
}, { corner(22) })
task.spawn(function()
    local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    if ok then Avatar.Image = img end
end)
new("TextLabel", {
    Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 15,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 18), Position = UDim2.fromOffset(74, 20), Parent = Profile,
})
new("TextLabel", {
    Text = "@" .. LocalPlayer.Name, Font = Enum.Font.Gotham, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 16), Position = UDim2.fromOffset(74, 40), Parent = Profile,
})

--------------------------------------------------
-- ฝั่งขวา: หัวข้อ + พื้นที่เนื้อหา (ว่างไว้ก่อน)
--------------------------------------------------
local Right = new("Frame", {
    Size = UDim2.new(1, -SIDEBAR_W, 1, 0), Position = UDim2.fromOffset(SIDEBAR_W, 0),
    BackgroundTransparency = 1, Parent = Main,
})
local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1, Parent = Right,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Header,
})
local PageTitle = new("TextLabel", {
    Text = "", Font = Enum.Font.GothamMedium, TextSize = 17, TextColor3 = C.SubText,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(24, 0), Parent = Header,
})

-- ไอคอนลาก (ลูกศร 4 ทาง วาดจากเส้น)
local MoveIcon = new("Frame", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -46, 0.5, -14),
    BackgroundTransparency = 1, Parent = Header,
})
new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0.5, -1),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })
new("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })

local Content = new("Frame", {
    Size = UDim2.new(1, 0, 1, -HEADER_H), Position = UDim2.fromOffset(0, HEADER_H),
    BackgroundTransparency = 1, Parent = Right,
})
-- เส้นแบ่งกลาง ซ้าย | ขวา
new("Frame", {
    Size = UDim2.new(0, 1, 1, -32), Position = UDim2.new(0.5, 0, 0, 16),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, ZIndex = 2, Parent = Content,
})

--------------------------------------------------
-- ระบบแท็บ
--------------------------------------------------
local Tabs, current = {}, nil
local order = 0

local function separator()
    order += 1
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1,
        LayoutOrder = order, Parent = TabList,
    }, {
        new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 6),
            BackgroundColor3 = C.Line, BorderSizePixel = 0 }),
    })
end

local function selectTab(tab)
    for _, t in ipairs(Tabs) do
        local on = (t == tab)
        t.Page.Visible = on
        TweenService:Create(t.Button, TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0 or 1,
        }):Play()
        t.Label.TextColor3 = on and C.Text or C.SubText
        t.Icon.TextColor3  = on and C.Text or C.SubText
    end
    current = tab
    PageTitle.Text = tab.Name
end

local function addTab(name, icon)
    order += 1
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.TabActive,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, LayoutOrder = order, Parent = TabList,
    }, { corner(12) })
    local ic = new("TextLabel", {
        Text = icon, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.SubText,
        BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 52),
        Position = UDim2.fromOffset(14, 0), Parent = btn,
    })
    local lb = new("TextLabel", {
        Text = name, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(52, 0), Parent = btn,
    })

    -- หน้าว่างของแท็บนี้ มีคอลัมน์ซ้าย/ขวาเตรียมไว้ใส่ฟังก์ชันทีหลัง
    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.Line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        Visible = false, Parent = Content,
    }, { new("UIPadding", {
        PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
    }) })
    local function column(x)
        return new("Frame", {
            Size = UDim2.new(0.5, -16, 0, 0), Position = UDim2.new(x, x == 0 and 0 or 16, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page,
        }, { new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
    end

    local tab = { Name = name, Button = btn, Label = lb, Icon = ic, Page = page,
                  Left = column(0), Right = column(0.5) }
    table.insert(Tabs, tab)
    connect(btn.MouseButton1Click, function() selectTab(tab) end)
    return tab
end

-- หัวข้อทั้งหมด
-- ถ้าจะเพิ่มทีหลัง ใช้แบบนี้:
--   T.ชื่อ = addTab("ชื่อหัวข้อ", "ไอคอน")
--   separator()          -- เส้นคั่น
local T = {}
T.Home = addTab("หน้าหลัก", "🏠")
T.Settings = addTab("การตั้งค่า", "⚙️")
selectTab(T.Home)

--------------------------------------------------
-- ชิ้นส่วน UI: การ์ด / สวิตช์ / สไลเดอร์ / ช่องสี
--------------------------------------------------
local CARD_BG  = Color3.fromRGB(27, 27, 27)
local TRACK    = Color3.fromRGB(45, 45, 45)
local RAINBOW  = (function()
    local k = {}
    for i = 0, 6 do
        table.insert(k, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
    end
    return ColorSequence.new(k)
end)()

local function card(tab, side, title)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = CARD_BG, BorderSizePixel = 0, Parent = tab[side],
    }, {
        corner(12), stroke(C.Line, 1),
        new("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    new("TextLabel", {
        Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0, Parent = f,
    })
    return { Frame = f, Page = tab.Page, Order = 0 }
end

local function nextOrder(cd) cd.Order += 1 return cd.Order end

-- สวิตช์เปิด/ปิด
local function toggle(cd, text, default, onChange)
    local row = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "",
        AutoButtonColor = false, LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -60, 1, 0), Parent = row,
    })
    local track = new("Frame", {
        Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -48, 0.5, -13),
        BackgroundColor3 = TRACK, BorderSizePixel = 0, Parent = row,
    }, { corner(13) })
    local knob = new("Frame", {
        Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.fromRGB(110, 110, 110), BorderSizePixel = 0, Parent = track,
    }, { corner(10) })

    local value = default
    local function set(v)
        value = v
        local ti = TweenInfo.new(0.15)
        TweenService:Create(knob, ti, {
            Position = v and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = v and Color3.new(1, 1, 1) or Color3.fromRGB(110, 110, 110),
        }):Play()
        TweenService:Create(track, ti, {
            BackgroundColor3 = v and Color3.fromRGB(80, 80, 80) or TRACK,
        }):Play()
        onChange(v)
    end
    connect(row.MouseButton1Click, function() set(not value) end)
    set(default)
    return set
end

-- สไลเดอร์ (rainbowBar = true จะเป็นแถบสีรุ้งไว้เลือกสี)
local function slider(cd, text, minV, maxV, default, fmt, onChange, rainbowBar)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 0, 18), Parent = holder,
    })
    local valLb = new("TextLabel", {
        Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(56, 18), Position = UDim2.new(1, -56, 0, 0), Parent = holder,
    })
    local bar = new("Frame", {
        Size = UDim2.new(1, -12, 0, 8), Position = UDim2.fromOffset(6, 30),
        BackgroundColor3 = rainbowBar and Color3.new(1, 1, 1) or TRACK,
        BorderSizePixel = 0, Parent = holder,
    }, { corner(4) })
    local fill
    if rainbowBar then
        new("UIGradient", { Color = RAINBOW, Parent = bar })
    else
        fill = new("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(200, 200, 200),
            BorderSizePixel = 0, Parent = bar,
        }, { corner(4) })
    end
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Parent = bar,
    }, { corner(9), stroke(Color3.fromRGB(20, 20, 20), 2) })
    -- พื้นที่แตะใหญ่ขึ้น กดง่ายบนมือถือ
    local hit = new("TextButton", {
        Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 16, 0, 32),
        Position = UDim2.fromOffset(-8, -12), Parent = bar,
    })

    local function set(v, silent)
        v = math.clamp(math.floor(v + 0.5), minV, maxV)
        local a = (v - minV) / (maxV - minV)
        knob.Position = UDim2.fromScale(a, 0.5)
        if fill then fill.Size = UDim2.fromScale(a, 1) end
        valLb.Text = fmt(v)
        if not silent then onChange(v) end
    end
    local function fromX(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        set(minV + a * (maxV - minV))
    end

    local active
    connect(hit.InputBegan, function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        active = i
        cd.Page.ScrollingEnabled = false
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputChanged, function(i)
        if not active then return end
        if active.UserInputType == Enum.UserInputType.Touch then
            if i ~= active then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputEnded, function(i)
        if active and (i == active or i.UserInputType == Enum.UserInputType.MouseButton1) then
            active = nil
            cd.Page.ScrollingEnabled = true
        end
    end)

    set(default, true)
    return set
end

--------------------------------------------------
-- เคอร์เซอร์เมาส์
--------------------------------------------------
local Cursor = {
    Enabled = false,                 -- รันแล้วปิดไว้ก่อน
    Color   = Color3.new(1, 1, 1),
    Rainbow = false,
    Speed   = 3,
    Size    = 32,
}

local CursorGui = new("ScreenGui", {
    Name = GUI_NAME .. "_Cursor", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 1000, Parent = parentGui,
})
local CursorImg = new("ImageLabel", {
    Image = "rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png",
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(64, 64), Visible = false, ZIndex = 10, Parent = CursorGui,
})

local CursorCard = card(T.Settings, "Left", "เคอร์เซอร์เมาส์")

toggle(CursorCard, "เปิดเคอร์เซอร์", false, function(v)
    Cursor.Enabled = v
    -- แสดงเคอร์เซอร์เฉพาะตอนเปิดใช้งาน และ UI เปิดอยู่เท่านั้น
    CursorImg.Visible = v and Main.Visible
    if not (v and Main.Visible) then UserInputService.MouseIconEnabled = true end
end)

-- แถว "สี" + วงกลมแสดงสีปัจจุบัน
local colorRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
    LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
})
new("TextLabel", {
    Text = "สี", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -40, 1, 0), Parent = colorRow,
})
local Preview = new("Frame", {
    Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -22, 0, 0),
    BackgroundColor3 = Cursor.Color, BorderSizePixel = 0, Parent = colorRow,
}, { corner(11), stroke(C.Line, 1) })

-- ช่องสีสำเร็จรูป + สายรุ้ง
local swatchGrid = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
}, { new("UIGridLayout", {
    CellSize = UDim2.fromOffset(26, 26), CellPadding = UDim2.fromOffset(7, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}) })

local PRESETS = {
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 60, 60),  Color3.fromRGB(255, 150, 40),
    Color3.fromRGB(255, 230, 50),  Color3.fromRGB(60, 220, 90),  Color3.fromRGB(50, 220, 230),
    Color3.fromRGB(60, 120, 255),  Color3.fromRGB(150, 80, 255), Color3.fromRGB(255, 90, 200),
    Color3.fromRGB(120, 120, 120), Color3.fromRGB(10, 10, 10),
}
local swatchStrokes = {}
local function markSwatch(sel)
    for s, st in pairs(swatchStrokes) do
        st.Color = (s == sel) and Color3.new(1, 1, 1) or C.Line
        st.Thickness = (s == sel) and 2 or 1
    end
end
local function makeSwatch(col, isRainbow, order)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = isRainbow and Color3.new(1, 1, 1) or col,
        LayoutOrder = order, Parent = swatchGrid,
    }, { corner(13) })
    if isRainbow then new("UIGradient", { Color = RAINBOW, Rotation = 45, Parent = b }) end
    swatchStrokes[b] = stroke(C.Line, 1)
    swatchStrokes[b].Parent = b
    connect(b.MouseButton1Click, function()
        Cursor.Rainbow = isRainbow
        if not isRainbow then Cursor.Color = col end
        markSwatch(b)
    end)
    return b
end
local firstSwatch
for i, col in ipairs(PRESETS) do
    local b = makeSwatch(col, false, i)
    if i == 1 then firstSwatch = b end
end
makeSwatch(nil, true, #PRESETS + 1)   -- ช่องสายรุ้ง
markSwatch(firstSwatch)

-- เลือกสีเองได้ทุกสีจากแถบสีรุ้ง
slider(CursorCard, "ปรับสีเอง", 0, 360, 0, function(v) return v .. "°" end, function(v)
    Cursor.Rainbow = false
    Cursor.Color = Color3.fromHSV(v / 360, 1, 1)
    markSwatch(nil)
end, true)

slider(CursorCard, "ความเร็วสายรุ้ง", 1, 10, Cursor.Speed, tostring, function(v)
    Cursor.Speed = v
end)

slider(CursorCard, "ขนาด", 16, 64, Cursor.Size, function(v) return v .. "px" end, function(v)
    Cursor.Size = v
end)

connect(game:GetService("RunService").RenderStepped, function()
    local col = Cursor.Rainbow
        and Color3.fromHSV((os.clock() * Cursor.Speed * 0.1) % 1, 1, 1)
        or Cursor.Color
    Preview.BackgroundColor3 = col
    -- ถ้า UI ถูกปิด -> ซ่อนเคอร์เซอร์ที่เราทำ และคืนเคอร์เซอร์เดิมของเกม
    if not (Cursor.Enabled and Main.Visible) then
        if CursorImg.Visible then CursorImg.Visible = false end
        if not UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = true
        end
        return
    end
    CursorImg.Visible = true
    UserInputService.MouseIconEnabled = false
    local pos = UserInputService:GetMouseLocation()
    CursorImg.Position = UDim2.fromOffset(pos.X, pos.Y)
    CursorImg.Size = UDim2.fromOffset(Cursor.Size * 2, Cursor.Size * 2)
    CursorImg.ImageColor3 = col
end)

--------------------------------------------------
-- กันโปรดีดออกแมพ (Anti-Fling)
--------------------------------------------------
local RunService = game:GetService("RunService")

local AntiFling = {
    Enabled    = false,   -- รันแล้วปิดไว้ก่อน
    MaxLinear  = 300,     -- ความเร็วเกินนี้ = โดนดีด
    MaxAngular = 100,     -- หมุนเร็วเกินนี้ = โดนดีด
    LastSafe   = nil,     -- ตำแหน่งปลอดภัยล่าสุด
    LastSave   = 0,
    Hum        = nil,
}

local function getChar()
    local ch   = LocalPlayer.Character
    local hum  = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    return hum, root
end

-- ปิดท่าล้ม/แร็กดอลตอนเปิดระบบ เพื่อไม่ให้ตัวเราม้วนไปกับแรงดีด
local function setRagdollStates(hum, enabled)
    if not hum then return end
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled) end)
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, enabled) end)
end

local function setAntiFling(v)
    AntiFling.Enabled  = v
    AntiFling.LastSafe = nil
    AntiFling.Hum      = nil
    local hum = getChar()
    setRagdollStates(hum, not v)
end

-- 1) ไม่ชนผู้เล่นคนอื่น (ฝั่งเรา) คนที่พุ่งมาจะทะลุตัวเราแทนที่จะดีดเรา
connect(RunService.Stepped, function()
    if not AntiFling.Enabled then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, part in ipairs(plr.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- 2) ถ้าโดนดีดแรงผิดปกติ -> หยุดความเร็ว + วาร์ปกลับตำแหน่งปลอดภัย
connect(RunService.Heartbeat, function()
    if not AntiFling.Enabled then return end
    local hum, root = getChar()
    if not (hum and root) or hum.Health <= 0 then return end

    if hum ~= AntiFling.Hum then
        AntiFling.Hum = hum
        AntiFling.LastSafe = nil
        setRagdollStates(hum, false)
    end

    local lin = root.AssemblyLinearVelocity.Magnitude
    local ang = root.AssemblyAngularVelocity.Magnitude
    local fellOut = root.Position.Y < workspace.FallenPartsDestroyHeight + 30

    if lin > AntiFling.MaxLinear or ang > AntiFling.MaxAngular or fellOut then
        root.AssemblyLinearVelocity  = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if AntiFling.LastSafe then
            root.CFrame = AntiFling.LastSafe
        end
        return
    end

    local now = os.clock()
    if now - AntiFling.LastSave > 0.2 and lin < AntiFling.MaxLinear * 0.5 then
        AntiFling.LastSave = now
        AntiFling.LastSafe = root.CFrame
    end
end)

local AntiCard = card(T.Settings, "Right", "กันโปรดีดออกแมพ")
toggle(AntiCard, "เปิดกันโปรดีดออกแมพ", false, setAntiFling)
new("TextLabel", {
    Text = "กันคนอื่นหวี่ง/ดีดเราออกแมพ ถ้าโดนแรงผิดปกติจะหยุดตัวและพากลับจุดเดิม",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(AntiCard), Parent = AntiCard.Frame,
})

--------------------------------------------------
-- ปรับ UI: ขนาด + ล็อก/ปลดล็อกตำแหน่ง
--------------------------------------------------
local UICard = card(T.Settings, "Right", "ปรับ UI")

-- ขนาดจะมีผลตอนปล่อยนิ้ว/เมาส์ (กันสไลเดอร์สั่นเพราะหน้าต่างขยายตามระหว่างลาก)
local pendingSize
slider(UICard, "ขนาด UI", 50, 150, UIPrefs.Size, function(v) return v .. "%" end, function(v)
    pendingSize = v
end)
connect(UserInputService.InputEnded, function(i)
    if pendingSize and (i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch) then
        UIPrefs.Size = pendingSize
        pendingSize = nil
        updateScale()
    end
end)

toggle(UICard, "ล็อก UI (ห้ามลากย้าย)", false, function(v)
    UIPrefs.Locked = v
end)

--------------------------------------------------
-- เปิด/ปิด UI
--------------------------------------------------
local function setVisible(v) Main.Visible = v end
local function toggleUI() setVisible(not Main.Visible) end

connect(CloseBtn.MouseButton1Click, function() setVisible(false) end)
connect(MinBtn.MouseButton1Click,   function() setVisible(false) end)

connect(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightControl then toggleUI() end
end)

--------------------------------------------------
-- ลากหน้าต่าง (ระบบเดียว ไม่เด้ง)
--------------------------------------------------
do
    local dragging, dragInput, startPos, startMouse

    local function clampPos(x, y)
        local vp = ScreenGui.AbsoluteSize
        local sz = Main.AbsoluteSize
        x = math.clamp(x, sz.X / 2, math.max(sz.X / 2, vp.X - sz.X / 2))
        y = math.clamp(y, sz.Y / 2, math.max(sz.Y / 2, vp.Y - sz.Y / 2))
        return x, y
    end

    local function beginDrag(i)
        if dragging or UIPrefs.Locked then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging, dragInput = true, i
        local abs = Main.AbsolutePosition - ScreenGui.AbsolutePosition + Main.AbsoluteSize / 2
        startPos = abs
        startMouse = Vector2.new(i.Position.X, i.Position.Y)
    end

    connect(Header.InputBegan, beginDrag)
    connect(TitleArea.InputBegan, beginDrag)

    connect(UserInputService.InputChanged, function(i)
        if not dragging then return end
        if dragInput.UserInputType == Enum.UserInputType.Touch then
            if i ~= dragInput then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local d = Vector2.new(i.Position.X, i.Position.Y) - startMouse
        local x, y = clampPos(startPos.X + d.X, startPos.Y + d.Y)
        Main.Position = UDim2.fromOffset(x, y)
    end)

    connect(UserInputService.InputEnded, function(i)
        if dragging and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
        end
    end)
end

--------------------------------------------------
-- แตะ 3 นิ้ว "พร้อมกัน" 2 ครั้ง เพื่อเปิด/ปิด (มือถือ)
--------------------------------------------------
do
    local REQUIRED_FINGERS = 3
    local REQUIRED_TAPS    = 2
    local SIMUL_WINDOW     = 0.2
    local MAX_HOLD         = 0.5
    local TAP_GAP          = 1.0

    local touches, session = {}, nil
    local tapCount, lastTap = 0, 0

    local function count()
        local n = 0
        for input in pairs(touches) do
            if input.UserInputState == Enum.UserInputState.End
                or input.UserInputState == Enum.UserInputState.Cancel then
                touches[input] = nil
            else
                n += 1
            end
        end
        return n
    end

    connect(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        local now = os.clock()
        if count() == 0 or not session then
            session = { start = now, maxFingers = 0, valid = true }
        end
        touches[input] = true
        if now - session.start > SIMUL_WINDOW then session.valid = false end
        session.maxFingers = math.max(session.maxFingers, count())
    end)

    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        touches[input] = nil
        if count() > 0 or not session then return end

        local s, now = session, os.clock()
        session = nil
        if not (s.valid and s.maxFingers == REQUIRED_FINGERS and now - s.start <= MAX_HOLD) then
            tapCount = 0
            return
        end
        if now - lastTap > TAP_GAP then tapCount = 0 end
        lastTap = now
        tapCount += 1
        if tapCount >= REQUIRED_TAPS then
            tapCount = 0
            toggleUI()
        end
    end)
end

--------------------------------------------------
-- เก็บกวาดเมื่อรันซ้ำ
--------------------------------------------------
local function cleanup()
    pcall(setAntiFling, false)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() ScreenGui:Destroy() end)
    pcall(function() CursorGui:Destroy() end)
    UserInputService.MouseIconEnabled = true
end
if getgenv then getgenv().DragonHubCleanup = cleanup end

-- ไว้ใช้ตอนเพิ่มฟังก์ชันทีหลัง: T.<ชื่อ>.Left / T.<ชื่อ>.Right คือคอลัมน์ซ้าย/ขวาของแต่ละแท็บ
return T
