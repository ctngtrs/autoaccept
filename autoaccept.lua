local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local targetColor = Color3.fromRGB(81, 158, 86) -- Твой зеленый RGB
local targetPos = UDim2.new(0.0399999991, 0, 0.933000028, 0) -- Твоя позиция кнопки Yes

-- Функция клика по координатам объекта (чтобы не было ошибки invalid GuiObject)
local function clickObject(obj)
    if not obj then return end
    
    -- Получаем экранные координаты
    local pos = obj.AbsolutePosition
    local size = obj.AbsoluteSize
    local centerX = pos.X + (size.X / 2)
    local centerY = pos.Y + (size.Y / 2) + 58 -- +58 для учета TopBar Roblox
    
    -- Имитируем клик мышкой
    VirtualInputManager:SendMouseButtonEvent(centerX, centerY, 0, true, game, 0)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(centerX, centerY, 0, false, game, 0)
    
    -- Запасной метод через фокус + Return
    pcall(function()
        GuiService.SelectedObject = obj
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
    end)
end

-- 1. ПОИСК ЗЕЛЕНОЙ КНОПКИ (Принятие инвайта)
local function findAndClickGreenButton()
    print("Ищу любую зеленую кнопку на позиции {0.04, 0.933}...")
    local btnToClick = nil
    
    while true do
        local allGui = player.PlayerGui:GetDescendants()
        for _, obj in pairs(allGui) do
            -- Проверка позиции и цвета
            if obj:IsA("GuiObject") and obj.Visible and obj.Position == targetPos then
                if obj.BackgroundColor3 == targetColor then
                    -- Если это не сама кнопка, ищем её родителя-кнопку
                    btnToClick = obj:IsA("GuiButton") and obj or obj:FindFirstAncestorWhichIsA("GuiButton") or obj
                    break
                end
            end
        end
        
        if btnToClick then break end
        task.wait(0.3)
    end

    print("Зеленая кнопка обнаружена! Нажимаю...")
    local startClick = tick()
    while btnToClick and btnToClick.Parent and btnToClick.Visible and tick() - startClick < 5 do
        clickObject(btnToClick)
        task.wait(0.4)
    end
    return true
end

-- 2. ЛОГИКА ВНУТРИ ТРЕЙДА (READY / ACCEPT)
local function handleTradeWindow()
    local pGui = player:WaitForChild("PlayerGui")
    local liveTradeUI = nil
    
    local startWait = tick()
    while tick() - startWait < 15 do
        local found = pGui:FindFirstChild("TradeLiveTrade")
        if found and found:FindFirstChild("TradeLiveTrade") and found.TradeLiveTrade.Visible then
            liveTradeUI = found.TradeLiveTrade
            break
        end
        task.wait(0.5)
    end
    
    if not liveTradeUI then return end

    local readyBtn = liveTradeUI:FindFirstChild("ReadyButton", true)
    if readyBtn then
        -- ЭТАП: READY
        print("Жду Ready от партнера...")
        while readyBtn.BackgroundColor3 ~= targetColor do 
            if not liveTradeUI or not liveTradeUI.Visible then return end
            task.wait(0.1) 
        end
        
        task.wait(0.6)
        clickObject(readyBtn)

        -- ЭТАП: ACCEPT
        print("Жду финальный Accept...")
        task.wait(1.5)
        while readyBtn.BackgroundColor3 ~= targetColor do 
            if not liveTradeUI or not liveTradeUI.Visible then return end
            task.wait(0.1) 
        end
        task.wait(0.6)

        -- Агрессивный клик (10 попыток)
        for i = 1, 10 do
            if readyBtn and readyBtn.BackgroundColor3 == targetColor then
                clickObject(readyBtn)
                task.wait(0.7)
            else
                break
            end
        end
        print("Трейд завершен!")
    end
end

-- БЕСКОНЕЧНЫЙ ЦИКЛ
print("БЕСКОНЕЧНЫЙ ПРИЕМЩИК ЗАПУЩЕН")
while true do
    pcall(function() GuiService.SelectedObject = nil end)
    
    local success, err = pcall(function()
        if findAndClickGreenButton() then
            handleTradeWindow()
        end
    end)
    
    if not success then warn("Ошибка: " .. tostring(err)) end
    
    print("Возврат в режим поиска...")
    task.wait(2)
end
