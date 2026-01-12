local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local pgui = lp:WaitForChild("PlayerGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 1. UI CONTROL PANEL
local screenGui = Instance.new("ScreenGui", pgui)
screenGui.Name = "AntiCheatSmasher"

local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0, 260, 0, 180)
main.Position = UDim2.new(0.05, 0, 0.4, 0)
main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
main.Active = true
main.Draggable = true

local status = Instance.new("TextLabel", main)
status.Size = UDim2.new(1, 0, 0, 60)
status.Text = "KLIK 3 IKAN BERBEDA DI INVENTORY"
status.TextColor3 = Color3.new(1, 0, 0) -- Merah (Belum siap)
status.BackgroundTransparency = 1
status.TextScaled = true

local btnDupe = Instance.new("TextButton", main)
btnDupe.Size = UDim2.new(0, 240, 0, 45)
btnDupe.Position = UDim2.new(0, 10, 0, 70)
btnDupe.Text = "MIRROR & DUPLICATE"
btnDupe.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
btnDupe.TextColor3 = Color3.new(1, 1, 1)

-- 2. TRIPLE TARGET STORAGE
local targets = {}

local function findItemRoot(obj)
    local current = obj
    -- Mencari Frame yang berada langsung di bawah daftar item (ScrollingFrame/Grid)
    while current and current.Parent do
        if current.Parent:IsA("ScrollingFrame") or 
           current.Parent:FindFirstChildOfClass("UIGridLayout") or
           current.Parent:FindFirstChildOfClass("UIListLayout") then
            return current
        end
        current = current.Parent
        if current:IsA("ScreenGui") then break end
    end
    -- Jika gagal, ambil parent Frame pertama
    if obj:IsA("Frame") then return obj end
    return obj:FindFirstAncestorOfClass("Frame")
end

-- 3. MONITOR KLIK UNTUK CAPTURE LOGIC
local function updateMonitor()
    for _, v in pairs(pgui:GetDescendants()) do
        if v:IsA("GuiButton") and not v:IsDescendantOf(main) then
            v.MouseButton1Click:Connect(function()
                local root = findItemRoot(v)
                if root and not table.find(targets, root) then
                    table.insert(targets, 1, root)
                    if #targets > 3 then table.remove(targets, 4) end
                    
                    status.Text = "TARGETS LOCKED: " .. #targets .. "/3"
                    status.TextColor3 = Color3.new(0, 1, 0) -- Hijau (Ready)
                    btnDupe.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
                end
            end)
        end
    end
end
updateMonitor()
pgui.DescendantAdded:Connect(updateMonitor)

-- 4. EKSEKUSI DUPLIKASI "SEUTUHNYA"
btnDupe.MouseButton1Click:Connect(function()
    if #targets == 0 then
        status.Text = "PILIH IKAN DULU!"
        return
    end

    status.Text = "MIRRORING LOGIC..."
    
    for _, originalSlot in pairs(targets) do
        -- Cari Remote Event pemicu Equip
        local remote = ReplicatedStorage:FindFirstChild("CreateRewardInfoEvent", true) or 
                       ReplicatedStorage:FindFirstChildOfClass("RemoteEvent")

        for i = 1, 5 do
            local clone = originalSlot:Clone()
            clone.Name = "Mirror_" .. originalSlot.Name
            clone.Parent = originalSlot.Parent
            
            -- INJEKSI LOGIKAL: Paksa kloningan mengirim sinyal yang identik dengan aslinya
            for _, child in pairs(clone:GetDescendants()) do
                if child:IsA("GuiButton") then
                    child.MouseButton1Click:Connect(function()
                        print("Mirror Test: Meniru sinyal " .. originalSlot.Name)
                        if remote then
                            -- Mengirim argumen berdasarkan nama/data slot asli agar server menganggap itu asli
                            remote:FireServer(originalSlot.Name, true)
                        end
                    end)
                end
            end
            task.wait(0.1) -- Anti-freeze
        end
    end
    
    status.Text = "SUCCESS: CLONES ARE ACTIVE"
    targets = {} -- Reset
end)