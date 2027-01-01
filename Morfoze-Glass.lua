-- Morfoze Glass · client visuals for Roblox Studio.
-- Place as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- Optional Sky objects: ReplicatedStorage > MorfozeSkies > 1, 2, 3, 4, 5, 6.
-- RightShift / M tile to open. System > Unload releases local changes.
-- Optional character/player attributes: Armor, MaxArmor, HelmetDurability,
-- ChestplateDurability, LeggingsDurability and BootsDurability (0..100).
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local TextMetrics = game:GetService("TextService")
local Tween = game:GetService("TweenService")
local Light = game:GetService("Lighting")
local World = game:GetService("Workspace")
local player = Players.LocalPlayer
if not player then return end
local gui = player:WaitForChild("PlayerGui")
local name = "MorfozeGlass"
local previous = gui:FindFirstChild(name)
if previous then
    local quit = previous:FindFirstChild("Unload")
    if quit and quit:IsA("BindableEvent") then quit:Fire() end
    if previous.Parent then previous:Destroy() end
end

local rgb, px, ud, v2, v3 = Color3.fromRGB, UDim2.fromOffset, UDim2.new, Vector2.new, Vector3.new
local cf, rot, rad = CFrame.new, CFrame.Angles, math.rad
local clamp, round, sin = math.clamp, math.round, math.sin
local white, snow, muted, black = rgb(255, 255, 255), rgb(249, 249, 252), rgb(184, 187, 200), rgb(12, 13, 18)
local themes = {
    { "Янтарь", rgb(255, 216, 74), rgb(255, 137, 47) },
    { "Сакура", rgb(255, 126, 212), rgb(175, 86, 255) },
    { "Аметист", rgb(177, 142, 255), rgb(105, 100, 255) },
    { "Лёд", rgb(92, 211, 255), rgb(66, 113, 255) },
    { "Полюс", rgb(84, 243, 195), rgb(27, 170, 215) },
    { "Магма", rgb(255, 110, 89), rgb(255, 63, 130) },
}
local defaults = {
    theme = 1,
    motion = true,
    glass = 75,
    blur = true,
    linked = true,
    third = false,
    zoom = 9,
    fov = false,
    angle = 78,
    blade = true,
    back = true,
    shape = 1,
    left = false,
    size = 100,
    sway = true,
    slash = true,
    sky = false,
    weather = 1,
    skyId = 1,
    glow = false,
    rays = false,
    haze = 26,
    rings = true,
    landing = true,
    rainbow = true,
    radius = 5,
    trail = false,
    sparks = false,
    gems = false,
    aura = false,
    watermark = true,
    clock = true,
    list = true,
    listLeft = false,
    listColor = 1,
    health = true,
    armor = true,
    gear = false,
    speed = false,
    compass = false,
    damage = true,
    cross = false,
    crossType = 1,
    hudSize = 100,
    adaptive = true,
    eco = false,
    shadows = false,
    post = false,
}
local s = {}
local open, stopped, slow, fps, elapsed = true, false, false, 0, 0
local accent, secondary
local function palette()
    accent, secondary = themes[s.theme][2], themes[s.theme][3]
end
local function reset()
    for k, v in pairs(defaults) do
        s[k] = v
    end
    palette()
end
reset()
local function lite()
    return s.eco or (s.adaptive and slow)
end
local function make(class, parent, id, props)
    local o = Instance.new(class)
    o.Name = id
    for k, v in pairs(props or {}) do
        o[k] = v
    end
    o.Parent = parent
    return o
end
local screen = make("ScreenGui", gui, name, {
    DisplayOrder = 41,
    ResetOnSpawn = false,
    ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local quit = make("BindableEvent", screen, "Unload")
local links, avatarLinks, cameraLinks = {}, {}, {}
local function listen(event, fn, bucket)
    local connection = event:Connect(fn)
    table.insert(bucket or links, connection)
    return connection
end
local function clear(bucket)
    for i = #bucket, 1, -1 do
        bucket[i]:Disconnect()
        bucket[i] = nil
    end
end
local function discard(o)
    if o then o:Destroy() end
end
local function ease(o, goal, time)
    if s.motion and not lite() then
        Tween:Create(o, TweenInfo.new(time or 0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal)
            :Play()
    else
        for k, v in pairs(goal) do
            o[k] = v
        end
    end
end
local function sequence(colors)
    local keys = {}
    for i, c in ipairs(colors) do
        keys[i] = ColorSequenceKeypoint.new((i - 1) / (#colors - 1), c)
    end
    return ColorSequence.new(keys)
end
local function fading(numbers)
    local keys = {}
    for i, x in ipairs(numbers) do
        keys[i] = NumberSequenceKeypoint.new((i - 1) / (#numbers - 1), x)
    end
    return NumberSequence.new(keys)
end
local spectrum = sequence({
    rgb(255, 93, 176),
    rgb(182, 113, 255),
    rgb(69, 200, 255),
    rgb(86, 255, 176),
    rgb(255, 233, 91),
    rgb(255, 89, 150),
})
local function paint()
    return s.rainbow and spectrum or sequence({ accent, secondary, accent })
end

-- Each group owns a small set of properties. Restore only if still unchanged.
local function overrides()
    local records = {}
    local function set(o, k, v)
        records[o] = records[o] or {}
        local rec = records[o][k]
        if not rec then
            rec = { initial = o[k] }
            records[o][k] = rec
        end
        if o[k] ~= v then o[k] = v end
        rec.last = o[k]
    end
    local function restore()
        for o, props in pairs(records) do
            for k, r in pairs(props) do
                pcall(function()
                    if o[k] == r.last then o[k] = r.initial end
                end)
            end
        end
        records = {}
    end
    return set, restore
end
local applyCam, refresh, layout, updateHud, updateBlade, renderPage, unload
local character, hum, root, camera
local setFov, resetFov = overrides()
local stateCam
local function zoomRange(minimum, maximum)
    player.CameraMaxZoomDistance = math.max(player.CameraMinZoomDistance, maximum)
    player.CameraMinZoomDistance = minimum
    player.CameraMaxZoomDistance = maximum
end
local function endZoom()
    if stateCam then
        zoomRange(stateCam.min, stateCam.max)
        player.CameraMode = stateCam.mode
        stateCam = nil
    end
end
local function scripted()
    return not camera or camera.CameraType == Enum.CameraType.Scriptable
end
applyCam = function()
    if s.third and not scripted() then
        stateCam = stateCam
            or { min = player.CameraMinZoomDistance, max = player.CameraMaxZoomDistance, mode = player.CameraMode }
        player.CameraMode = Enum.CameraMode.Classic
        zoomRange(s.zoom, s.zoom)
    else
        endZoom()
    end
    if s.fov and not scripted() then
        setFov(camera, "FieldOfView", s.angle)
    else
        resetFov()
    end
end
local fxFolder = make("Folder", World, "MorfozeLocalFX")
local blur = make("BlurEffect", Light, "MorfozeFrost", { Size = 0, Enabled = false })
local bloom = make(
    "BloomEffect",
    Light,
    "MorfozeBloom",
    { Intensity = 0.34, Size = 24, Threshold = 1.02, Enabled = false }
)
local rays =
    make("SunRaysEffect", Light, "MorfozeLight", { Intensity = 0.065, Spread = 0.78, Enabled = false })
local grade = make("ColorCorrectionEffect", Light, "MorfozeGrade", { Enabled = false })
local own = { [blur] = true, [bloom] = true, [rays] = true, [grade] = true }
local setPost, resetPost = overrides()
local setShadow, resetShadow = overrides()
local function reduce(o)
    if s.post and not own[o] and o:IsA("PostEffect") then setPost(o, "Enabled", false) end
end
local function syncPost()
    resetPost()
    if s.post then
        for _, o in ipairs(Light:GetChildren()) do
            reduce(o)
        end
        if camera then
            for _, o in ipairs(camera:GetChildren()) do
                reduce(o)
            end
        end
    end
end
local function watchCamera()
    clear(cameraLinks)
    resetFov()
    camera = World.CurrentCamera
    if camera then
        listen(camera:GetPropertyChangedSignal("CameraType"), function()
            applyCam()
            if updateBlade then updateBlade(false) end
            if refresh then
                refresh()
                updateHud()
            end
        end, cameraLinks)
        listen(camera.ChildAdded, reduce, cameraLinks)
    end
    syncPost()
    applyCam()
    if updateBlade then updateBlade(false) end
    if refresh then
        refresh()
        updateHud()
    end
end
listen(World:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
listen(Light.ChildAdded, reduce)
watchCamera()
-- Sky recipes use local atmosphere and celestial settings, no texture downloads.
local skies = {
    { "Закат", 17.7, rgb(255, 202, 143), rgb(125, 87, 123), rgb(255, 239, 208), 700 },
    { "Рассвет", 6.35, rgb(255, 186, 225), rgb(143, 102, 163), rgb(255, 224, 246), 1300 },
    { "Сумерки", 18.7, rgb(187, 159, 255), rgb(80, 67, 138), rgb(225, 209, 255), 2400 },
    { "Полночь", 0.4, rgb(113, 158, 239), rgb(44, 50, 116), rgb(193, 218, 255), 4000 },
    { "Север", 4.7, rgb(129, 255, 221), rgb(47, 109, 170), rgb(203, 255, 245), 3200 },
    { "Зарево", 17.95, rgb(255, 135, 102), rgb(147, 66, 104), rgb(255, 201, 178), 1050 },
}
local setSky, undoSky = overrides()
local setTextures, undoTextures = overrides()
local skyFaces = {
    "SkyboxBk",
    "SkyboxDn",
    "SkyboxFt",
    "SkyboxLf",
    "SkyboxRt",
    "SkyboxUp",
    "MoonTextureId",
    "SunTextureId",
}
local activeTemplate
local function textures(sky)
    local collection = game:GetService("ReplicatedStorage"):FindFirstChild("MorfozeSkies")
    local template = collection and collection:FindFirstChild(tostring(s.skyId))
    if template == activeTemplate then return end
    undoTextures()
    activeTemplate = template
    if template and template:IsA("Sky") then
        for _, k in ipairs(skyFaces) do
            setTextures(sky, k, template[k])
        end
    end
end
local createdSky, createdAir
local function resetSky()
    undoTextures()
    activeTemplate = nil
    undoSky()
    discard(createdSky)
    discard(createdAir)
    createdSky, createdAir = nil, nil
    grade.Enabled = false
end
local function syncSky()
    if not s.sky then
        resetSky()
        return
    end
    local sky = Light:FindFirstChildOfClass("Sky")
    if not sky then
        createdSky = make("Sky", Light, "MorfozeSky")
        sky = createdSky
    end
    local air = Light:FindFirstChildOfClass("Atmosphere")
    if not air then
        createdAir = make("Atmosphere", Light, "MorfozeAir")
        air = createdAir
    end
    textures(sky)
    local p = skies[s.skyId]
    setSky(Light, "ClockTime", p[2])
    setSky(Light, "OutdoorAmbient", p[3]:Lerp(p[4], 0.55))
    setSky(Light, "Ambient", p[4]:Lerp(black, 0.35))
    setSky(air, "Color", p[3])
    setSky(air, "Decay", p[4])
    setSky(air, "Density", 0.09 + s.haze * 0.005)
    setSky(air, "Haze", s.haze * 0.028)
    setSky(air, "Glare", s.haze * 0.01)
    setSky(sky, "StarCount", p[6])
    setSky(sky, "CelestialBodiesShown", true)
    setSky(sky, "SunAngularSize", 17)
    setSky(sky, "MoonAngularSize", 15)
    grade.TintColor = p[5]:Lerp(white, 0.5)
    grade.Saturation = 0.13
    grade.Contrast = 0.045
    grade.Brightness = 0.027
    grade.Enabled = not lite() and not s.post
end
local function syncLight()
    if s.shadows then
        setShadow(Light, "GlobalShadows", false)
    else
        resetShadow()
    end
    bloom.Enabled = s.glow and not lite() and not s.post
    rays.Enabled = s.rays and not lite() and not s.post
    grade.Enabled = s.sky and not lite() and not s.post
    blur.Enabled = open and s.blur and not lite() and not s.post
    if blur.Enabled then blur.Size = 12 end
end

local function plain(parent, id, size, tint)
    return make("Part", parent, id, {
        Size = size,
        Color = tint,
        Anchored = true,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
    })
end
-- Only the local avatar creates effects. Up to three floor waves can coexist.
local circles, decor, gems = {}, {}, {}
local weather, lastJump, lastLand = nil, -2, -2
local function cleanWaves()
    for _, item in ipairs(circles) do
        discard(item.plane)
    end
    circles = {}
end
local function makeWave(isLanding)
    if not root or not hum or not s.rings or (isLanding and not s.landing) then return end
    local y = hum.HipHeight + root.Size.Y * 0.5
    if hum.RigType == Enum.HumanoidRigType.R6 then y = y + 2 end
    local origin = root.Position - v3(0, y - 0.12, 0)
    local cap = lite() and 1 or 3
    while #circles >= cap do
        discard(table.remove(circles, 1).plane)
    end
    local plane = plain(fxFolder, "Wave", v3(0.5, 0.035, 0.5), white)
    plane.Transparency = 1
    plane.CFrame = cf(origin)
    local surface = make("SurfaceGui", plane, "Ripple", {
        Face = Enum.NormalId.Top,
        CanvasSize = v2(320, 320),
        SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
        LightInfluence = 0,
        AlwaysOnTop = false,
    })
    local strokes = {}
    for i = 1, lite() and 1 or 3 do
        local r = i == 3 and 0.77 or 0.88
        local disk = make("Frame", surface, "Circle", {
            Size = UDim2.fromScale(r, r),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = v2(0.5, 0.5),
            BackgroundTransparency = 1,
        })
        make("UICorner", disk, "Round", { CornerRadius = UDim.new(0.5, 0) })
        local outline = make(
            "UIStroke",
            disk,
            "Light",
            { Color = white, Thickness = ({ 5, 16, 2 })[i], Transparency = 0.85 }
        )
        make("UIGradient", outline, "Spectrum", { Color = paint(), Rotation = isLanding and 55 or 135 })
        strokes[i] = outline
    end
    table.insert(circles, { plane = plane, start = elapsed, strokes = strokes, land = isLanding })
end
local function stepWaves()
    for i = #circles, 1, -1 do
        local w = circles[i]
        local k = (elapsed - w.start) / (w.land and 0.48 or 0.79)
        if k >= 1 then
            discard(w.plane)
            table.remove(circles, i)
        else
            local diameter = 0.7 + s.radius * (w.land and 1.55 or 2) * (1 - (1 - k) ^ 2)
            w.plane.Size = v3(diameter, 0.035, diameter)
            for j, line in ipairs(w.strokes) do
                line.Transparency = 1 - ({ 0.96, 0.21, 0.5 })[j] * (1 - k * k)
            end
        end
    end
end
local function remember(o)
    table.insert(decor, o)
    return o
end
local function cleanAvatar()
    for _, item in ipairs(decor) do
        discard(item)
    end
    decor, gems, weather = {}, {}, nil
end
local function syncAvatar()
    cleanAvatar()
    if not root then return end
    local function point(id, x, y, z)
        return remember(make("Attachment", root, id, { Position = v3(x, y, z) }))
    end
    if s.trail then
        local a, b = point("WakeTop", 0, 0.4, 0.7), point("WakeBase", 0, -1.4, 0.7)
        make(
            "Trail",
            a,
            "Ribbon",
            {
                Attachment0 = a,
                Attachment1 = b,
                LightEmission = 1,
                LightInfluence = 0,
                FaceCamera = true,
                Color = paint(),
                Lifetime = lite() and 0.22 or 0.48,
                MinLength = 0.16,
                WidthScale = NumberSequence.new(1, 0),
                Transparency = fading({ 0.13, 0.42, 1 }),
            }
        )
    end
    if s.aura and not lite() then
        make(
            "PointLight",
            point("Pulse", 0, 0, 0),
            "Aura",
            { Color = accent, Range = 9, Brightness = 1.2, Shadows = false }
        )
    end
    if s.sparks then
        make("ParticleEmitter", point("Stars", 0, -1.3, 0), "Sparks", {
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = paint(),
            LightEmission = 1,
            Size = fading({ 0.12, 0.3, 0 }),
            Rate = lite() and 4 or 19,
            Lifetime = NumberRange.new(0.6, 1.25),
            Speed = NumberRange.new(2, 4),
            SpreadAngle = v2(120, 120),
            Acceleration = v3(0, 2, 0),
        })
    end
    if s.gems and not lite() then
        for i = 1, 5 do
            local part = remember(
                plain(fxFolder, "Satellite", v3(0.17, 0.26, 0.17), i % 2 == 0 and secondary or accent)
            )
            part.CFrame = root.CFrame
            gems[i] = part
        end
    end
    if s.weather > 1 then
        local rain = s.weather == 3
        local fireflies = s.weather == 4
        weather = remember(plain(fxFolder, "Weather", v3(34, 1, 34), white))
        weather.Transparency = 1
        weather.CFrame = cf(root.Position + v3(0, fireflies and 0 or 12, 0))
        make("ParticleEmitter", weather, "Drops", {
            Texture = rain and "rbxasset://textures/particles/smoke_main.dds"
                or "rbxasset://textures/particles/sparkles_main.dds",
            Orientation = rain and Enum.ParticleOrientation.VelocityParallel
                or Enum.ParticleOrientation.FacingCamera,
            Squash = NumberSequence.new(rain and 1.8 or 0),
            EmissionDirection = fireflies and Enum.NormalId.Top or Enum.NormalId.Bottom,
            Color = fireflies and paint() or sequence({ white, rgb(178, 207, 255) }),
            LightEmission = fireflies and 1 or 0.55,
            SpreadAngle = v2(10, 10),
            Lifetime = NumberRange.new(rain and 0.85 or 3),
            Transparency = fading({ 1, 0.22, 0.3, 1 }),
            Rate = (lite() and 0.24 or 1) * (rain and 110 or fireflies and 14 or 51),
            Speed = NumberRange.new(rain and 31 or fireflies and 1.2 or 6),
            Size = NumberSequence.new(rain and 0.41 or 0.24),
        })
    end
end
-- UI toolkit. The scene blur is separate from the translucent interface layers.
local U = {}
function U.box(p, id, x, y, w, h, c, r, alpha, class)
    local b = make(class or "Frame", p, id, {
        Position = px(x, y),
        Size = px(w, h),
        BackgroundColor3 = c or white,
        BackgroundTransparency = c and (alpha or 0) or 1,
        BorderSizePixel = 0,
    })
    if r then make("UICorner", b, "Round", { CornerRadius = UDim.new(0, r) }) end
    return b
end
function U.button(p, id, x, y, w, h, fn, c, r, alpha)
    local b = U.box(p, id, x, y, w, h, c, r, alpha, "TextButton")
    b.Text = ""
    b.AutoButtonColor = false
    if fn then b.Activated:Connect(fn) end
    return b
end
function U.text(p, id, str, x, y, w, h, size, c, bold, align)
    local b = U.box(p, id, x, y, w, h, nil, nil, nil, "TextLabel")
    b.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    b.TextColor3 = c or snow
    b.TextSize = size
    b.TextXAlignment = align or Enum.TextXAlignment.Left
    b.Text = str
    b.TextTruncate = Enum.TextTruncate.AtEnd
    return b
end
function U.edge(b, c, alpha, width)
    return make(
        "UIStroke",
        b,
        "Edge",
        {
            Color = c or white,
            Thickness = width or 1,
            Transparency = alpha or 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }
    )
end
function U.fade(b, colors, angle, alphas)
    local g = make("UIGradient", b, "Sheen", { Color = sequence(colors), Rotation = angle or 0 })
    if alphas then g.Transparency = fading(alphas) end
    return g
end
function U.line(p, x1, y1, x2, y2, w, c, alpha)
    local dx, dy = x2 - x1, y2 - y1
    local b =
        U.box(p, "Stroke", (x1 + x2) * 0.5, (y1 + y2) * 0.5, math.sqrt(dx * dx + dy * dy) + 1, w, c, 4, alpha)
    b.AnchorPoint = v2(0.5, 0.5)
    b.Rotation = math.deg(math.atan2(dy, dx))
    return b
end
function U.icon(p, id, x, y, size, c)
    local base = U.box(p, "Icon", x, y, 24, 24)
    make("UIScale", base, "Scale", { Scale = size / 24 })
    local parts, rims = {}, {}
    local function line(a, b, d, e, t)
        table.insert(parts, U.line(base, a, b, d, e, t or 2, c))
    end
    local function path(...)
        local q = { ... }
        for i = 1, #q - 2, 2 do
            line(q[i], q[i + 1], q[i + 2], q[i + 3])
        end
    end
    local function ring(a, b, w, h, r)
        table.insert(rims, U.edge(U.box(base, "Ring", a, b, w, h, nil, r), c, 0, 1.9))
    end
    if id == "logo" then
        line(2, 19, 6, 5, 4)
        line(6, 5, 11, 15, 4)
        line(11, 15, 22, 5, 4)
        line(22, 5, 18, 19, 4)
    elseif id == 1 then
        ring(3, 3, 7, 10, 2)
        ring(14, 3, 7, 5, 2)
        ring(3, 17, 7, 4, 2)
        ring(14, 12, 7, 9, 2)
    elseif id == 2 then
        ring(2, 6, 20, 14, 4)
        ring(8, 9, 8, 8, 4)
        path(7, 6, 9, 3, 15, 3, 17, 6)
    elseif id == 3 then
        path(7, 14, 17, 4, 22, 2, 20, 8, 10, 17)
        line(4, 11, 13, 20, 2.4)
        line(7, 17, 3, 21, 2.4)
        line(2, 19, 5, 22)
    elseif id == 4 then
        path(10, 3, 12, 10, 18, 12, 12, 14, 10, 21, 8, 14, 2, 12, 8, 10, 10, 3)
        line(18, 2, 18, 8)
        line(15, 5, 21, 5)
        line(17, 19, 21, 19)
        line(19, 17, 19, 21)
    elseif id == 5 then
        ring(2, 4, 20, 16, 3)
        line(3, 9, 21, 9)
        line(10, 9, 10, 19)
    elseif id == 6 then
        for i = 0, 2 do
            local yy, a = 5 + 7 * i, i == 1 and 15 or 8
            line(2, yy, a - 3, yy)
            line(a + 3, yy, 22, yy)
            ring(a - 2.5, yy - 2.5, 5, 5, 3)
        end
    elseif id == "edit" then
        path(4, 16, 16, 4, 20, 8, 8, 20, 3, 21, 4, 16)
        line(13, 7, 17, 11)
    elseif id == "search" then
        ring(3, 3, 13, 13, 7)
        line(15, 15, 21, 21, 2.6)
    elseif id == "close" then
        line(6, 6, 18, 18)
        line(6, 18, 18, 6)
    elseif id == "prev" then
        path(15, 6, 9, 12, 15, 18)
    elseif id == "next" then
        path(9, 6, 15, 12, 9, 18)
    elseif id == "shield" then
        path(3, 6, 12, 3, 21, 6, 20, 14, 17, 18, 12, 21, 7, 18, 4, 14, 3, 6)
    elseif id == "heart" then
        path(3, 9, 4, 5, 8, 4, 12, 7, 16, 4, 20, 5, 21, 9, 20, 13, 12, 21, 4, 13, 3, 9)
    elseif id == "bolt" then
        path(14, 2, 4, 14, 11, 14, 9, 22, 20, 9, 13, 9, 14, 2)
    end
    return function(color)
        for _, v in ipairs(parts) do
            v.BackgroundColor3 = color
        end
        for _, v in ipairs(rims) do
            v.Color = color
        end
    end
end
local stage = U.box(screen, "Canvas", 0, 0, 0, 0)
stage.Size = UDim2.fromScale(1, 1)
local hud = U.box(stage, "Overlay", 0, 0, 0, 0)
hud.Size = UDim2.fromScale(1, 1)
local bladeNames = { "Солярис", "Сакура", "Разлом", "Иней", "Вихрь", "Пепел" }
local bladeView, preview, lastSlash = nil, nil, -3
local carried, lastPose
-- The wrist overlay, back mount and collection share one geometry builder.
local function model(view, ratio, n, base)
    ratio = ratio or 1
    n = n or s.shape
    base = base or cf(0, 0, 0)
    local main, alt = accent, secondary
    local pale, dark = white:Lerp(main, 0.35), rgb(26, 22, 42):Lerp(alt, 0.19)
    local function bar(x, y, w, h, color, tilt, z, thick)
        local piece = plain(view, "Facet", v3(w * ratio, h * ratio, (thick or 0.17) * ratio), color)
        piece.CFrame = base * cf(x * ratio, y * ratio, (z or 0) * ratio) * rot(0, 0, rad(tilt or 0))
        return piece
    end
    -- Each guard has a different silhouette even at thumbnail size.
    bar(0, -3.1, 0.33, 1.85, dark, 0, 0, 0.3)
    for i = 0, 4 do
        bar(0, -3.72 + i * 0.31, 0.34, 0.105, i % 2 == 0 and alt or main, 22, 0.12)
    end
    bar(0, -4.02, 0.43, 0.43, main, 45)
    bar(0, -4.02, 0.25, 0.25, pale, 45, 0.08)
    for _, side in ipairs({ -1, 1 }) do
        if n == 1 then
            bar(0.49 * side, -2.16, 0.99, 0.32, dark)
            bar(0.66 * side, -2.03, 0.94, 0.14, alt, side * 14, 0.1)
            bar(1.05 * side, -1.84, 0.52, 0.22, main, side * 42)
            bar(1.19 * side, -1.68, 0.21, 0.21, pale, 45, 0.1)
        elseif n == 2 then
            bar(0.39 * side, -2.12, 0.8, 0.28, dark)
            bar(0.71 * side, -2.27, 0.21, 0.48, alt, 0, 0.04)
            bar(0.71 * side, -2.5, 0.21, 0.15, pale, 0, 0.09)
        elseif n == 3 then
            bar(0.55 * side, -2.04, 1.07, 0.27, dark, side * 15)
            bar(0.87 * side, -1.61, 0.26, 1.12, alt, -side * 21)
            bar(1.05 * side, -1.07, 0.15, 0.23, pale, -side * 21)
        elseif n == 4 then
            bar(0.57 * side, -1.89, 1.22, 0.19, alt, side * 32)
            bar(0.61 * side, -2.13, 0.91, 0.16, main, -side * 12)
            bar(1.04 * side, -1.6, 0.38, 0.38, pale, 45)
        elseif n == 5 then
            bar(0.57 * side, -2.18 + 0.13 * side, 1.12, 0.22, main, 15)
            bar(1.16 * side, -2.18 + 0.08 * side, 0.54, 0.2, alt, -37)
        else
            bar(0.61 * side, -2.2, 1.35, 0.49, dark)
            bar(0.93 * side, -2.05, 0.81, 0.22, alt, side * 13, 0.05)
            bar(1.16 * side, -1.76, 0.38, 0.61, main, 0, -0.02)
        end
    end
    if n == 1 then
        bar(0, 0.61, 0.65, 5.6, alt)
        bar(-0.11, 0.62, 0.41, 5.68, main, 0, 0.06)
        bar(-0.31, 0.55, 0.065, 5.5, pale, 0, 0.1)
        for i = 1, 5 do
            bar(0, 3.27 + i * 0.16, 0.64 - 0.109 * i, 0.22, main)
        end
        bar(0.06, -0.8, 0.11, 2.35, dark, 0, 0.14)
        for j = 0, 2 do
            bar(0.06, 0.62 + j * 0.42, 0.145, 0.145, pale, 45, 0.13)
        end
    elseif n == 2 then
        for i = 0, 7 do
            local bend = math.max(0, i - 3) ^ 2 * 0.032
            bar(bend, -1.78 + i * 0.76, 0.39, 0.81, main, -bend * 27)
            bar(bend - 0.15, -1.78 + i * 0.76, 0.072, 0.81, pale, -bend * 27, 0.1)
            bar(bend + 0.17, -1.78 + i * 0.76, 0.05, 0.81, alt, -bend * 27, 0.1)
        end
        bar(0.65, 3.96, 0.21, 0.54, pale, -23)
    elseif n == 3 then
        for _, side in ipairs({ -1, 1 }) do
            bar(side * 0.33, 0.55, 0.29, 5.55, main, side * 2.7)
            bar(side * 0.45, 0.24, 0.1, 4.72, alt, side * 2.7, 0.09)
            bar(side * 0.14, 3.6, 0.15, 1.16, pale, side * 10)
            bar(side * 0.61, -1.31, 0.23, 1.86, alt, -side * 19)
        end
        for i = 0, 4 do
            bar(0, -1.4 + i * 0.62, 0.16, 0.16, pale, 45, 0.1)
        end
    elseif n == 4 then
        bar(0, 0.83, 0.35, 6.05, pale)
        for _, side in ipairs({ -1, 1 }) do
            for i = 0, 3 do
                bar(side * (0.42 - i * 0.044), -1.3 + i * 1.04, 0.23, 1.36, main, -side * (36 - i * 4))
            end
        end
        bar(0, 3.82, 0.4, 0.4, main, 45)
        bar(0, 0.95, 0.1, 4.72, alt, 0, 0.11)
    elseif n == 5 then
        for i = 0, 12 do
            local a = i * 0.53
            bar(0.38 * sin(a), -1.92 + i * 0.47, 0.5 - i * 0.022, 0.59, main, -22 * math.cos(a))
            bar(0.38 * sin(a) - 0.09, -1.92 + i * 0.47, 0.065, 0.55, pale, -22 * math.cos(a), 0.12)
        end
    else
        bar(0, 0.54, 1.16, 5.35, dark)
        bar(-0.33, 0.48, 0.39, 5.34, alt, 0, 0.11)
        bar(0.18, 0.64, 0.1, 5.18, main, 0, 0.11)
        for i = 0, 6 do
            bar(-0.58, -1.8 + i * 0.74, 0.48, 0.68, main, 29, 0.05)
        end
        for i = 0, 3 do
            bar(-0.12 * i, 3.33 + i * 0.21, 1.12 - i * 0.28, 0.24, main)
        end
    end
    bar(0, -2.07, 0.69, 0.69, dark, 45, 0.19)
    bar(0, -2.07, 0.47, 0.47, main, 45, 0.26)
    bar(0, -2.07, 0.27, 0.27, pale, 45, 0.34)
end
local function viewport(parent, id, w, h, fov)
    local box = U.box(parent, id, 0, 0, w, h, nil, nil, nil, "ViewportFrame")
    box.Ambient = rgb(234, 234, 248)
    box.LightColor = rgb(235, 228, 217)
    box.LightDirection = v3(0.32, -0.5, -1)
    local camera3d = make("Camera", box, "Lens", { FieldOfView = fov })
    box.CurrentCamera = camera3d
    return { box = box, lens = camera3d }
end
local function viewBlade(parent, id, w, h)
    local view = viewport(parent, id, w, h, 26)
    model(view.box)
    return view
end
local function pose(time)
    if open and preview then
        local yaw = s.motion and sin(time * 1.2) * 0.49 or 0.14
        local roll = preview.tall and 38 or 61
        preview.lens.CFrame = rot(0, 0, rad(roll)) * rot(0, yaw, 0) * cf(0, 0, preview.tall and 16.9 or 12.1)
    elseif not open and bladeView then
        local hand = s.left and -1 or 1
        local phase = clamp((time - lastSlash) / 0.4, 0, 1)
        local swipe = s.slash and sin(math.pi * phase) or 0
        local k = s.sway and sin(time * 3.4) or 0
        bladeView.lens.CFrame = cf(0, k * 0.14, 0)
            * rot(0, 0, rad(hand * (-24 + swipe * 68 + k * 2)))
            * rot(0, hand * (0.23 + swipe * 0.54), 0)
            * cf(0, 0, 19 + swipe * 2)
    end
end
local function carry()
    if not carried or not root or root.CFrame == lastPose then return end
    lastPose = root.CFrame
    carried:PivotTo(lastPose * cf(0, 0.15, 0.85) * rot(0, math.pi, rad(s.left and -42 or 42)))
end
updateBlade = function(rebuild)
    local mounted = s.blade and s.back and s.third and not scripted() and root ~= nil
    if carried and (not mounted or rebuild) then
        discard(carried)
        carried, lastPose = nil, nil
    end
    if mounted and not carried then
        carried = Instance.new("Model")
        carried.Name = "MorfozeBlade"
        carried.WorldPivot = cf(0, 0, 0)
        model(carried, 0.5)
        carried:ScaleTo(s.size / 100)
        carry()
        carried.Parent = fxFolder
    end
    if carried and carried:GetScale() ~= s.size / 100 then carried:ScaleTo(s.size / 100) end
    if bladeView and (not s.blade or mounted or rebuild) then
        discard(bladeView.box)
        bladeView = nil
    end
    if not s.blade or mounted then return end
    if not bladeView then bladeView = viewBlade(hud, "ViewModel", 1, 1) end
    local portrait = stage.AbsoluteSize.Y > stage.AbsoluteSize.X
    local extent =
        math.floor(math.min(stage.AbsoluteSize.Y * 0.54, stage.AbsoluteSize.X * 0.46) * s.size / 100)
    local lift = portrait and (s.health or s.gear or s.armor) and math.floor(88 + (0.84 * s.hudSize))
        or math.floor(stage.AbsoluteSize.Y * 0.085)
    local v = bladeView.box
    v.Size = px(extent, extent)
    v.AnchorPoint = v2(s.left and 0 or 1, 1)
    v.Position = ud(s.left and 0 or 1, s.left and 0 or -8, 1, -lift)
    pose(elapsed)
end

-- HUD statistics are based on replicated values for this player only.
local H = {}
local function stat(key)
    local function read(obj)
        if not obj then return nil end
        local a = obj:GetAttribute(key)
        if typeof(a) == "number" then return a end
        local child = obj:FindFirstChild(key)
        if child and (child:IsA("NumberValue") or child:IsA("IntValue")) then return child.Value end
    end
    local value = read(character) or read(player) or read(player:FindFirstChild("leaderstats"))
    if value and value == value and math.abs(value) < 1e9 then return math.max(value, 0) end
    return nil
end
local function pill(p, id, w, h)
    local frame = U.box(p, id, 0, 0, w, h, black, 11, 0.21)
    U.edge(frame, white, 0.81)
    U.fade(frame, { rgb(211, 219, 246), white }, 90, { 0.05, 0.19 })
    return frame
end
local function setText(o, value)
    if o.Text ~= value then o.Text = value end
end
H.tag = pill(hud, "Watermark", 126, 32)
H.tag.Position = px(64, 13)
H.tagTitle = U.text(H.tag, "Brand", "MORFOZE", 10, 0, 79, 32, 12, accent, true)
H.tagData = U.text(H.tag, "Info", "", 82, 0, 138, 32, 12, snow)
H.stats = pill(hud, "Vitals", 174, 74)
H.stats.Position = ud(0.5, 0, 1, -58)
H.stats.AnchorPoint = v2(0.5, 1)
function H.bar(key, id)
    local bar = U.box(H.stats, key, 0, 0, 174, 24)
    local tint = U.icon(bar, id, 10, 4, 16, accent)
    local bg = U.box(bar, "Track", 34, 10, 73, 5, white, 4, 0.8)
    local fg = U.box(bg, "Level", 0, 0, 73, 5, white, 4)
    local value = U.text(bar, "Number", "", 110, 0, 54, 24, 11, snow, true, Enum.TextXAlignment.Right)
    return { row = bar, tint = tint, fill = fg, label = value }
end
H.hp = H.bar("Health", "heart")
H.armor = H.bar("Armor", "shield")
H.gear = U.box(H.stats, "Gear", 0, 0, 174, 42)
H.slots = {}
H.slotNames = { "HelmetDurability", "ChestplateDurability", "LeggingsDurability", "BootsDurability" }
function H.equipment()
    -- Four pixel silhouettes. Only allocate the geometry if the row is shown.
    if #H.slots > 0 then return end
    local pieces = {
        { { 1, 1, 7, 3 }, { 0, 2, 2, 5 }, { 7, 2, 2, 5 }, { 2, 4, 5, 1 }, { 2, 1, 4, 1, true } },
        { { 0, 1, 3, 3 }, { 6, 1, 3, 3 }, { 2, 2, 5, 6 }, { 3, 2, 3, 1, true }, { 2, 4, 1, 3, true } },
        { { 1, 1, 7, 3 }, { 1, 4, 2, 4 }, { 6, 4, 2, 4 }, { 1, 1, 7, 1, true }, { 4, 2, 1, 1, true } },
        { { 1, 2, 3, 6 }, { 5, 2, 3, 6 }, { 0, 6, 1, 2 }, { 8, 6, 1, 2 }, { 1, 2, 3, 1, true }, {
            5,
            2,
            3,
            1,
            true,
        } },
    }
    for i, parts in ipairs(pieces) do
        local x = 5 + (i - 1) * 41
        local icon = U.box(H.gear, "GearIcon" .. i, x + 11, 4, 18, 18)
        for _, p in ipairs(parts) do
            U.box(icon, "Pixel", p[1] * 2, p[2] * 2, p[3] * 2, p[4] * 2, p[5] and white or muted)
        end
        local text =
            U.text(H.gear, "Value", "—", x, 22, 40, 15, 11, snow, true, Enum.TextXAlignment.Center)
        H.slots[i] = text
    end
end
H.nav = pill(hud, "Navigation", 144, 28)
H.nav.AnchorPoint = v2(0.5, 0)
H.nav.Position = ud(0.5, 0, 0, 14)
H.direction = U.text(H.nav, "Reading", "", 0, 0, 144, 28, 12, snow, true, Enum.TextXAlignment.Center)
H.list = U.box(hud, "ArrayList", 0, 0, 136, 100)
H.rows = {}
H.cross = U.box(hud, "Crosshair", 0, 0, 30, 30)
H.cross.Position = ud(0.5, -15, 0.5, -15)
H.hit = U.text(hud, "Damage", "", 0, 0, 100, 32, 19, white, true, Enum.TextXAlignment.Center)
H.hit.Visible = false
H.hit.TextStrokeTransparency = 0.48
H.scales = {}
for _, o in ipairs({ H.list, H.stats, H.nav, H.tag }) do
    H.scales[o] = make("UIScale", o, "SizeScale", { Scale = 1 })
end
function H.crosshair()
    H.cross.Visible = s.cross
    if not s.cross or (H.crossType == s.crossType and H.crossColor == accent) then return end
    H.crossType, H.crossColor = s.crossType, accent
    H.cross:ClearAllChildren()
    local function dot(x, y, w, h, r)
        local m = U.box(H.cross, "Mark", x, y, w, h, accent, r)
        U.edge(m, black, 0.42)
    end
    if s.crossType == 1 then
        dot(13, 13, 4, 4, 2)
    elseif s.crossType == 2 then
        dot(2, 14, 8, 2, 1)
        dot(20, 14, 8, 2, 1)
        dot(14, 2, 2, 8, 1)
        dot(14, 20, 2, 8, 1)
    else
        U.edge(U.box(H.cross, "Ring", 9, 9, 12, 12, nil, 6), accent, 0, 2)
    end
end
function H.readings()
    if s.watermark then
        local perf = fps > 0 and round(fps) .. " FPS" or "— FPS"
        setText(H.tagData, perf .. (s.clock and "  ·  " .. os.date("%H:%M") or ""))
    end
    if s.health then
        local hp, limit = hum and hum.Health, hum and hum.MaxHealth
        setText(H.hp.label, hp and tostring(round(hp)) or "—")
        H.hp.fill.Size = ud(hp and limit > 0 and clamp(hp / limit, 0, 1) or 0, 0, 1, 0)
    end
    if s.armor then
        local a, m = stat("Armor"), stat("MaxArmor")
        setText(H.armor.label, a and (round(a) .. (m and "/" .. round(m) or "")) or "—")
        H.armor.fill.Size = ud(a and m and m > 0 and clamp(a / m, 0, 1) or 0, 0, 1, 0)
    end
    if s.gear then
        H.equipment()
        for i, slot in ipairs(H.slotNames) do
            local v = stat(slot)
            H.slots[i].TextColor3 = not v and muted or v < 20 and rgb(255, 131, 121) or accent
            setText(H.slots[i], v and round(clamp(v, 0, 100)) .. "%" or "—")
        end
    end
    if s.speed or s.compass then
        local values = {}
        if s.compass and camera then
            local l = camera.CFrame.LookVector
            local angle = math.deg(math.atan2(l.X, -l.Z)) % 360
            local compass =
                { "С", "СВ", "В", "ЮВ", "Ю", "ЮЗ", "З", "СЗ" }
            table.insert(
                values,
                compass[round(angle / 45) % 8 + 1] .. " " .. (round(angle) % 360) .. "°"
            )
        end
        if s.speed and root then
            local v = root.AssemblyLinearVelocity
            table.insert(values, tostring(round(v2(v.X, v.Z).Magnitude)) .. " ст/с")
        end
        setText(H.direction, table.concat(values, "  ·  "))
    end
end
H.widths = {}
function H.measure(text)
    if not H.widths[text] then
        H.widths[text] = TextMetrics:GetTextSize(text, 12, Enum.Font.GothamBold, v2(512, 32)).X
    end
    return H.widths[text]
end
function H.entries()
    local items = {}
    local low = lite()
    local function add(on, label)
        if on then table.insert(items, label) end
    end
    add(s.third and not scripted(), "ThirdPerson")
    add(s.fov and not scripted(), "FieldOfView")
    add(s.blade, carried and "BackBlade" or "ViewModel")
    add(s.blade and not carried and s.slash, "SwingAnimation")
    add(s.rings, "JumpCircles")
    add(s.rings and s.landing, "LandingFX")
    add(s.sparks, "Fireflies")
    add(s.trail, "Ribbon")
    add(s.aura and not low, "Aura")
    add(s.gems and not low, "CrystalOrbit")
    add(s.sky, "CustomSky")
    add(s.weather > 1, ({ "", "Snow", "Rain", "Embers" })[s.weather])
    add(bloom.Enabled, "Bloom")
    add(rays.Enabled, "SunRays")
    add(s.health, "HealthBar")
    add(s.armor, "ArmorHUD")
    add(s.gear, "Durability")
    add(s.damage, "DamageText")
    add(s.cross, "Crosshair")
    add(s.watermark, "Watermark")
    add(s.compass, "Compass")
    add(s.speed, "Speedometer")
    add(s.shadows, "NoShadows")
    add(s.post, "MinimalFX")
    add(low, "Optimizer")
    table.sort(items, function(a, b)
        local aw, bw = H.measure(a), H.measure(b)
        return aw > bw or (aw == bw and a < b)
    end)
    return items
end
function H.syncList(scale)
    H.list.Visible = s.list
    if not s.list then return end
    local list = H.entries()
    local left = s.listLeft
    local width = stage.AbsoluteSize.X
    local margin = 12
    if left or (width < 232 + 202 * scale and s.watermark) then margin = math.max(61, 20 + 32 * scale) end
    if H.nav.Visible and width < 470 * scale then margin = math.max(margin, 65 + 28 * scale) end
    H.list.AnchorPoint = v2(left and 0 or 1, 0)
    H.list.Position = ud(left and 0 or 1, left and 12 or -12, 0, margin)
    local height = stage.AbsoluteSize.Y
    local bottom = height * 0.66 + 12
    if bladeView and left == s.left and height > width then
        local bladeTop = height + bladeView.box.Position.Y.Offset - bladeView.box.Size.Y.Offset
        bottom = math.min(bottom, bladeTop - 4)
    end
    local count = math.min(#list, math.max(1, math.floor((bottom - margin) / (18 * scale))))
    for i = 1, math.max(#H.rows, count) do
        local row = H.rows[i]
        if not row then
            local bg = U.box(H.list, "Entry", 0, (i - 1) * 18, 136, 18, black, nil, 0.39)
            local fade = U.fade(bg, { white, white, white }, 0, { 1, 0.24, 0 })
            local text = U.text(bg, "Module", "", 0, 0, 136, 18, 12, snow, true)
            text.TextStrokeTransparency = 0.51
            row = { bg = bg, fade = fade, label = text, edge = U.box(bg, "Bar", 0, 0, 2, 18, accent) }
            H.rows[i] = row
        end
        row.bg.Visible = i <= count
        if row.bg.Visible then
            local label = i == count and #list > count and "+" .. (#list - count + 1) or list[i]
            local w = clamp(H.measure(label) + 21, 32, 144)
            local k = (i - 1) / math.max(1, count - 1)
            local tone = s.listColor == 1 and accent:Lerp(secondary, k)
                or s.listColor == 2 and Color3.fromHSV((0.83 + k * 0.83) % 1, 0.57, 1)
                or snow
            row.bg.Position = px(left and 0 or 136 - w, (i - 1) * 18)
            row.bg.Size = px(w, 18)
            row.fade.Rotation = left and 180 or 0
            row.label.TextXAlignment = left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
            row.label.Position = px(left and 7 or 0, 0)
            row.label.Size = px(w - 7, 18)
            row.label.Text = label
            row.label.TextColor3 = tone
            row.edge.Position = px(left and 0 or w - 2, 0)
            row.edge.BackgroundColor3 = tone
        end
    end
end
updateHud = function()
    local w = stage.AbsoluteSize.X
    local scale = clamp(math.min(s.hudSize * 0.01, (w - 80) / 202), 0.68, 1.3)
    for _, m in pairs(H.scales) do
        m.Scale = scale
    end
    H.tag.Visible = s.watermark
    H.tagTitle.TextColor3 = accent
    H.tag.Size = px(s.clock and 202 or 149, 32)
    H.nav.Visible = s.speed or s.compass
    H.nav.Position = ud(0.5, 0, 0, w < 700 * scale and 59 or 14)
    H.nav.Size = px(144, 28)
    local y = 6
    for _, v in ipairs({ { H.hp, s.health, rgb(255, 121, 147) }, { H.armor, s.armor, accent } }) do
        local bar = v[1]
        bar.row.Position = px(0, y)
        bar.row.Visible = v[2]
        bar.tint(v[3])
        bar.fill.BackgroundColor3 = v[3]
        if v[2] then y = y + 24 end
    end
    H.gear.Visible = s.gear
    H.gear.Position = px(0, y)
    H.stats.Visible = s.health or s.armor or s.gear
    local statHeight = y + 6 + (s.gear and 42 or 0)
    local screenH = stage.AbsoluteSize.Y
    local statScale = math.max(0.65, math.min(scale, (screenH * 0.5 - 40) / statHeight))
    H.scales[H.stats].Scale = statScale
    H.stats.Size = px(174, statHeight)
    local bottom = math.min(76, screenH * 0.155, screenH * 0.5 - statHeight * statScale - 20)
    H.stats.Position = ud(0.5, 0, 1, -math.floor(math.max(8, bottom)))
    H.crosshair()
    H.syncList(scale)
    H.readings()
end
local function attach(char)
    clear(avatarLinks)
    cleanAvatar()
    cleanWaves()
    character, hum, root = char, nil, nil
    lastJump, lastLand = -2, -2
    if not char then
        updateBlade(false)
        updateHud()
        return
    end
    local function rebind(item)
        if stopped or char ~= character then return end
        if item.Name == "HumanoidRootPart" or item:IsA("Humanoid") then attach(char) end
    end
    listen(char.ChildAdded, rebind, avatarLinks)
    listen(char.ChildRemoved, rebind, avatarLinks)
    root = char:FindFirstChild("HumanoidRootPart")
    hum = char:FindFirstChildOfClass("Humanoid")
    if root and not root:IsA("BasePart") then root = nil end
    syncAvatar()
    updateBlade(false)
    updateHud()
    if not hum then return end
    listen(hum.StateChanged, function(_, state)
        if state == Enum.HumanoidStateType.Jumping and elapsed - lastJump > 0.19 then
            lastJump = elapsed
            makeWave(false)
        elseif state == Enum.HumanoidStateType.Landed and elapsed - lastLand > 0.23 then
            lastLand = elapsed
            makeWave(true)
        end
    end, avatarLinks)
    local last = hum.Health
    listen(hum.HealthChanged, function(hp)
        local loss = last - hp
        last = hp
        if not open and s.damage and loss >= 0.5 then
            H.hit.Text = "−" .. round(loss)
            H.hit.TextColor3 = rgb(255, 110, 132)
            H.hit.Visible = true
            H.hit.TextTransparency = 0
            H.hit.Position = ud(0.5, -50, 0.5, 22)
            ease(H.hit, { Position = ud(0.5, -50, 0.5, 4), TextTransparency = 1 }, 0.75)
            H.lastHit = elapsed
            if not s.motion or lite() then H.hit.TextTransparency = 0 end
        end
    end, avatarLinks)
end
listen(player.CharacterAdded, attach)
listen(player.CharacterRemoving, function(char)
    if character == char then attach(nil) end
end)
attach(player.Character)

-- Settings are declared once and materialized for the visible page only.
local topics = { "Обзор", "Камера", "Клинки", "Эффекты", "HUD", "Система" }
local pages = {
    {
        { "Быстрый доступ", 1 },
        {
            "Жидкое стекло",
            2,
            { "blur", "Размытие фона" },
            { "motion", "Анимации" },
            { "glass", "Непрозрачность", 50, 95, 5, "%" },
        },
        {
            "Палитра",
            1,
            { "linked", "Подбирать меч и небо" },
            { "rainbow", "Радужные эффекты" },
        },
    },
    {
        {
            "Ракурс",
            1,
            { "third", "Вид от 3-го лица" },
            { "zoom", "Дистанция", 4, 24, 1, "" },
            { "fov", "Свой угол обзора" },
            { "angle", "Угол обзора", 50, 105, 1, "°" },
        },
        {
            "Прицел",
            2,
            { "cross", "Показать прицел" },
            { "crossType", "Форма", { "Точка", "Крест", "Круг" } },
        },
        { "Управление", 2, { "info", "Камера", "status" } },
    },
    {
        {
            "Модель",
            1,
            { "blade", "Модель меча" },
            { "shape", "Форма", bladeNames },
            { "back", "На спине в 3-м лице" },
            { "size", "Масштаб", 65, 140, 5, "%" },
        },
        {
            "В руке",
            2,
            { "left", "Левая рука" },
            { "sway", "Покачивание" },
            { "slash", "Взмах при касании" },
        },
    },
    {
        {
            "Небо и воздух",
            1,
            { "sky", "Своё небо" },
            { "skyId", "Время", { "Закат", "Рассвет", "Сумерки", "Полночь", "Север", "Зарево" } },
            { "haze", "Дымка", 0, 70, 2, "%" },
            { "weather", "Погода", { "Ясно", "Снег", "Дождь", "Светлячки" } },
        },
        {
            "Персонаж",
            2,
            { "trail", "Шлейф" },
            { "sparks", "Искры" },
            { "gems", "Орбита кристаллов" },
            { "aura", "Подсветка" },
        },
        {
            "Прыжок",
            1,
            { "rings", "Кольца прыжка" },
            { "landing", "Волна при посадке" },
            { "radius", "Радиус", 2, 9, 1, "" },
        },
        { "Свет", 2, { "glow", "Свечение" }, { "rays", "Солнечные лучи" } },
    },
    {
        {
            "Состояние",
            1,
            { "health", "Здоровье" },
            { "armor", "Броня" },
            { "gear", "Прочность брони" },
            { "damage", "Полученный урон" },
        },
        {
            "Список модулей",
            2,
            { "list", "Показать список" },
            { "listLeft", "Слева" },
            { "listColor", "Цвет", { "Палитра", "Радуга", "Белый" } },
        },
        {
            "Интерфейс",
            1,
            { "watermark", "Логотип и FPS" },
            { "clock", "Время" },
            { "hudSize", "Размер HUD", 75, 130, 5, "%" },
        },
        { "Навигация", 2, { "compass", "Компас" }, { "speed", "Скорость" } },
    },
    {
        {
            "Производительность",
            1,
            { "adaptive", "Авто по FPS" },
            { "eco", "Экономия энергии" },
            { "shadows", "Убрать тени" },
            { "post", "Убрать постэффекты" },
        },
        { "Клиент", 2, { "reset", "Сброс настроек", "button" }, { "unload", "Выгрузить", "button" } },
        { "Нагрузка", 1, { "load", "Профиль", "status" } },
        { "Управление", 2, { "keys", "Клавиша", "status" } },
    },
}
local function initialPins()
    return { "third", "blade", "rings" }
end
local M =
    { page = 1, rows = {}, tabs = {}, cards = {}, left = 0, top = 0, pins = initialPins(), editing = false }
local mid = Enum.TextXAlignment.Center
local function stretch(o, w, h)
    o.Size = ud(1, w or 0, 1, h or 0)
    return o
end
local function scrolling(p, id)
    local o = U.box(p, id, 0, 0, 0, 0, nil, nil, nil, "ScrollingFrame")
    o.CanvasSize = px(0, 0)
    o.ScrollingDirection = Enum.ScrollingDirection.Y
    o.ScrollBarThickness = 2
    o.ScrollBarImageTransparency = 0.38
    o.ClipsDescendants = true
    return o
end
local function divider(p, x, y)
    local line = U.box(p, "Divider", x, y, 0, 1, white, 0, 0.915)
    line.Size = ud(1, -2 * x, 0, 1)
end
M.veil = stretch(U.box(stage, "Shade", 0, 0, 0, 0, rgb(7, 8, 15), nil, 0.74))
M.veil.ZIndex = 2
M.shadow = U.box(stage, "Shadow", 0, 0, 0, 0, rgb(0, 0, 4), 25, 0.78)
M.shadow.ZIndex = 3
local win = U.box(stage, "Morfoze", 0, 0, 0, 0, white, 23)
win.Active = true
win.ZIndex = 4
win.AnchorPoint = v2(0.5, 0.5)
win.Position = UDim2.fromScale(0.5, 0.5)
M.zoom = make("UIScale", win, "Scale", { Scale = 1 })
M.frameTone = U.fade(win, { black, black }, 23)
M.lip = U.edge(win, white, 0.24, 1.2)
M.light = U.fade(M.lip, { white, white, white, white }, 24, { 0.06, 0.78, 0.86, 0.29 })
M.glint = U.box(win, "Glint", 29, 0, 10, 1, white, 1, 0.25)
M.glint.Size = ud(1, -58, 0, 1)
M.reflection = U.fade(M.glint, { white, white, white, white, white }, 0, { 1, 0.05, 0.94, 0.84, 1 })
M.rail = U.box(win, "Sidebar", 0, 0, 0, 0, white, 22, 0.95)
M.railTone = U.fade(M.rail, { white, white }, 78, { 0, 0.6 })
M.tile = U.box(M.rail, "Monogram", 14, 14, 34, 34, white, 11)
M.tileTone = U.fade(M.tile, { accent, secondary }, 57)
U.edge(M.tile, white, 0.64)
U.icon(M.tile, "logo", 6, 6, 22, black)
M.brand = U.text(M.rail, "Title", "Morfoze", 58, 11, 92, 24, 17, white, true)
M.badge = U.text(M.rail, "Subtitle", "G L A S S", 59, 33, 94, 14, 10, accent, true)
M.nav = scrolling(M.rail, "Tabs")
M.nav.ScrollBarThickness = 0
M.header = U.box(win, "Header", 0, 0, 0, 58)
M.title = U.text(M.header, "Section", "", 17, 0, 152, 55, 20, snow, true)
M.fps = U.box(M.header, "Performance", 0, 13, 83, 30, white, 15, 0.92)
U.edge(M.fps, white, 0.9)
M.dot = U.box(M.fps, "State", 10, 12, 6, 6, accent, 4)
M.fpsText = U.text(M.fps, "Rate", "— FPS", 23, 0, 60, 30, 11, snow, true)
M.searchBox = U.box(M.header, "Find", 0, 10, 166, 36, black, 12, 0.48)
M.searchRim = U.edge(M.searchBox, white, 0.85)
U.icon(M.searchBox, "search", 11, 9, 18, muted)
M.search = make(
    "TextBox",
    M.searchBox,
    "Search",
    {
        Position = px(36, 0),
        Size = ud(1, -45, 1, 0),
        Text = "",
        Font = Enum.Font.GothamMedium,
        TextColor3 = white,
        TextSize = 13,
        BackgroundTransparency = 1,
        PlaceholderText = "Поиск",
        PlaceholderColor3 = muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }
)
M.close = U.button(M.header, "Minimize", 0, 6, 44, 44, function()
    M.show(false)
end)
local closeFace = U.box(M.close, "Circle", 5, 5, 34, 34, white, 17, 0.91)
U.edge(closeFace, white, 0.85)
U.icon(closeFace, "close", 7, 7, 20, snow)
M.body = scrolling(win, "Settings")
M.body.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
M.open = U.button(stage, "Open", 12, 54, 44, 44, nil, black, 15, 0.17)
M.open.ZIndex = 5
U.edge(M.open, white, 0.55)
M.openColor = U.icon(M.open, "logo", 9, 9, 26, accent)
M.done = U.button(M.header, "Done", 0, 6, 82, 44, function()
    M.editing = false
    M.body.CanvasPosition = v2(0, 0)
    renderPage()
end)
M.done.Position = ud(1, -90, 0, 6)
M.doneText = U.text(M.done, "Label", "Готово", 0, 0, 82, 44, 14, accent, true, mid)
local function selectPage(i)
    M.editing = false
    M.confirm = nil
    M.page = i
    M.body.CanvasPosition = v2(0, 0)
    M.search:ReleaseFocus()
    if M.search.Text ~= "" then
        M.search.Text = ""
    else
        renderPage()
    end
end
for i, title in ipairs(topics) do
    local b = U.button(M.nav, "Tab" .. i, 0, 0, 1, 44, function()
        selectPage(i)
    end, white, 13, 1)
    local tone = U.fade(b, { accent, secondary }, 35, { 0, 0.56 })
    local edge = U.edge(b, accent, 0.72)
    local stripe = U.box(b, "Stripe", 0, 11, 3, 20, accent, 2)
    local recolor = U.icon(b, i, 12, 11, 20, muted)
    local label = U.text(b, "Label", title, 43, 0, 116, 42, 14, muted, true)
    M.tabs[i] = { button = b, paint = recolor, title = label, stripe = stripe, edge = edge, fill = tone }
end
local function lower(txt)
    return string
        .lower(txt)
        :gsub("[\208][\144-\175]", function(pair)
            local code = string.byte(pair, 2)
            if code < 160 then return string.char(208, code + 32) end
            return string.char(209, code - 32)
        end)
        :gsub("Ё", "ё")
end
local function query()
    return (lower(M.search.Text):match("^%s*(.-)%s*$"))
end
-- One searchable definition per setting. The start page refers to the same
-- descriptors by key so a pinned control never diverges from its original.
local optionsByKey = {}
do
    local aliases = {
        armor = "armorhud armor hud",
        list = "arraylist",
        third = "камера thirdperson f5",
        rings = "jump circles jumpcircles",
        sky = "customsky",
        blade = "viewmodel sword меч клинок",
        shape = "sword меч",
        eco = "optimizer fps",
        damage = "damagetext",
        slash = "swinganimation",
    }
    for i, page in ipairs(pages) do
        for _, card in ipairs(page) do
            for j = 3, #card do
                local option = card[j]
                local key = option[1]
                option.words =
                    lower(table.concat({ topics[i], card[1], key, option[2], aliases[key] or "" }, " "))
                optionsByKey[key] = option
            end
        end
    end
end
local function pinIndex(key)
    for i, v in ipairs(M.pins) do
        if v == key then return i end
    end
end
local function editPins()
    M.editing = true
    M.warning = nil
    M.body.CanvasPosition = v2(0, 0)
    renderPage()
end
local function togglePin(key)
    local idx = pinIndex(key)
    M.warning = nil
    if idx then
        table.remove(M.pins, idx)
    elseif #M.pins < 3 then
        table.insert(M.pins, key)
    else
        M.warning = elapsed + 1.6
    end
    refresh()
end
local function entries()
    local q = query()
    if q == "" and not M.editing then
        local page = pages[M.page]
        if M.page == 1 then
            local quick = page[1]
            for i = 1, 3 do
                quick[i + 2] = optionsByKey[M.pins[i]]
            end
        end
        return page
    end
    local results = {}
    for i, page in ipairs(pages) do
        for index, card in ipairs(page) do
            if i ~= 1 or index ~= 1 then
                local group = { card[1], #results % 2 + 1 }
                for j = 3, #card do
                    local option = card[j]
                    if (M.editing and not option[3]) or (not M.editing and option.words:find(q, 1, true)) then
                        table.insert(group, option)
                    end
                end
                if #group > 2 then table.insert(results, group) end
            end
        end
    end
    return results
end
local function energy()
    syncLight()
    syncAvatar()
    if lite() then cleanWaves() end
end
local function change(key, value)
    if s[key] == value then return end
    s[key] = value
    local colorChange = key == "theme"
    if colorChange then
        palette()
        if s.linked then
            s.shape = value
            s.skyId = value
        end
    end
    if key == "shape" or key == "skyId" then s.linked = false end
    if key == "linked" and value then
        s.shape = s.theme
        s.skyId = s.theme
    end
    if key == "left" then
        lastPose = nil
        carry()
    end
    if key == "third" or key == "zoom" or key == "fov" or key == "angle" then applyCam() end
    if key == "sky" or key == "skyId" or key == "haze" or key == "linked" or (s.linked and colorChange) then
        syncSky()
    end
    if key == "post" then syncPost() end
    if key == "eco" or key == "adaptive" then energy() end
    if
        colorChange
        or key == "weather"
        or key == "rainbow"
        or key == "trail"
        or key == "gems"
        or key == "sparks"
        or key == "aura"
    then
        syncAvatar()
    end
    if key == "rings" or key == "rainbow" or colorChange then cleanWaves() end
    if key == "damage" then H.hit.Visible = false end
    if key == "shadows" or key == "rays" or key == "glow" or key == "blur" or key == "post" then
        syncLight()
    end
    local refit = colorChange or key == "shape" or key == "linked"
    if
        refit
        or key == "left"
        or key == "size"
        or key == "third"
        or key == "back"
        or key == "blade"
        or key == "gear"
        or key == "armor"
        or key == "health"
        or key == "hudSize"
    then
        updateBlade(refit)
    end
    if key ~= "glass" and key ~= "haze" and key ~= "angle" and key ~= "zoom" and key ~= "radius" then
        updateHud()
    end
    if colorChange or key == "linked" then
        renderPage()
    else
        refresh()
    end
end
local function action(key)
    if M.confirm ~= key or elapsed > (M.untilTime or 0) then
        M.confirm, M.untilTime = key, elapsed + 3
        refresh()
        return
    end
    M.confirm = nil
    if key == "unload" then
        unload()
        return
    end
    reset()
    M.left, M.top = 0, 0
    M.open.Position = px(10, 7)
    M.pins = initialPins()
    slow = false
    applyCam()
    syncPost()
    syncSky()
    cleanWaves()
    energy()
    updateBlade(true)
    updateHud()
    selectPage(1)
end
local function row(card, opt, w, y)
    local key, label, kind = opt[1], opt[2], opt[3]
    local h = type(kind) == "number" and (M.tight and 53 or 59) or (M.tight and 39 or 43)
    local box = U.box(card, key, 0, y, w, h)
    if y > 38 then divider(box, 13, 0) end
    local title = U.text(box, "Caption", label, 14, 0, w - 73, h, w < 248 and 12 or 13, snow)
    title.TextWrapped = true
    title.TextTruncate = Enum.TextTruncate.None
    local draw
    if M.editing then
        local pin = U.button(box, "Pin", 0, 0, w, h, function()
            togglePin(key)
        end)
        local disk = U.box(pin, "Slot", w - 40, math.floor((h - 24) / 2), 24, 24, white, 12, 0.9)
        local rim = U.edge(disk, white, 0.78)
        local index = U.text(disk, "Number", "", 0, 0, 24, 24, 14, black, true, mid)
        draw = function()
            local order = pinIndex(key)
            rim.Color = order and accent or white
            index.Text = order and tostring(order) or "+"
            index.TextColor3 = order and black or muted
            disk.BackgroundTransparency = order and 0 or 0.93
            disk.BackgroundColor3 = order and accent or white
        end
    elseif not kind then
        local toggle = U.button(box, "Toggle", 0, 0, w, h, function()
            change(key, not s[key])
        end)
        local track = U.box(toggle, "Track", w - 54, math.floor((h - 22) * 0.5), 40, 22, white, 11)
        U.edge(track, white, 0.83)
        local knob = U.box(track, "Thumb", 3, 3, 16, 16, snow, 9)
        U.edge(knob, black, 0.86)
        local last
        draw = function()
            local on = s[key]
            if last == on then return end
            local xy = px(on and 21 or 3, 3)
            if last == nil then
                knob.Position = xy
            else
                ease(knob, { Position = xy })
            end
            last = on
            track.BackgroundColor3 = on and accent or rgb(97, 100, 111)
            track.BackgroundTransparency = on and 0 or 0.42
            knob.BackgroundColor3 = on and black or rgb(207, 209, 219)
        end
    elseif type(kind) == "number" then
        local min, max, step = kind, opt[4], opt[5]
        title.Size = px(w - 84, 31)
        local number =
            U.text(box, "Value", "", w - 78, 0, 64, 31, 13, accent, true, Enum.TextXAlignment.Right)
        local area = U.button(box, "Adjust", 6, h - 35, w - 12, 35)
        local base = U.box(area, "Track", 11, 15, w - 34, 5, white, 3, 0.82)
        local fill = U.box(base, "Fill", 0, 0, 1, 5, white, 3)
        U.fade(fill, { secondary, accent }, 0)
        local dot = U.box(base, "Knob", 0, -5, 15, 15, white, 8)
        U.edge(dot, accent, 0.66, 3)
        area.InputBegan:Connect(function(input)
            local it = input.UserInputType
            if M.drag or (it ~= Enum.UserInputType.MouseButton1 and it ~= Enum.UserInputType.Touch) then
                return
            end
            local function slide(x)
                local k = clamp((x - base.AbsolutePosition.X) / math.max(1, base.AbsoluteSize.X), 0, 1)
                change(key, clamp(min + round(k * (max - min) / step) * step, min, max))
            end
            M.drag = { input = input, slide = slide }
            M.body.ScrollingEnabled = false
            slide(input.Position.X)
        end)
        draw = function()
            local range = (s[key] - min) / (max - min)
            number.Text = s[key] .. opt[6]
            fill.Size = ud(range, 0, 1, 0)
            dot.Position = ud(range, -7, 0, -5)
        end
    elseif type(kind) == "table" then
        local ww = clamp(math.floor(w * 0.5), 119, 152)
        title.Size = px(w - ww - 24, h)
        local field = U.box(box, "Picker", w - ww - 10, math.floor((h - 33) / 2), ww, 33, white, 11, 0.935)
        U.edge(field, white, 0.89)
        local result = U.text(field, "Choice", "", 23, 0, ww - 46, 33, ww < 134 and 11 or 12, snow, true, mid)
        local function nextOption(dx)
            change(key, (s[key] - 1 + dx) % #kind + 1)
        end
        local prev = U.button(field, "Back", -6, -5, 39, 43, function()
            nextOption(-1)
        end)
        local nextB = U.button(field, "Forward", 33, -5, ww - 27, 43, function()
            nextOption(1)
        end)
        U.icon(prev, "prev", 11, 13, 17, accent)
        U.icon(nextB, "next", ww - 63, 13, 17, accent)
        draw = function()
            result.Text = kind[s[key]]
        end
    elseif kind == "button" then
        local b = U.button(box, "Run", 0, 0, w, h, function()
            action(key)
        end)
        U.icon(b, "next", w - 33, 12, 19, muted)
        title.Size = px(w - 50, h)
        draw = function()
            title.Text = key == M.confirm and "Нажми ещё раз" or label
            title.TextColor3 = key == "unload" and rgb(255, 148, 151) or accent
        end
    else
        local result =
            U.text(box, "Info", "", w - 137, 0, 123, h, 12, accent, true, Enum.TextXAlignment.Right)
        title.Size = px(w - 146, h)
        draw = function()
            result.Text = key == "keys" and "Right Shift"
                or key == "load" and (lite() and "Экономный" or "Обычный")
                or (scripted() and "Ведёт игра" or "Стандартная")
        end
    end
    table.insert(M.rows, draw)
    return h
end
-- All six choices share one static camera. Selecting a blade just moves the
-- highlight. There is no render loop or per-tile camera for the collection.
local function bladeGallery(w)
    local columns = w >= 440 and 6 or 3
    local rows = #bladeNames / columns
    local gap = 7
    local cellWidth = math.floor((w - gap * (columns - 1)) / columns)
    local cellHeight = M.tight and 82 or clamp(cellWidth + 10, 92, 118)
    local collectionHeight = rows * cellHeight + (rows - 1) * gap
    local panel = U.box(M.body, "Armory", M.gap, M.gap, w, collectionHeight)
    local frame = viewport(panel, "Collection", w, collectionHeight, 5)
    frame.box.Active = false
    -- Convert the pixel grid to world units at the plane of the blades.
    local pixelsPerUnit = math.min(cellWidth - 16, cellHeight - 30) / 6.7
    local distance = collectionHeight / (2 * pixelsPerUnit * math.tan(rad(frame.lens.FieldOfView / 2)))
    frame.lens.CFrame = cf(0, 0, distance)
    for i, name in ipairs(bladeNames) do
        local x = (i - 1) % columns * (cellWidth + gap)
        local y = math.floor((i - 1) / columns) * (cellHeight + gap)
        local cx = x + cellWidth / 2
        local cy = y + (cellHeight - 23) / 2
        local origin = cf((cx - w / 2) / pixelsPerUnit, (collectionHeight / 2 - cy) / pixelsPerUnit, 0)
        model(frame.box, 1, i, origin * rot(0, 0, -rad(47)))
        local card = U.button(panel, "Blade" .. i, x, y, cellWidth, cellHeight, function()
            change("shape", i)
        end, white, 14, 0.91)
        card.ZIndex = 2
        local edge = U.edge(card, white, 0.84)
        U.fade(card, { white, white, white }, 49, { 0.04, 0.81, 0.21 })
        local title = U.text(
            card,
            "NameLabel",
            name,
            0,
            cellHeight - 25,
            cellWidth,
            21,
            cellWidth < 80 and 11 or 13,
            snow,
            true,
            mid
        )
        local selection = U.box(card, "ActiveMark", 9, 9, 6, 6, accent, 4)
        U.edge(selection, accent, 0.7, 2)
        table.insert(M.rows, function()
            local active = i == s.shape
            edge.Color = active and accent or white
            edge.Transparency = active and 0.11 or 0.84
            title.TextColor3 = active and accent or snow
            selection.Visible = active
            card.BackgroundColor3 = active and accent or white
            card.BackgroundTransparency = active and 0.73 or 0.91
        end)
    end
    return collectionHeight
end
local function hero(w, h)
    local compact = w < 372
    local b = U.box(M.body, "Palette", M.gap, M.gap, w, h, white, 18, 0.045)
    local shade = rgb(19, 20, 31)
    U.fade(
        b,
        { shade, shade:Lerp(secondary, 0.12), shade:Lerp(secondary, 0.49), shade:Lerp(accent, 0.68) },
        16
    )
    local rim = U.edge(b, white, 0.25)
    U.fade(rim, { white, accent, white }, 28, { 0.27, 0.68, 0.02 })
    local x = math.floor(w * (compact and 0.765 or 0.73))
    local space = math.min(w - x - 5, x - (compact and 97 or 190))
    -- Concentric lens rings, star field and two fine light streaks.
    local d = math.max(40, math.min(h - (compact and 55 or 12), space * 2 - 3))
    for i = 1, 3 do
        local size = math.floor(d * (1.24 - 0.23 * i))
        local circle = U.box(
            b,
            "Orbit",
            x,
            math.floor((h - (compact and 49 or 0)) * 0.5),
            size,
            size,
            accent,
            100,
            0.957
        )
        circle.AnchorPoint = v2(0.5, 0.5)
        local e = U.edge(circle, white, 0.43, 1)
        U.fade(e, { accent, white, accent }, i * 48, { 0.91, 0.08, 0.85 })
    end
    local starCount = compact and 8 or 19
    for i = 1, starCount do
        local leftEdge = compact and 111 or math.floor(w * 0.4)
        local rightEdge = w - 16
        local xx = leftEdge + ((37 * i * i + 97 * i) % (rightEdge - leftEdge))
        local yy = 10 + (i * 23 + 8 * i * i) % (h - 22)
        local k = i % 5 == 1 and 3 or 1
        U.box(b, "Spark", xx, yy, k, k, white, 1, 0.17 + (i % 4) * 0.13)
        if k == 3 then
            U.line(b, xx - 3, yy + 1, xx + 5, yy + 1, 1, white, 0.3)
            U.line(b, xx + 1, yy - 3, xx + 1, yy + 5, 1, white, 0.3)
        end
    end
    if not compact then
        for i = 1, 2 do
            local f =
                U.line(b, x - space + 12, h * 0.72 + i * 6, x + space - 8, h * 0.19 + i * 6, 1, accent, 0.27)
            U.fade(f, { accent, white, accent }, 0, { 1, 0.04, 1 })
        end
    end
    local lightBand = U.box(b, "Specular", 2, 1, w - 4, math.min(36, math.floor(h * 0.35)), white, 17, 0.86)
    U.fade(lightBand, { white, white, white }, 90, { 0, 0.84, 1 })
    local pw = compact and math.min(h, space * 2) or math.min(h * 2, space * 2 + 8)
    preview = viewBlade(b, "Showcase", pw, compact and h - 49 or h)
    preview.tall = compact or pw < h * 1.43
    preview.box.Position = px(x - math.floor(pw / 2), 0)
    pose(elapsed)
    local top = h < 108 and 2 or h <= 114 and 6 or 11
    local caption = "ПАЛИТРА"
    if not M.tight then U.text(b, "Kicker", caption, 17, top, 145, 19, 10, accent, true) end
    local nameY = M.tight and math.floor((h - 63) * 0.5) or top + 18
    U.text(
        b,
        "Name",
        themes[s.theme][1],
        16,
        nameY,
        compact and 132 or 200,
        32,
        M.tight and 17 or compact and 21 or 26,
        white,
        true
    )
    local step = clamp(math.floor((w - 16) / 6), 25, 40)
    for i, t in ipairs(themes) do
        local pick = U.button(
            b,
            "Theme" .. i,
            9 + (i - 1) * step,
            M.tight and math.floor(h * 0.5) - 8 or h - 46,
            step,
            43,
            function()
                change("theme", i)
            end
        )
        local tile = U.box(pick, "Core", math.floor(step / 2) - 10, 11, 20, 20, white, 10)
        U.fade(tile, { t[2], t[3] }, 51)
        U.edge(tile, white, 0.61)
        if s.theme == i then
            U.edge(U.box(pick, "Selected", math.floor(step / 2) - 14, 7, 28, 28, nil, 15), white, 0.02, 1.7)
            U.line(tile, 5, 10, 9, 14, 2, black)
            U.line(tile, 9, 14, 15, 7, 2, black)
        end
    end
    U.button(b, "ChooseBlade", preview.box.Position.X.Offset, 0, pw, preview.box.Size.Y.Offset, function()
        selectPage(3)
    end)
    if w > 448 then
        local nextBlade = U.button(b, "Blade", w - 49, math.floor(h / 2) - 21, 42, 42, function()
            selectPage(3)
        end)
        U.edge(U.box(nextBlade, "Bubble", 5, 5, 32, 32, black, 16, 0.73), white, 0.65)
        U.icon(nextBlade, "next", 11, 11, 20, white)
    end
end
refresh = function()
    if stopped then return end
    local search = query() ~= ""
    M.title.Text = search and "Поиск" or M.slim and M.page == 1 and "Morfoze" or topics[M.page]
    M.done.Visible = M.editing
    M.doneText.TextColor3 = accent
    M.close.Visible = not M.editing
    M.searchBox.Visible = not M.editing
    M.fps.Visible = not M.editing and M.width >= 490
    if M.editing then
        M.title.Visible = true
        M.title.TextSize = M.width < 340 and 14 or 17
        M.title.Size = px(M.width - 106, 55)
        M.title.Text = M.warning and (M.width < 245 and "Лимит" or "Сними отметку")
            or (M.width < 220 and "" or "Выбрано  ") .. #M.pins .. " / 3"
    else
        M.title.Visible = M.width >= 338 or (not M.focused and M.search.Text == "")
        M.title.TextSize = M.width < 400 and 16 or 20
        M.title.Size = px(152, 55)
    end
    M.dot.BackgroundColor3 = lite() and rgb(121, 248, 179) or accent
    win.BackgroundTransparency = 1 - s.glass / 100
    local retint = M.lastAccent ~= accent
    if retint then
        M.lastAccent = accent
        M.tileTone.Color = sequence({ accent, secondary })
        M.badge.TextColor3 = accent
        M.openColor(accent)
        M.frameTone.Color =
            sequence({ black:Lerp(secondary, 0.145), rgb(17, 18, 24), rgb(16, 18, 25), black:Lerp(
                accent,
                0.11
            ) })
        M.railTone.Color = sequence({ accent, white })
        M.body.ScrollBarImageColor3 = accent
    end
    M.searchRim.Color = M.focused and accent or white
    M.searchRim.Transparency = M.focused and 0.34 or 0.85
    for i, t in ipairs(M.tabs) do
        local active = i == M.page and not search
        t.title.TextColor3 = active and accent or muted
        t.button.BackgroundTransparency = active and 0.81 or 1
        t.edge.Transparency = active and 0.71 or 1
        t.edge.Color = accent
        if retint then t.fill.Color = sequence({ accent, secondary }) end
        t.stripe.Visible = active
        t.stripe.BackgroundColor3 = accent
        t.paint(active and accent or muted)
    end
    for _, paintRow in ipairs(M.rows) do
        paintRow()
    end
end
local function stopDrag()
    M.drag = nil
    M.body.ScrollingEnabled = true
end
renderPage = function()
    if stopped or not M.width then return end
    stopDrag()
    local oldY = M.body.CanvasPosition.Y
    M.body:ClearAllChildren()
    preview = nil
    M.rows, M.cards = {}, {}
    local gap, width = M.gap, M.width
    local inner = width - 2 * gap
    local wide = inner >= 442
    M.tight = wide and M.height < 364
    local cw = wide and math.floor((inner - gap) * 0.5) or inner
    local start = gap
    local gallery = M.page == 3 and query() == ""
    if gallery then
        start = gap * 2 + bladeGallery(inner)
    elseif M.page == 1 and not M.editing and query() == "" then
        local hh = inner < 372 and 158
            or (M.tight and clamp(M.height - 246, 60, 94) or clamp(M.height - 275, 99, 128))
        hero(inner, hh)
        start = gap * 2 + hh
    end
    local y = { start, start }
    local data = entries()
    if #data == 0 then
        U.text(M.body, "Empty", "Ничего не найдено", gap, 22, inner, 44, 15, muted, true, mid)
    end
    for index, group in ipairs(data) do
        local col = wide and group[2] or 1
        local card =
            U.box(M.body, "Card" .. index, gap + (col - 1) * (cw + gap), y[col], cw, 10, white, 16, 0.85)
        local rim = U.edge(card, white, 0.73)
        U.fade(rim, { white, white, white }, 34, { 0.15, 0.67, 0.64 })
        U.fade(
            card,
            { white, rgb(197, 209, 246), white, rgb(202, 209, 234), white },
            61,
            { 0.14, 0.63, 0.56, 0.71, 0.53 }
        )
        local lip = U.box(card, "Gloss", 14, 0, cw - 28, 1, white, 1, 0.5)
        U.fade(lip, { white, white, white }, 0, { 0.98, 0.12, 1 })
        U.box(card, "Accent", 14, 16, 5, 5, accent, 4)
        U.text(card, "Title", group[1], 26, 1, cw - 30, 34, cw < 253 and 12 or 13, accent, true)
        local height = 36
        if group == pages[1][1] then
            local edit = U.button(card, "Edit", 0, 0, cw, 36, editPins)
            U.icon(edit, "edit", cw - 34, 9, 17, muted)
            if #M.pins == 0 then
                local choose = U.button(card, "Choose", 0, 36, cw, 43, editPins)
                U.text(choose, "Prompt", "Выбрать функции", 14, 0, cw - 28, 43, 13, snow)
                height = 79
            end
        end
        for j = 3, #group do
            if not (gallery and group[j][1] == "shape") then
                height = height + row(card, group[j], cw, height)
            end
        end
        height = height + 4
        card.Size = px(cw, height)
        table.insert(M.cards, card)
        y[col] = y[col] + height + gap
    end
    local total = math.max(y[1], y[2])
    M.body.CanvasSize = px(0, total)
    M.body.CanvasPosition = v2(0, clamp(oldY, 0, math.max(0, total - (M.height - 61))))
    refresh()
end
local function positionOpen()
    local size = stage.AbsoluteSize
    M.open.Position = px(round((size.X - 64) * M.left) + 10, round((size.Y - 58) * M.top) + 7)
end
function M.fitSearch()
    local width = M.width
    local short = width < 338
    local tiny = short and not M.focused and M.search.Text == ""
    local reserve = short and 56 or width < 490 and 185 or 305
    local searchWidth = tiny and 40 or clamp(width - reserve, 97, 192)
    M.searchBox.Size = px(searchWidth, 36)
    M.searchBox.Position = px(width - searchWidth - 53, 10)
    M.search.Position = px(tiny and 0 or 35, 0)
    M.search.Size = ud(1, tiny and 0 or -40, 1, 0)
    M.search.PlaceholderText = tiny and "" or "Поиск"
    M.title.Position = px(M.gap + 1, 0)
    M.fps.Position = px(width - searchWidth - 146, 13)
end
layout = function()
    if stopped then return end
    local size = stage.AbsoluteSize
    local sw, sh = math.max(260, size.X), math.max(180, size.Y)
    local ww = math.min(928, sw - (sw < 500 and 14 or 26))
    local hh = math.min(sh > sw and 728 or 632, sh - (sh < 435 and 16 or 30))
    local slim = ww < 548 or (hh < 435 and ww < 684)
    local left = slim and 57 or ww < 735 and 145 or 158
    local width = ww - left
    M.slim = slim
    M.width, M.height = width, hh
    M.gap = width < 520 and 10 or hh < 360 and 11 or 14
    win.Size = px(ww, hh)
    M.shadow.Size = px(ww + 6, hh + 4)
    M.shadow.Position = ud(0.5, -math.floor(ww / 2) - 3, 0.5, -math.floor(hh / 2) + 3)
    M.rail.Size = px(left, hh)
    M.brand.Visible = not slim
    M.badge.Visible = not slim
    M.tile.Position = px(slim and 11 or 14, 12)
    M.nav.Position = px(0, 58)
    M.nav.Size = px(left, hh - 64)
    local step = clamp(math.floor((hh - 64) / 6), 40, 53)
    M.nav.CanvasSize = px(0, 6 * step)
    for i, t in ipairs(M.tabs) do
        t.button.Position = px(slim and 7 or 10, (i - 1) * step)
        t.button.Size = px(left - (slim and 14 or 20), math.min(41, step - 1))
        t.title.Visible = not slim
        t.title.Size = px(left - 62, 41)
        t.title.TextSize = left < 155 and 13 or 14
        t.button.Icon.Position = px(slim and 11 or 12, 10)
    end
    M.header.Position = px(left, 0)
    M.header.Size = px(width, 55)
    M.body.Position = px(left, 55)
    M.body.Size = px(width, hh - 61)
    M.close.Position = px(width - 50, 6)
    M.fitSearch()
    positionOpen()
    updateBlade(false)
    updateHud()
    renderPage()
end
function M.show(value)
    open = value
    hud.Visible = not open
    win.Visible = open
    M.open.Visible = not open
    M.shadow.Visible = open
    M.veil.Visible = open
    M.confirm = nil
    stopDrag()
    syncLight()
    if open then
        M.zoom.Scale = 0.966
        ease(M.zoom, { Scale = 1 }, 0.22)
        refresh()
    else
        M.search:ReleaseFocus()
        H.hit.Visible = false
        H.readings()
        H.syncList(H.scales[H.list].Scale)
    end
    pose(elapsed)
end
local function relevant(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end
listen(M.open.InputBegan, function(input)
    if not relevant(input) or M.drag then return end
    M.drag = { input = input, from = input.Position, initial = M.open.AbsolutePosition }
end)
listen(Input.InputChanged, function(input)
    local d = M.drag
    if
        not d
        or not (
            input == d.input
            or (
                d.input.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement
            )
        )
    then
        return
    end
    if d.slide then
        d.slide(input.Position.X)
        return
    end
    local dx, dy = input.Position.X - d.from.X, input.Position.Y - d.from.Y
    if math.abs(dx) + math.abs(dy) < 7 and not d.moved then return end
    d.moved = true
    local size = stage.AbsoluteSize
    M.left = clamp((d.initial.X + dx - stage.AbsolutePosition.X - 10) / math.max(1, size.X - 64), 0, 1)
    M.top = clamp((d.initial.Y + dy - stage.AbsolutePosition.Y - 7) / math.max(1, size.Y - 58), 0, 1)
    positionOpen()
end)
listen(Input.InputEnded, function(input)
    local d = M.drag
    if d and d.input == input then
        stopDrag()
        if not d.slide and not d.moved and not open then M.show(true) end
    end
end)
listen(Input.InputBegan, function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift and not Input:GetFocusedTextBox() then
        M.show(not open)
    elseif not open and relevant(input) and s.blade and s.slash then
        lastSlash = elapsed
    end
end)
listen(Input.WindowFocusReleased, stopDrag)
listen(M.search.Focused, function()
    M.focused = true
    M.fitSearch()
    refresh()
end)
listen(M.search.FocusLost, function()
    M.focused = false
    M.fitSearch()
    refresh()
end)
listen(M.search:GetPropertyChangedSignal("Text"), function()
    M.fitSearch()
    M.body.CanvasPosition = v2(0, 0)
    renderPage()
end)
listen(stage:GetPropertyChangedSignal("AbsoluteSize"), layout)
-- Slow and fast thresholds are separated so a single long frame cannot flap quality.
local interval, frames, bad, good, visualTick, readTick = 0, 0, 0, 0, 0, 0
local function measure(dt)
    frames = frames + 1
    interval = interval + dt
    if interval < 0.5 then return end
    fps = frames / interval
    bad = fps < 31 and bad + interval or 0
    good = fps >= 44 and good + interval or 0
    frames, interval = 0, 0
    local prior = lite()
    if bad >= 2 then
        slow = true
    elseif good >= 4 then
        slow = false
    end
    if prior ~= lite() then
        energy()
        H.syncList(H.scales[H.list].Scale)
        refresh()
    end
    if open then setText(M.fpsText, round(fps) .. " FPS") end
end
local function tickView(dt)
    if stopped or dt <= 0 then return end
    elapsed = elapsed + dt
    measure(dt)
    visualTick = visualTick + dt
    readTick = readTick + dt
    if M.warning and elapsed > M.warning then
        M.warning = nil
        refresh()
    end
    if M.confirm and elapsed > M.untilTime then
        M.confirm = nil
        refresh()
    end
    if H.hit.Visible and H.lastHit and elapsed - H.lastHit > 1 then H.hit.Visible = false end
    if readTick >= (lite() and 0.34 or 0.15) then
        if not open then H.readings() end
        readTick = 0
    end
    local period = lite() and 1 / 24 or 1 / 60
    if visualTick < period - 0.0005 then return end
    visualTick = clamp(visualTick - period, 0, period * 0.95)
    if #circles > 0 then stepWaves() end
    if root and root.Parent then
        carry()
        if weather then weather.CFrame = cf(root.Position + v3(0, s.weather == 4 and 0 or 12, 0)) end
        for i, g in ipairs(gems) do
            local a = i * math.pi * 2 / #gems + elapsed * 1.6
            g.CFrame = cf(root.Position + v3(sin(a) * 1.45, 2.4 + sin(a * 2) * 0.19, math.cos(a) * 1.45))
                * rot(0.32, a, 0.78)
        end
    end
    if open and s.motion and not lite() then
        M.light.Rotation = 42 + sin(elapsed * 0.54) * 25
        M.reflection.Offset = v2(0.28 + sin(elapsed * 0.76) * 0.31, 0)
    end
    if
        (open and preview and s.motion and not lite())
        or (not open and bladeView and (s.sway or (s.slash and elapsed - lastSlash < 0.5)))
    then
        pose(elapsed)
    end
end
unload = function(fromDestroy)
    if stopped then return end
    stopped = true
    clear(links)
    clear(avatarLinks)
    clear(cameraLinks)
    cleanAvatar()
    cleanWaves()
    endZoom()
    resetFov()
    resetPost()
    resetSky()
    resetShadow()
    for o in pairs(own) do
        discard(o)
    end
    discard(fxFolder)
    if not fromDestroy then discard(screen) end
end
listen(quit.Event, function()
    unload()
end)
listen(screen.Destroying, function()
    unload(true)
end)
if script and script:IsA("LocalScript") then listen(script.Destroying, function()
    unload()
end) end
layout()
M.show(true)
listen(Run.RenderStepped, tickView)
