-- verko. v1.2 | by aunvek & GPT-6.2
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local me = Players.LocalPlayer
if not me then return end
local env = _G
pcall(function() if type(getgenv) == 'function' then env = getgenv() end end)
if type(env.verko_cleanup) == 'function' then pcall(env.verko_cleanup) end
local connections, highlights, overlays, alive = {}, {}, {}, true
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
    Crosshair = true, FPS = true, ShowFOV = true, ESPTeam = false, ESPBox = true,
    Radius = 130, Smooth = 8, AimPart = 'Head' }
local parent = me:WaitForChild('PlayerGui')
local old = parent:FindFirstChild('verko_v11')
if old then old:Destroy() end
local gui = ui('ScreenGui', parent, {
    Name = 'verko_v11', IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 20,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local espLayer = ui('Frame', gui, {
    Name = 'ESPOverlay', Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 1,
})
local panel = ui('Frame', gui, {
    Position = UDim2.fromOffset(35, 90), Size = UDim2.fromOffset(340, 440),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ZIndex = 3,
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
        local function paint() btn.Text = 'Alvo: ' .. (state.AimPart == 'Head' and 'Cabeça' or 'Corpo') .. ' [trocar]' end
        connect(btn.Activated, function()
            state.AimPart = state.AimPart == 'Head' and 'Body' or 'Head'
            paint()
        end)
        paint()
    elseif page == 'visual' then
        caption('VISUAL / DESTAQUES', 0)
        toggle('ESP', 'ESP', 27)
        toggle('ESPBox', 'Box / nome / vida', 69)
        toggle('ESPTeam', 'ESP: checar equipe', 111)
        toggle('Crosshair', 'Crosshair', 153)
        toggle('ShowFOV', 'Mostrar FOV', 195)
    else
        caption('MISC / SYSTEM', 0)
        toggle('FPS', 'Mostrar FPS', 27)
        caption('Insert: mostrar/ocultar', 87)
        caption('Botão direito: mira se ativada', 119)
        caption('Reexecutar substitui sessão.', 162)
        caption('verko. v1.2', 192)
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
    Text = 'build / v1.2', Font = Enum.Font.Code, TextSize = 11,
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
local function opponent(p, checkTeam)
    if p == me then return false end
    if not checkTeam or me.Neutral or p.Neutral or not me.Team or not p.Team then return true end
    return p.Team ~= me.Team
end
local bodyParts = {'UpperTorso', 'Torso', 'LowerTorso', 'HumanoidRootPart'}
local function aimParts(ch)
    local parts = {}
    for _, name in ipairs(state.AimPart == 'Head' and {'Head'} or bodyParts) do
        local part = ch:FindFirstChild(name)
        if part and part:IsA('BasePart') then parts[#parts + 1] = part end
    end
    return parts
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
        if opponent(p, state.Team) and hum and hum.Health > 0 then
            for _, part in ipairs(aimParts(ch)) do
                local point, onScreen = cam:WorldToViewportPoint(part.Position)
                local distance = (Vector2.new(point.X, point.Y) - middle).Magnitude
                if onScreen and point.Z > 0 and distance <= state.Radius
                    and (not state.Wall or wallClear(cam, ch, part)) then
                    if distance < smallest then chosen, smallest = part, distance end
                    break -- Prefer chest/torso before alternate body parts.
                end
            end
        end
    end
    return chosen
end
local function clearESP(p)
    if highlights[p] then highlights[p]:Destroy(); highlights[p] = nil end
    if overlays[p] then overlays[p].frame:Destroy(); overlays[p] = nil end
end
local function makeOverlay(p)
    local frame = ui('Frame', espLayer, {
        Name = 'ESP_' .. p.UserId, BackgroundTransparency = 1,
        BorderSizePixel = 0, Visible = false, Active = false,
    })
    ui('UIStroke', frame, {Color = C.red, Thickness = 1.5, Transparency = 0})
    local name = ui('TextLabel', frame, {
        Position = UDim2.new(.5, 0, 0, -18), AnchorPoint = Vector2.new(.5, 0),
        Size = UDim2.new(1, 100, 0, 16), Text = p.Name,
        TextColor3 = C.text, TextStrokeTransparency = .3, TextSize = 12,
        Font = Enum.Font.Code, BackgroundTransparency = 1,
    })
    local track = ui('Frame', frame, {
        Position = UDim2.fromOffset(-5, 0), Size = UDim2.new(0, 3, 1, 0),
        BorderSizePixel = 0, BackgroundColor3 = C.edge,
    })
    local health = ui('Frame', track, {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(90, 205, 125),
        BorderSizePixel = 0,
    })
    return {frame = frame, name = name, health = health}
end
local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= me then
            local ch = p.Character
            local hum = ch and ch:FindFirstChildOfClass('Humanoid')
            local active = state.ESP and opponent(p, state.ESPTeam) and ch
                and ch:IsDescendantOf(workspace) and hum and hum.Health > 0
            if not active then
                clearESP(p)
            else
                local marker = highlights[p]
                if not marker or not marker.Parent or marker.Adornee ~= ch then
                    if marker then marker:Destroy() end
                    marker = ui('Highlight', ch, {
                        Name = 'verko_esp', Adornee = ch, Enabled = true,
                        FillColor = C.red, OutlineColor = C.text,
                        FillTransparency = .67, OutlineTransparency = 0,
                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                    })
                    highlights[p] = marker
                end
                if state.ESPBox and not overlays[p] then
                    overlays[p] = makeOverlay(p)
                elseif not state.ESPBox and overlays[p] then
                    overlays[p].frame:Destroy()
                    overlays[p] = nil
                end
            end
        end
    end
end
local function renderESP(cam)
    for p, overlay in pairs(overlays) do
        local ch = p.Character
        local hum = ch and ch:FindFirstChildOfClass('Humanoid')
        overlay.frame.Visible = false
        if state.ESP and state.ESPBox and opponent(p, state.ESPTeam)
            and ch and hum and hum.Health > 0 then
            local cf, size = ch:GetBoundingBox()
            local center = cam:WorldToViewportPoint(cf.Position)
            if center.Z > 0 then
                local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
                local valid = true
                for _, x in ipairs({-1, 1}) do
                    for _, y in ipairs({-1, 1}) do
                        for _, z in ipairs({-1, 1}) do
                            local point = cam:WorldToViewportPoint(cf:PointToWorldSpace(
                                Vector3.new(size.X*x, size.Y*y, size.Z*z)*.5))
                            if point.Z <= .05 then
                                valid = false
                            else
                                minX, minY = math.min(minX, point.X), math.min(minY, point.Y)
                                maxX, maxY = math.max(maxX, point.X), math.max(maxY, point.Y)
                            end
                        end
                    end
                end
                local view = cam.ViewportSize
                if valid and maxX > 0 and maxY > 0 and minX < view.X and minY < view.Y then
                    overlay.frame.Position = UDim2.fromOffset(minX, minY)
                    overlay.frame.Size = UDim2.fromOffset(math.max(2, maxX-minX), math.max(2, maxY-minY))
                    overlay.health.Size = UDim2.fromScale(1, math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1))
                    overlay.frame.Visible = true
                end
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
    clearESP(p)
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
    if espElapsed >= .1 then refreshESP(); espElapsed = 0 end
    if next(overlays) then renderESP(cam) end
    if state.Aim and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local part = nearest(cam)
        if part then
            local goal = CFrame.lookAt(cam.CFrame.Position, part.Position)
            cam.CFrame = cam.CFrame:Lerp(goal, 1 - math.exp(-dt * 25 / state.Smooth))
        end
    end
end)
renderPage('combat')
