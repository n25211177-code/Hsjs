-- СУПЕР КОЛЛИЗИИ v4 | DELTA EXECUTOR

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- НАСТРОЙКИ
local TRIGGER_RADIUS = 20
local IMPULSE_POWER = 999999
local UPWARD_POWER = 50000
local BODY_VELOCITY_TIME = 0.5

local ENABLED = false
local menuMinimized = false

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SuperCollisionGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = game.CoreGui

-- Кнопка-кружок (когда свёрнуто)
local circleBtn = Instance.new("TextButton")
circleBtn.Size = UDim2.new(0, 50, 0, 50)
circleBtn.Position = UDim2.new(0, 20, 0, 20)
circleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
circleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
circleBtn.Text = "⚡"
circleBtn.TextSize = 24
circleBtn.BorderSizePixel = 0
circleBtn.Visible = false
circleBtn.Parent = screenGui
Instance.new("UICorner", circleBtn).CornerRadius = UDim.new(1, 0)

-- Основное меню
local menuFrame = Instance.new("Frame")
menuFrame.Size = UDim2.new(0, 230, 0, 160)
menuFrame.Position = UDim2.new(0, 20, 0, 20)
menuFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
menuFrame.BorderSizePixel = 0
menuFrame.Active = true
menuFrame.Parent = screenGui
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 10)

-- Заголовок (для перетаскивания)
local titleBar = Instance.new("TextButton")
titleBar.Size = UDim2.new(1, -30, 0, 30)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
titleBar.Text = "СУПЕР КОЛЛИЗИИ"
titleBar.TextSize = 15
titleBar.Font = Enum.Font.GothamBold
titleBar.BorderSizePixel = 0
titleBar.Parent = menuFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 10)

-- Кнопка сворачивания
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 25, 0, 25)
minimizeBtn.Position = UDim2.new(1, -28, 0, 3)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(255, 180, 30)
minimizeBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
minimizeBtn.Text = "–"
minimizeBtn.TextSize = 18
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Parent = menuFrame
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

-- Контент меню
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 20)
statusLabel.Position = UDim2.new(0, 0, 0.25, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
statusLabel.Text = "СТАТУС: ВЫКЛЮЧЕН"
statusLabel.TextSize = 14
statusLabel.Font = Enum.Font.GothamBold
statusLabel.Parent = menuFrame

local radiusLabel = Instance.new("TextLabel")
radiusLabel.Size = UDim2.new(0.4, 0, 0, 20)
radiusLabel.Position = UDim2.new(0.05, 0, 0.42, 0)
radiusLabel.BackgroundTransparency = 1
radiusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
radiusLabel.Text = "Радиус: " .. TRIGGER_RADIUS
radiusLabel.TextSize = 12
radiusLabel.Font = Enum.Font.Gotham
radiusLabel.Parent = menuFrame

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0.9, 0, 0, 40)
toggleButton.Position = UDim2.new(0.05, 0, 0.6, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Text = "ВКЛЮЧИТЬ КОЛЛИЗИИ"
toggleButton.TextSize = 14
toggleButton.Font = Enum.Font.GothamBold
toggleButton.BorderSizePixel = 0
toggleButton.Parent = menuFrame
Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0, 8)

local radiusUpBtn = Instance.new("TextButton")
radiusUpBtn.Size = UDim2.new(0, 25, 0, 20)
radiusUpBtn.Position = UDim2.new(0.5, 5, 0.42, 0)
radiusUpBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
radiusUpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
radiusUpBtn.Text = "+"
radiusUpBtn.TextSize = 16
radiusUpBtn.BorderSizePixel = 0
radiusUpBtn.Parent = menuFrame
Instance.new("UICorner", radiusUpBtn).CornerRadius = UDim.new(0, 5)

local radiusDownBtn = Instance.new("TextButton")
radiusDownBtn.Size = UDim2.new(0, 25, 0, 20)
radiusDownBtn.Position = UDim2.new(0.5, 35, 0.42, 0)
radiusDownBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
radiusDownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
radiusDownBtn.Text = "-"
radiusDownBtn.TextSize = 16
radiusDownBtn.BorderSizePixel = 0
radiusDownBtn.Parent = menuFrame
Instance.new("UICorner", radiusDownBtn).CornerRadius = UDim.new(0, 5)

-- Перетаскивание меню
local dragging = false
local dragStart = nil
local startPos = nil

titleBar.MouseButton1Down:Connect(function()
    dragging = true
    dragStart = UserInputService:GetMouseLocation()
    startPos = menuFrame.Position
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = UserInputService:GetMouseLocation() - dragStart
        menuFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Логика кнопок
minimizeBtn.MouseButton1Click:Connect(function()
    menuMinimized = true
    menuFrame.Visible = false
    circleBtn.Visible = true
    circleBtn.Position = menuFrame.Position
end)

circleBtn.MouseButton1Click:Connect(function()
    menuMinimized = false
    menuFrame.Visible = true
    circleBtn.Visible = false
end)

-- Перетаскивание кружка
local circleDragging = false
local circleDragStart = nil
local circleStartPos = nil

circleBtn.MouseButton1Down:Connect(function()
    circleDragging = true
    circleDragStart = UserInputService:GetMouseLocation()
    circleStartPos = circleBtn.Position
end)

UserInputService.InputChanged:Connect(function(input)
    if circleDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = UserInputService:GetMouseLocation() - circleDragStart
        circleBtn.Position = UDim2.new(
            circleStartPos.X.Scale, circleStartPos.X.Offset + delta.X,
            circleStartPos.Y.Scale, circleStartPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        circleDragging = false
    end
end)

radiusUpBtn.MouseButton1Click:Connect(function()
    TRIGGER_RADIUS = TRIGGER_RADIUS + 5
    radiusLabel.Text = "Радиус: " .. TRIGGER_RADIUS
end)

radiusDownBtn.MouseButton1Click:Connect(function()
    if TRIGGER_RADIUS > 5 then
        TRIGGER_RADIUS = TRIGGER_RADIUS - 5
        radiusLabel.Text = "Радиус: " .. TRIGGER_RADIUS
    end
end)

toggleButton.MouseButton1Click:Connect(function()
    ENABLED = not ENABLED
    if ENABLED then
        toggleButton.Text = "ВЫКЛЮЧИТЬ КОЛЛИЗИИ"
        toggleButton.BackgroundColor3 = Color3.fromRGB(40, 200, 40)
        statusLabel.Text = "СТАТУС: АКТИВЕН"
        statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        toggleButton.Text = "ВКЛЮЧИТЬ КОЛЛИЗИИ"
        toggleButton.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        statusLabel.Text = "СТАТУС: ВЫКЛЮЧЕН"
        statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
end)

-- ФУНКЦИЯ ФЛИНГА (ИСПРАВЛЕНА)
local function applyImpulse(targetRoot, sourceRoot)
    if not targetRoot or not sourceRoot then return end

    -- Направление ОТ локального игрока
    local direction = (targetRoot.Position - sourceRoot.Position).Unit
    
    -- Если по какой-то причине вектор нулевой
    if direction.Magnitude < 0.01 then
        direction = Vector3.new(math.random(-100, 100) / 100, 1, math.random(-100, 100) / 100).Unit
    end

    -- Огромная сила
    local velocity = direction * IMPULSE_POWER + Vector3.new(0, UPWARD_POWER, 0)

    -- Применяем ВСЕ методы одновременно
    pcall(function()
        -- Прямая скорость
        targetRoot.Velocity = velocity
        targetRoot.AssemblyLinearVelocity = velocity
        
        -- Скорость всем частям тела
        for _, part in ipairs(targetRoot.Parent:GetChildren()) do
            if part:IsA("BasePart") then
                part.Velocity = velocity
                part.AssemblyLinearVelocity = velocity
            end
        end

        -- BodyVelocity
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = velocity
        bv.Parent = targetRoot

        -- BodyAngularVelocity для вращения
        local bav = Instance.new("BodyAngularVelocity")
        bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bav.AngularVelocity = Vector3.new(
            math.random(-10000, 10000),
            math.random(-10000, 10000),
            math.random(-10000, 10000)
        )
        bav.Parent = targetRoot

        -- Выключаем анимации для лучшего эффекта
        local hum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.PlatformStand = true
            task.delay(0.2, function()
                pcall(function() hum.PlatformStand = false end)
            end)
        end

        -- Удаляем через время
        task.delay(BODY_VELOCITY_TIME, function()
            pcall(function()
                if bv then bv:Destroy() end
                if bav then bav:Destroy() end
            end)
        end)
    end)
end

-- ОСНОВНОЙ ЦИКЛ ПРОВЕРКИ
RunService.Heartbeat:Connect(function()
    if not ENABLED then return end
    
    pcall(function()
        local localChar = LocalPlayer.Character
        if not localChar then return end
        
        local localRoot = localChar:FindFirstChild("HumanoidRootPart")
        if not localRoot then return end
        
        local localPos = localRoot.Position

        for _, player in ipairs(Players:GetPlayers()) do
            if player == LocalPlayer then continue end
            
            local targetChar = player.Character
            if not targetChar then continue end
            
            local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
            if not targetRoot then continue end
            
            local dist = (targetRoot.Position - localPos).Magnitude
            
            if dist <= TRIGGER_RADIUS then
                applyImpulse(targetRoot, localRoot)
            end
        end
    end)
end)

print("СУПЕР КОЛЛИЗИИ v4 ЗАГРУЖЕНЫ")
print("Радиус: " .. TRIGGER_RADIUS)
print("Сила: " .. IMPULSE_POWER)
print("Перетаскивай за заголовок | Кнопка – сворачивает в кружок")
