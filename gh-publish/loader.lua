-- Apex Hub loader: 24h key gate + obfuscated payload fetch/decode/run
local URL = "https://raw.githubusercontent.com/Lukkyium10/apex-hub-roblox/main/gh-publish/payload.dat"
local GATE_URL = "https://link-target.net/11148338/FuzBUtdqTtWO"
local N = 126
local KEY = "apex-0f9c-k3y"
local SALT = "apex-hub-gate-2026"
local LICENSE_FILE = "apex_hub_license.txt"
local DAY = 86400
local TZ = 3 * 3600

local wait = (task and task.wait) or wait

local function fetch(u)
    local ok, body = pcall(function()
        if type(game) == "table" and type(game.HttpGet) == "function" then
            return game:HttpGet(u)
        end
        return game:HttpGetAsync(u)
    end)
    if not ok or type(body) ~= "string" or #body == 0 then
        error("fetch failed: " .. tostring(body))
    end
    return body
end

local function b64dec(s)
    local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local out = {}
    local n = #s
    local i = 1
    local acc, bits = 0, 0
    while i <= n do
        local c = s:sub(i, i)
        if c == "=" then break end
        local v = b:find(c, 1, true)
        if v then
            acc = acc * 64 + (v - 1)
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                local div = 2 ^ bits
                out[#out + 1] = string.char(math.floor(acc / div) % 256)
                acc = acc % div
            end
        end
        i = i + 1
    end
    return table.concat(out)
end

local function xorstr(s, k)
    local o = {}
    local kl = #k
    for i = 1, #s do
        local a = s:byte(i)
        local b = k:byte(((i - 1) % kl) + 1)
        o[i] = string.char(bit32.bxor(a, b))
    end
    return table.concat(o)
end

local function hash32(s)
    local h = 5381
    for i = 1, #s do
        h = (h * 33 + s:byte(i)) % 4294967296
    end
    return h
end

local B36 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local function to36(n)
    local out = ""
    repeat
        local d = n % 36
        out = B36:sub(d + 1, d + 1) .. out
        n = math.floor(n / 36)
    until n <= 0
    return out
end

local function currentKey()
    local day = math.floor((os.time() + TZ) / DAY)
    local s = to36(hash32(tostring(day) .. ":" .. SALT))
    while #s < 6 do
        s = "0" .. s
    end
    return "APEX-" .. s:sub(#s - 5)
end

local function licenseValid()
    if type(readfile) ~= "function" then
        return false
    end
    local ok, data = pcall(readfile, LICENSE_FILE)
    if not ok or type(data) ~= "string" then
        return false
    end
    local exp = tonumber(data:match("%d+"))
    return exp ~= nil and exp > os.time()
end

local function saveLicense(exp)
    if type(writefile) == "function" then
        pcall(writefile, LICENSE_FILE, tostring(exp))
    end
end

local function runGate()
    local plr = game:GetService("Players").LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "ApexHubGate"
    gui.ResetOnSpawn = false
    if type(syn) == "table" and syn.protect_gui then
        pcall(syn.protect_gui, gui)
    end
    local parent = plr:WaitForChild("PlayerGui")
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then
            parent = hui
        end
    end

    local frame = Instance.new("Frame")
    frame.Name = "Gate"
    frame.Size = UDim2.new(0, 440, 0, 236)
    frame.Position = UDim2.new(0.5, -220, 0.5, -118)
    frame.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.new(0, 16, 0, 10)
    title.Size = UDim2.new(1, -32, 0, 26)
    title.Font = Enum.Font.GothamBold
    title.Text = "Apex Hub - Key Required"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 17
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local body = Instance.new("TextLabel")
    body.BackgroundTransparency = 1
    body.Position = UDim2.new(0, 16, 0, 40)
    body.Size = UDim2.new(1, -32, 0, 42)
    body.Font = Enum.Font.Gotham
    body.Text = "Open the Linkvertise link, finish the ad, copy today's key and paste it below. Activation lasts 24 hours, then a new key is required."
    body.TextColor3 = Color3.fromRGB(200, 200, 212)
    body.TextSize = 13
    body.TextWrapped = true
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.Parent = frame

    local linkBox = Instance.new("TextBox")
    linkBox.Position = UDim2.new(0, 16, 0, 88)
    linkBox.Size = UDim2.new(1, -120, 0, 34)
    linkBox.BackgroundColor3 = Color3.fromRGB(32, 32, 46)
    linkBox.BorderSizePixel = 0
    linkBox.Font = Enum.Font.Gotham
    linkBox.Text = GATE_URL
    linkBox.TextEditable = false
    linkBox.ClearTextOnFocus = false
    linkBox.TextColor3 = Color3.fromRGB(120, 200, 255)
    linkBox.TextSize = 12
    linkBox.Parent = frame
    local linkCorner = Instance.new("UICorner")
    linkCorner.CornerRadius = UDim.new(0, 8)
    linkCorner.Parent = linkBox

    local copyBtn = Instance.new("TextButton")
    copyBtn.Position = UDim2.new(1, -96, 0, 88)
    copyBtn.Size = UDim2.new(0, 80, 0, 34)
    copyBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 96)
    copyBtn.BorderSizePixel = 0
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.Text = "Copy Link"
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.TextSize = 12
    copyBtn.Parent = frame
    local copyCorner = Instance.new("UICorner")
    copyCorner.CornerRadius = UDim.new(0, 8)
    copyCorner.Parent = copyBtn

    local keyBox = Instance.new("TextBox")
    keyBox.Position = UDim2.new(0, 16, 0, 132)
    keyBox.Size = UDim2.new(1, -120, 0, 36)
    keyBox.BackgroundColor3 = Color3.fromRGB(32, 32, 46)
    keyBox.BorderSizePixel = 0
    keyBox.Font = Enum.Font.Gotham
    keyBox.PlaceholderText = "APEX-XXXXXX"
    keyBox.Text = ""
    keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyBox.TextSize = 14
    keyBox.Parent = frame
    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 8)
    keyCorner.Parent = keyBox

    local activateBtn = Instance.new("TextButton")
    activateBtn.Position = UDim2.new(1, -96, 0, 132)
    activateBtn.Size = UDim2.new(0, 80, 0, 36)
    activateBtn.BackgroundColor3 = Color3.fromRGB(80, 170, 110)
    activateBtn.BorderSizePixel = 0
    activateBtn.Font = Enum.Font.GothamBold
    activateBtn.Text = "Activate"
    activateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    activateBtn.TextSize = 13
    activateBtn.Parent = frame
    local actCorner = Instance.new("UICorner")
    actCorner.CornerRadius = UDim.new(0, 8)
    actCorner.Parent = activateBtn

    local status = Instance.new("TextLabel")
    status.BackgroundTransparency = 1
    status.Position = UDim2.new(0, 16, 0, 178)
    status.Size = UDim2.new(1, -32, 0, 44)
    status.Font = Enum.Font.Gotham
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(200, 200, 212)
    status.TextSize = 12
    status.TextWrapped = true
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = frame

    local activated = false

    local clip = (type(setclipboard) == "function" and setclipboard)
        or (type(toclipboard) == "function" and toclipboard)
        or (type(syn) == "table" and syn.setclipboard)
        or nil

    local function tryActivate()
        local entered = (keyBox.Text or ""):upper():gsub("[^%w%-]", "")
        if entered == currentKey() then
            saveLicense(os.time() + DAY)
            activated = true
            status.TextColor3 = Color3.fromRGB(110, 255, 150)
            status.Text = "Activated. Loading script..."
            return
        end
        status.TextColor3 = Color3.fromRGB(255, 110, 110)
        status.Text = "Invalid or expired key. Get today's key from the Linkvertise link."
        keyBox.Text = ""
    end

    copyBtn.MouseButton1Click:Connect(function()
        if clip then
            pcall(clip, GATE_URL)
        end
        copyBtn.Text = "Copied!"
        wait(1.2)
        if copyBtn.Parent then
            copyBtn.Text = "Copy Link"
        end
    end)
    activateBtn.MouseButton1Click:Connect(tryActivate)
    keyBox.FocusLost:Connect(function(enter)
        if enter then
            tryActivate()
        end
    end)

    gui.Parent = parent
    while not activated do
        wait(0.1)
    end
    wait(0.25)
    gui:Destroy()
end

if not licenseValid() then
    warn("[Apex Hub] Key required. Open: " .. GATE_URL)
    runGate()
end

local body = fetch(URL)
local parts = {}
local count = 0
for line in (body .. "\n"):gmatch("(.-)\n") do
    line = line:gsub("%s", "")
    if #line > 0 then
        count = count + 1
        parts[count] = line
    end
end
if count ~= N then
    error("payload mismatch: " .. tostring(count) .. "/" .. tostring(N))
end
local src = xorstr(b64dec(table.concat(parts)), KEY)
local fn, err = loadstring(src, "=hub")
if not fn then
    error("load failed: " .. tostring(err))
end
fn()
