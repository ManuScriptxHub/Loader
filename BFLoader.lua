if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer

local req = request or http_request or (syn and syn.request) or (http and http.request)

local function notify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = 8})
    end)
end

-- true = public, false = private, nil = couldn't verify
local function isPublicServer()
    local cursor, attempts, pages = nil, 0, 0
    while pages < 20 do
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100"
        if cursor then url = url .. "&cursor=" .. cursor end

        local ok, res = pcall(req, {Url = url, Method = "GET"})
        if ok and res and res.StatusCode == 200 then
            local okJson, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
            if not okJson or type(data) ~= "table" then return nil end

            for _, server in ipairs(data.data or {}) do
                if server.id == game.JobId then return true end
            end

            cursor = data.nextPageCursor
            if not cursor then return false end
            pages += 1
            attempts = 0
        else
            attempts += 1
            if attempts >= 4 then return nil end
            task.wait(3)
        end
    end
    return nil
end

local function leaveGame()
    pcall(function()
        player:Kick("You left a private server. Please join a public server.")
    end)
    task.wait(2)
    pcall(function() game:Shutdown() end)
end

local function showLeavePrompt()
    local gui = Instance.new("ScreenGui")
    gui.Name = "PrivateServerPrompt"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999

    local ok = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not ok then
        gui.Parent = player:WaitForChild("PlayerGui")
    end

    local frame = Instance.new("Frame")
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.Size = UDim2.fromOffset(300, 170)
    frame.BackgroundColor3 = Color3.fromRGB(30, 32, 40)
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "Private server detected"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.Parent = frame

    local desc = Instance.new("TextLabel")
    desc.Position = UDim2.fromOffset(15, 45)
    desc.Size = UDim2.new(1, -30, 0, 50)
    desc.BackgroundTransparency = 1
    desc.Text = "This script only works in public servers. Tap Leave to exit."
    desc.TextColor3 = Color3.fromRGB(200, 200, 210)
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 15
    desc.TextWrapped = true
    desc.Parent = frame

    local button = Instance.new("TextButton")
    button.AnchorPoint = Vector2.new(0.5, 1)
    button.Position = UDim2.new(0.5, 0, 1, -15)
    button.Size = UDim2.fromOffset(160, 42)
    button.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
    button.Text = "Leave"
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 18
    button.Parent = frame
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    button.Activated:Connect(leaveGame)
end

if not req then
    notify("Server check", "Your executor has no request function")
    return
end

local result = isPublicServer()

if result == false then
    showLeavePrompt()
elseif result == true then
    notify("Server check", "Public server, loading script...")
    local ok, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ManuScriptxHub/Huss/refs/heads/main/Hussloader"))()
    end)
    if not ok then
        notify("Loader failed", tostring(err))
    end
else
    notify("Server check", "Couldn't verify the server, not loading")
end
