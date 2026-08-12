-- script by DevScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DevScriptsAimGui"
screenGui.Parent = CoreGui

-- ЗАГРУЗКА
local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(1, 0, 1, 0)
loadFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loadFrame.BackgroundTransparency = 0.5
loadFrame.Parent = screenGui

local loadText = Instance.new("TextLabel")
loadText.Size = UDim2.new(0, 200, 0, 50)
loadText.Position = UDim2.new(0.5, -100, 0.5, -25)
loadText.BackgroundTransparency = 1
loadText.Text = "LOADING..."
loadText.TextColor3 = Color3.fromRGB(255, 255, 255)
loadText.TextSize = 24
loadText.Font = Enum.Font.SourceSansBold
loadText.Parent = loadFrame

task.wait(3)
loadFrame:Destroy()

game.StarterGui:SetCore("SendNotification", {
    Title = "DevScripts",
    Text = "script by DevScripts",
    Duration = 3
})

-- ГЛАВНАЯ КНОПКА AIM
local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 100, 0, 50)
button.Position = UDim2.new(0.1, 0, 0.1, 0)
button.BackgroundColor3 = Color3.fromRGB(0, 0, 255)
button.Text = "AIM"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 18
button.Font = Enum.Font.SourceSansBold
button.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = button

-- КНОПКА ФИКСАЦИИ (ЗАМОК)
local lockButton = Instance.new("TextButton")
lockButton.Size = UDim2.new(0, 50, 0, 50)
lockButton.Position = UDim2.new(0.1, 110, 0.1, 0)  -- Рядом с кнопкой AIM
lockButton.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
lockButton.Text = "🔓"
lockButton.TextColor3 = Color3.fromRGB(255, 255, 255)
lockButton.TextSize = 24
lockButton.Font = Enum.Font.SourceSansBold
lockButton.Parent = screenGui

local lockCorner = Instance.new("UICorner")
lockCorner.CornerRadius = UDim.new(0, 8)
lockCorner.Parent = lockButton

-- ПЕРЕТАСКИВАНИЕ ОБЕИХ КНОПОК ВМЕСТЕ
local dragging = false
local dragStart, startPos
local isLocked = false  -- Заблокирована ли кнопка AIM

-- Функция обновления позиции кнопок
local function updateButtonPositions(deltaX, deltaY)
    -- Двигаем кнопку AIM
    button.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + deltaX,
        startPos.Y.Scale,
        startPos.Y.Offset + deltaY
    )
    -- Двигаем кнопку замка (она всегда справа от AIM)
    lockButton.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + deltaX + 110,
        startPos.Y.Scale,
        startPos.Y.Offset + deltaY
    )
end

-- Перетаскивание только если кнопка разблокирована
button.InputBegan:Connect(function(input)
    if isLocked then return end  -- Если заблокирована - не двигаем
    
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = button.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

-- Перетаскивание через кнопку замка тоже
lockButton.InputBegan:Connect(function(input)
    if isLocked then return end
    
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = button.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and not isLocked and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        updateButtonPositions(delta.X, delta.Y)
    end
end)

-- КНОПКА ФИКСАЦИИ (ЗАМОК) - включает/выключает блокировку
lockButton.MouseButton1Click:Connect(function()
    isLocked = not isLocked
    
    if isLocked then
        lockButton.Text = "🔒"
        lockButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        game.StarterGui:SetCore("SendNotification", {
            Title = "Блокировка",
            Text = "Кнопка зафиксирована 🔒",
            Duration = 1
        })
    else
        lockButton.Text = "🔓"
        lockButton.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
        game.StarterGui:SetCore("SendNotification", {
            Title = "Блокировка",
            Text = "Кнопка разблокирована 🔓",
            Duration = 1
        })
    end
end)

-- ЛОГИКА AIM
local aimEnabled = false
local lockedTarget = nil

-- ПОИСК БЛИЖАЙШЕГО ИГРОКА
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = 150
    
    if not localPlayer.Character or not localPlayer.Character:FindFirstChild("Head") then
        return nil
    end
    
    local myPos = localPlayer.Character.Head.Position

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local rootPart = player.Character.HumanoidRootPart
            local dist = (rootPart.Position - myPos).Magnitude
            
            if dist < shortestDistance then
                shortestDistance = dist
                closestPlayer = player
            end
        end
    end

    return closestPlayer
end

-- ПРОВЕРКА ЦЕЛИ
local function isTargetValid(target)
    if not target then return false end
    if not target.Character or not target.Character:FindFirstChild("Humanoid") then return false end
    if target.Character.Humanoid.Health <= 0 then return false end
    
    if not localPlayer.Character or not localPlayer.Character:FindFirstChild("Head") then return false end
    
    local head = target.Character:FindFirstChild("Head")
    if not head then return false end
    
    local dist = (head.Position - localPlayer.Character.Head.Position).Magnitude
    return dist <= 200
end

-- ВКЛЮЧЕНИЕ/ВЫКЛЮЧЕНИЕ AIM
button.MouseButton1Click:Connect(function()
    if isLocked then return end  -- Если кнопка зафиксирована - не реагируем
    
    aimEnabled = not aimEnabled
    
    if aimEnabled then
        lockedTarget = getClosestPlayer()
        if lockedTarget then
            button.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
            button.Text = "ON"
            game.StarterGui:SetCore("SendNotification", {
                Title = "Aim Assist",
                Text = "Цель зафиксирована ✅",
                Duration = 2
            })
        else
            aimEnabled = false
            button.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            button.Text = "OFF"
            game.StarterGui:SetCore("SendNotification", {
                Title = "Aim Assist",
                Text = "Игроков рядом нет ❌",
                Duration = 2
            })
        end
    else
        lockedTarget = nil
        button.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        button.Text = "OFF"
        game.StarterGui:SetCore("SendNotification", {
            Title = "Aim Assist",
            Text = "OFF ❌",
            Duration = 1
        })
    end
end)

-- ОСНОВНОЙ ЦИКЛ AIM
RunService.RenderStepped:Connect(function()
    if not aimEnabled then return end
    
    if not isTargetValid(lockedTarget) then
        lockedTarget = getClosestPlayer()
        if lockedTarget then
            game.StarterGui:SetCore("SendNotification", {
                Title = "Aim Assist",
                Text = "Новая цель 🎯",
                Duration = 2
            })
        else
            aimEnabled = false
            button.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            button.Text = "OFF"
            game.StarterGui:SetCore("SendNotification", {
                Title = "Aim Assist",
                Text = "Цель потеряна ❌",
                Duration = 2
            })
            return
        end
    end
    
    if lockedTarget and lockedTarget.Character and lockedTarget.Character:FindFirstChild("Head") then
        local targetPos = lockedTarget.Character.Head.Position
        camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, targetPos), 0.25)
    end
end)
