-- ===================================================
-- NOCLIP SCRIPT + RAYFIELD MENU (CHỈ 1 CHỨC NĂNG)
-- Tác giả: palofsc
-- Phiên bản: 1.0
-- Mục đích: Cho phép đi xuyên tường trong Roblox
-- ===================================================

-- Kiểm tra và tải Rayfield Library
if not game:IsLoaded() then game.Loaded:Wait() end

local Rayfield
local Success, Error = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/xihadalton/Rayfield/main/source"))()
end)

if not Success then
    warn("Không tải được Rayfield: " .. tostring(Error))
    return
end

-- ===================================================
-- 1. KHỞI TẠO BIẾN TOÀN CỤ
-- ===================================================
local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local NoclipEnabled = false
local NoclipConnection = nil
local RunService = game:GetService("RunService")

-- ===================================================
-- 2. HÀM BẬT/TẮT NOClip
-- ===================================================
local function ToggleNoclip(State)
    NoclipEnabled = State
    
    if NoclipEnabled then
        -- Bật Noclip
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
        
        NoclipConnection = RunService.Stepped:Connect(function()
            local Char = Player.Character
            if Char and Char.PrimaryPart then
                local Primary = Char.PrimaryPart
                -- Vô hiệu hóa va chạm với tất cả đối tượng
                for _, Part in ipairs(Char:GetDescendants()) do
                    if Part:IsA("BasePart") then
                        Part.CanCollide = false
                    end
                end
                -- Đặt lại vị trí nếu bị kẹt
                Primary.CanCollide = false
            end
        end)
        
        print("[NOClip] ĐÃ BẬT")
    else
        -- Tắt Noclip
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
        
        -- Khôi phục va chạm
        local Char = Player.Character
        if Char then
            for _, Part in ipairs(Char:GetDescendants()) do
                if Part:IsA("BasePart") then
                    Part.CanCollide = true
                end
            end
        end
        
        print("[NOClip] ĐÃ TẮT")
    end
end

-- ===================================================
-- 3. THEO DÕI NHÂN VẬT RESPAWN
-- ===================================================
Player.CharacterAdded:Connect(function(NewChar)
    Character = NewChar
    -- Nếu đang bật Noclip, áp dụng lại cho nhân vật mới
    if NoclipEnabled then
        -- Đợi nhân vật load
        task.wait(0.5)
        ToggleNoclip(true)
    end
end)

-- ===================================================
-- 4. TẠO MENU RAYFIELD
-- ===================================================
local Window = Rayfield:CreateWindow({
    Name = "Survival Tool",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "by palofsc",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "SurvivalHack",
        FileName = "NoclipSettings"
    },
    Discord = {
        Enabled = false
    },
    KeySystem = false
})

-- ===================================================
-- 5. TẠO TAB CHÍNH
-- ===================================================
local MainTab = Window:CreateTab("Main", nil)

local Section = MainTab:CreateSection("Movement")

-- ===================================================
-- 6. TẠO TOGGLE NOClip
-- ===================================================
MainTab:CreateToggle({
    Name = "NOClip (Xuyên Tường)",
    CurrentValue = false,
    Flag = "NoclipToggle",
    Callback = function(Value)
        ToggleNoclip(Value)
    end
})

-- ===================================================
-- 7. PHÍM TẮT BẬT/TẮT MENU (INSERT)
-- ===================================================
local MenuVisible = true

game:GetService("UserInputService").InputBegan:Connect(function(Input, Processed)
    if Processed then return end
    
    if Input.KeyCode == Enum.KeyCode.Insert then
        MenuVisible = not MenuVisible
        if MenuVisible then
            Window:Show()
        else
            Window:Hide()
        end
    end
end)

-- ===================================================
-- 8. DỌN DẸP KHI NGẮT KẾT NỐI
-- ===================================================
game:GetService("Players").LocalPlayer.OnTeleport:Connect(function(State)
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
end)

print("[SYSTEM] NOClip + Rayfield Menu đã sẵn sàng")
print("[HOTKEY] Nhấn INSERT để bật/tắt menu")
