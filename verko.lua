-- verko. v1.1 | by aunvek & GPT-6.2
-- Luau: prototipo para experiencias autorizadas; nao verificado no Solara.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local me = Players.LocalPlayer
if not me then return end
local env = _G
pcall(function() if type(getgenv) == 'function' then env = getgenv() end end)
if type(env.verko_cleanup) == 'function' then pcall(env.verko_cleanup) end
local connections, highlights, alive = {}, {}, true
local function connect(signal, callback)
    local c = signal:Connect(callback)
    connections[#connections + 1] = c
    return c
end
local function ui(class, parent, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local C = {
    bg = Color3.fromRGB(12, 12, 13),
    item = Color3.fromRGB(27, 27, 29),
    edge = Color3.fromRGB(54, 50, 51),
    text = Color3.fromRGB(232, 225, 217),
    mute = Color3.fromRGB(139, 134, 132),
    red = Color3.fromRGB(149, 35, 46),
}
local state = { Aim = false, ESP = false, Team = true, Wall = true,
    Crosshair = true, FPS = true, ShowFOV = true,
    Radius = 130, Smooth = 8, AimPart = 'Head' }
local parent = me:WaitForChild('PlayerGui')
local old = parent:FindFirstChild('verko_v11')
if old then old:Destroy() end
local gui = ui('ScreenGui', parent, {
    Name = 'verko_v11', IgnoreGuiInset = true, ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local panel = ui('Frame', gui, {
    Position = UDim2.fromOffset(35, 90), Size = UDim2.fromOffset(340, 440),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
})
ui('UIStroke', panel, { Color = C.edge, Thickness = 1 })
local header = ui('Frame', panel, {
    Size = UDim2.new(1, 0, 0, 78), BackgroundTransparency = 1, Active = true,
})
ui('TextLabel', header, {
    Position = UDim2.fromOffset(14, 3), Size = UDim2.fromOffset(245, 45),
    Text = 'verko.', TextSize = 34, Font = Enum.Font.GothamBlack,
    TextColor3 = C.text, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left,
})
ui('TextLabel', header, {
    Position = UDim2.fromOffset(16, 46), Size = UDim2.fromOffset(240, 18),
    Text = 'by aunvek & GPT-6.2', TextSize = 11, Font = Enum.Font.Code,
    TextColor3 = C.mute, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left,
})
ui('TextLabel', header, {
    Position = UDim2.new(1, -54, 0, 6), Size = UDim2.fromOffset(42, 48),
    Text = '✿', TextSize = 39, Font = Enum.Font.GothamBold,
    TextColor3 = C.red, BackgroundTransparency = 1,
})
ui('Frame', panel, {
    Position = UDim2.fromOffset(14, 74), Size = UDim2.new(1, -28, 0, 2),
    BackgroundColor3 = C.red, BorderSizePixel = 0,
})
local tabs = ui('Frame', panel, {
    Position = UDim2.fromOffset(14, 84), Size = UDim2.new(1, -28, 0, 34),
    BackgroundTransparency = 1,
})
local area = ui('Frame', panel, {
    Position = UDim2.fromOffset(14, 128), Size = UDim2.new(1, -28, 1, -171),
    BackgroundTransparency = 1,
})
local tabButtons = {}
local function caption(value, y)
    return ui('TextLabel', area, {
        Position = UDim2.fromOffset(2, y), Size = UDim2.new(1, -4, 0, 24),
        Text = value, Font = Enum.Font.Code, TextSize = 12,
        TextColor3 = C.mute, BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end
local function toggle(key, title, y)
    local btn = ui('TextButton', area, {
        Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 35),
        BackgroundColor3 = C.item, BorderSizePixel = 0, Text = '',
        AutoButtonColor = false,
    })
    ui('UIStroke', btn, { Color = C.edge, Thickness = 1 })
    ui('TextLabel', btn, {
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -87, 1, 0),
        Text = title, Font = Enum.Font.Gotham, TextSize = 13,
        TextColor3 = C.text, BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local value = ui('TextLabel', btn, {
        Position = UDim2.new(1, -67, 0, 7), Size = UDim2.fromOffset(56, 21),
        TextSize = 12, Font = Enum.Font.Code, TextColor3 = C.text,
        BorderSizePixel = 0,
    })
    local function paint()
        value.Text = state[key] and 'ON' or 'OFF'
        value.BackgroundColor3 = state[key] and C.red or C.edge
    end
    connect(btn.Activated, function() state[key] = not state[key]; paint() end)
    paint()
end
local function numeric(title, key, y, low, high)
    caption(title, y)
    local input = ui('TextBox', area, {
        Position = UDim2.new(1, -84, 0, y), Size = UDim2.fromOffset(82, 26),
        Text = tostring(state[key]), TextSize = 13, Font = Enum.Font.Code,
        TextColor3 = C.text, BackgroundColor3 = C.item,
        ClearTextOnFocus = false, BorderSizePixel = 0,
    })
    ui('UIStroke', input, { Color = C.edge })
    connect(input.FocusLost, function()
        local x = tonumber(input.Text)
        if x then state[key] = math.clamp(math.floor(x + .5), low, high) end
        input.Text = tostring(state[key])
    end)
end
local renderPage
renderPage = function(page)
    for _, child in ipairs(area:GetChildren()) do child:Destroy() end
    for name, btn in pairs(tabButtons) do
        btn.BackgroundColor3 = name == page and C.red or C.item
    end
    if page == 'combat' then
        caption('MIRA / CONFIG', 0)
        toggle('Aim', 'Mira (botão direito)', 27)
        toggle('Team', 'Checar equipe', 69)
        toggle('Wall', 'Checar obstáculos', 111)
        numeric('FOV (pixels)', 'Radius', 163, 20, 500)
        numeric('Suavização (1-30)', 'Smooth', 199, 1, 30)
        local btn = ui('TextButton', area, {
            Position = UDim2.fromOffset(0, 235), Size = UDim2.new(1, 0, 0, 30),
            TextColor3 = C.text, BackgroundColor3 = C.item, Font = Enum.Font.Code,
            TextSize = 12, BorderSizePixel = 0,
        })
        local function paint() btn.Text = 'Alvo: ' .. state.AimPart .. ' [trocar]' end
        connect(btn.Activated, function()
            state.AimPart = state.AimPart == 'Head' and 'HumanoidRootPart' or 'Head'
            paint()
        end)
        paint()
    elseif page == 'visual' then
        caption('VISUAL / DESTAQUES', 0)
        toggle('ESP', 'ESP Highlight', 27)
        toggle('Crosshair', 'Crosshair', 69)
        toggle('ShowFOV', 'Mostrar FOV', 111)
        caption('Depende dos personagens no jogo.', 163)
    else
        caption('MISC / SYSTEM', 0)
        toggle('FPS', 'Mostrar FPS', 27)
        caption('Insert: mostrar/ocultar', 87)
        caption('Botão direito: mira se ativada', 119)
        caption('Reexecutar substitui sessão.', 162)
        caption('verko. v1.1 / underground', 192)
    end
end
for i, page in ipairs({ 'combat', 'visual', 'misc' }) do
    local btn = ui('TextButton', tabs, {
        Position = UDim2.new((i - 1)/3, (i - 1)*2, 0, 0),
        Size = UDim2.new(1/3, -4, 1, 0), Text = page,
        TextColor3 = C.text, TextSize = 12, Font = Enum.Font.Code,
        BackgroundColor3 = C.item, BorderSizePixel = 0,
    })
    tabButtons[page] = btn
    connect(btn.Activated, function() renderPage(page) end)
end
local function cleanup()
    if not alive then return end
    alive = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for _, h in pairs(highlights) do pcall(function() h:Destroy() end) end
    gui:Destroy()
    if env.verko_cleanup == cleanup then env.verko_cleanup = nil end
end
env.verko_cleanup = cleanup
ui('TextLabel', panel, {
    Position = UDim2.new(0, 14, 1, -32), Size = UDim2.new(1, -110, 0, 26),
    Text = 'private build / v1.1', Font = Enum.Font.Code, TextSize = 11,
    TextColor3 = C.mute, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local close = ui('TextButton', panel, {
    Position = UDim2.new(1, -90, 1, -32), Size = UDim2.fromOffset(76, 25),
    Text = 'fechar', TextSize = 12, Font = Enum.Font.Code,
    TextColor3 = C.text, BackgroundColor3 = C.red, BorderSizePixel = 0,
})
connect(close.Activated, cleanup)
local fps = ui('TextLabel', gui, {
    Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(100, 23),
    Text = 'FPS: --', TextSize = 13, Font = Enum.Font.Code,
    TextColor3 = C.text, BackgroundTransparency = 1,
})
local ring = ui('Frame', gui, {
    AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 1,
    BorderSizePixel = 0,
})
ui('UICorner', ring, { CornerRadius = UDim.new(1, 0) })
ui('UIStroke', ring, { Color = C.red, Thickness = 1, Transparency = .15 })
local cross = ui('TextLabel', gui, {
    AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(22, 22),
    Text = '+', TextSize = 20, Font = Enum.Font.Code,
    TextColor3 = C.text, BackgroundTransparency = 1,
})
local function opponent(p)
    return p ~= me and (not state.Team or not me.Team or not p.Team or p.Team ~= me.Team)
end
local function wallClear(cam, character, part)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = me.Character and { me.Character } or {}
    local hit = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, params)
    return not hit or hit.Instance:IsDescendantOf(character)
end
local function nearest(cam)
    local chosen, smallest = nil, state.Radius
    local middle = cam.ViewportSize * .5
    for _, p in ipairs(Players:GetPlayers()) do
        local ch = p.Character
        local hum = ch and ch:FindFirstChildOfClass('Humanoid')
        local part = ch and ch:FindFirstChild(state.AimPart)
        if opponent(p) and hum and hum.Health > 0 and part and part:IsA('BasePart') then
            local point, onScreen = cam:WorldToViewportPoint(part.Position)
            local distance = (Vector2.new(point.X, point.Y) - middle).Magnitude
            if onScreen and point.Z > 0 and distance < smallest
                and (not state.Wall or wallClear(cam, ch, part)) then
                chosen, smallest = part, distance
            end
        end
    end
    return chosen
end
local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= me then
            local ch = p.Character
            local hum = ch and ch:FindFirstChildOfClass('Humanoid')
            local active = state.ESP and opponent(p) and ch and hum and hum.Health > 0
            local marker = highlights[p]
            if active then
                if not marker then
                    marker = ui('Highlight', workspace, {
                        Name = 'verko_esp', FillColor = C.red,
                        OutlineColor = C.text, FillTransparency = .82,
                        OutlineTransparency = .2,
                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                    })
                    highlights[p] = marker
                end
                marker.Adornee = ch
            elseif marker then
                marker:Destroy()
                highlights[p] = nil
            end
        end
    end
end
local dragging, start, origin = false, nil, nil
connect(header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, start, origin = true, input.Position, panel.Position
    end
end)
connect(UIS.InputChanged, function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - start
        panel.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
    end
end)
connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
connect(UIS.InputBegan, function(input, captured)
    if not captured and input.KeyCode == Enum.KeyCode.Insert then
        panel.Visible = not panel.Visible
    end
end)
connect(Players.PlayerRemoving, function(p)
    if highlights[p] then highlights[p]:Destroy(); highlights[p] = nil end
end)
local elapsed, frames, espElapsed = 0, 0, 0
connect(RunService.RenderStepped, function(dt)
    if not alive then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local middle = cam.ViewportSize * .5
    cross.Position = UDim2.fromOffset(middle.X, middle.Y)
    cross.Visible = state.Crosshair
    ring.Position = UDim2.fromOffset(middle.X, middle.Y)
    ring.Size = UDim2.fromOffset(state.Radius * 2, state.Radius * 2)
    ring.Visible = state.ShowFOV
    fps.Visible = state.FPS
    elapsed, frames, espElapsed = elapsed + dt, frames + 1, espElapsed + dt
    if elapsed >= .5 then
        fps.Text = string.format('FPS: %d', math.floor(frames / elapsed + .5))
        frames, elapsed = 0, 0
    end
    if espElapsed >= .2 then refreshESP(); espElapsed = 0 end
    if state.Aim and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local part = nearest(cam)
        if part then
            local goal = CFrame.lookAt(cam.CFrame.Position, part.Position)
            cam.CFrame = cam.CFrame:Lerp(goal, 1 - math.exp(-dt * 25 / state.Smooth))
        end
    end
end)
renderPage('combat')
