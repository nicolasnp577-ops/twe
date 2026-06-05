-- ═══════════════════════════════════════════════════════════════════
-- Slim Hub — Auto XP + Auto Rebirth + Auto Evolution + Teleport
-- Feito por chad
-- Flow #25: AddSpeedRemoteEvent (XP +1)
-- Flow #1492: RebirthRemoteEvent (Rebirth +1, Speed 12062 → 0)
-- ═══════════════════════════════════════════════════════════════════

-- // ═══ SERVICES ═══
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- // ═══ REMOTES ═══
local RemoteStorage = game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Shared"):WaitForChild("RemoteEventService")

local SpeedRemote = RemoteStorage:WaitForChild("AddSpeedRemoteEvent")
local RebirthRemote = RemoteStorage:WaitForChild("RebirthRemoteEvent")
local EvolutionRemote = RemoteStorage:WaitForChild("EvolutionRemoteEvent")

-- // ═══ RAYFIELD ═══
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Slim Hub",
    LoadingTitle = "Slim Hub",
    LoadingSubtitle = "feito por chad",
    Theme = "Default",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "SpeedFarmHub",
        FileName = "Config"
    }
})

-- ═══════════════════════════════════════════════════════════════════
-- TAB 1: AUTO XP (Speed)
-- ═══════════════════════════════════════════════════════════════════

local TabXP = Window:CreateTab("Auto XP", "zap")
local SectionXP = TabXP:CreateSection("⚙️ Controles de XP")

-- // ═══ VARIÁVEIS DE ESTADO (XP) ═══
local xpActive = false
local totalXP = 0
local xpStatusLabel = nil
local xpDelay = 0.5
local xpConcurrent = 1

-- // ═══ FUNÇÕES XP ═══
local function fireSpeedRemote()
    local success, err = pcall(function()
        SpeedRemote:FireServer()
    end)
    if success then
        totalXP = totalXP + 1
    end
    return success
end

local function fireSpeedConcurrent(amount)
    for i = 1, amount do
        task.spawn(fireSpeedRemote)
    end
end

local function xpLoop()
    while xpActive do
        fireSpeedConcurrent(xpConcurrent)
        task.wait(xpDelay)
        if xpStatusLabel and xpActive then
            task.spawn(function()
                pcall(function()
                    xpStatusLabel:Set(
                        string.format("🔥 XP: %d | Lote: %dx", totalXP, xpConcurrent),
                        0,
                        Color3.fromRGB(0, 255, 0),
                        false
                    )
                end)
            end)
        end
    end
end

-- // ═══ ELEMENTOS XP ═══

local ToggleXP = TabXP:CreateToggle({
    Name = "▶️ Auto Farm XP",
    CurrentValue = false,
    Flag = "AutoXP",
    Callback = function(Value)
        xpActive = Value
        if Value then
            task.spawn(xpLoop)
            Rayfield:Notify({
                Title = "✅ Auto XP Ativado",
                Content = string.format("%dx a cada %.2fs", xpConcurrent, xpDelay),
                Duration = 3
            })
        else
            xpActive = false
            if xpStatusLabel then
                pcall(function() xpStatusLabel:Set("⏸️ XP Parado", 0, Color3.fromRGB(255, 255, 0), false) end)
            end
            Rayfield:Notify({
                Title = "⏹️ Auto XP Desativado",
                Content = string.format("Total: %d XP", totalXP),
                Duration = 3
            })
        end
    end,
})

local DividerXP1 = TabXP:CreateDivider()
local SectionXPSpeed = TabXP:CreateSection("⏱️ Velocidade")

local SliderXPDelay = TabXP:CreateSlider({
    Name = "Delay entre lotes (segundos)",
    Range = {0.05, 5},
    Increment = 0.05,
    Suffix = "s",
    CurrentValue = xpDelay,
    Flag = "XPDelay",
    Callback = function(Value) xpDelay = Value end,
})

local SliderXPConcurrent = TabXP:CreateSlider({
    Name = "Disparos simultâneos por lote",
    Range = {1, 1000},
    Increment = 1,
    Suffix = "x",
    CurrentValue = xpConcurrent,
    Flag = "XPConcurrent",
    Callback = function(Value)
        xpConcurrent = Value
        pcall(function()
            ButtonXPBatch:Set(string.format("🔥🔥 Disparar %dx (lote)", xpConcurrent))
        end)
    end,
})

local DividerXP2 = TabXP:CreateDivider()
local SectionXPStatus = TabXP:CreateSection("📊 Status")

xpStatusLabel = TabXP:CreateLabel("⏸️ XP Parado", 0, Color3.fromRGB(255, 255, 0), false)

local totalXPLabel = TabXP:CreateLabel(
    string.format("Total XP: %d", totalXP),
    0,
    Color3.fromRGB(200, 200, 200),
    false
)

local DividerXP3 = TabXP:CreateDivider()
local SectionXPManual = TabXP:CreateSection("🎯 Manual")

local ButtonXPOnce = TabXP:CreateButton({
    Name = "🔥 Disparar 1 XP",
    Callback = function()
        local success = fireSpeedRemote()
        if success then
            pcall(function()
                xpStatusLabel:Set(string.format("🔥 XP: %d", totalXP), 0, Color3.fromRGB(0, 200, 255), false)
                totalXPLabel:Set(string.format("Total XP: %d", totalXP), 0, Color3.fromRGB(200, 200, 200), false)
            end)
        end
    end,
})

local ButtonXPBatch = TabXP:CreateButton({
    Name = string.format("🔥🔥 Disparar %dx (lote)", xpConcurrent),
    Callback = function()
        fireSpeedConcurrent(xpConcurrent)
        pcall(function()
            xpStatusLabel:Set(string.format("🔥 XP: %d | Lote: %d", totalXP, xpConcurrent), 0, Color3.fromRGB(0, 200, 255), false)
            totalXPLabel:Set(string.format("Total XP: %d", totalXP), 0, Color3.fromRGB(200, 200, 200), false)
        end)
        Rayfield:Notify({
            Title = "✅ Lote XP enviado",
            Content = string.format("%dx chamadas (total: %d)", xpConcurrent, totalXP),
            Duration = 2
        })
    end,
})

local ButtonResetXP = TabXP:CreateButton({
    Name = "🔄 Resetar contador XP",
    Callback = function()
        totalXP = 0
        pcall(function()
            totalXPLabel:Set("Total XP: 0", 0, Color3.fromRGB(200, 200, 200), false)
            xpStatusLabel:Set("⏸️ XP Parado", 0, Color3.fromRGB(255, 255, 0), false)
        end)
    end,
})

-- ═══════════════════════════════════════════════════════════════════
-- TAB 2: AUTO REBIRTH
-- ═══════════════════════════════════════════════════════════════════

local TabRebirth = Window:CreateTab("Auto Rebirth", "refresh-cw")
local SectionRebirth = TabRebirth:CreateSection("⚙️ Controles de Rebirth")

-- // ═══ VARIÁVEIS DE ESTADO (REBIRTH) ═══
local rebirthActive = false
local totalRebirths = 0
local rebirthStatusLabel = nil
local rebirthDelay = 1.0
local rebirthConcurrent = 1

-- // ═══ FUNÇÕES REBIRTH ═══
local function fireRebirthRemote()
    local success, err = pcall(function()
        RebirthRemote:FireServer()
    end)
    if success then
        totalRebirths = totalRebirths + 1
    end
    return success
end

local function fireRebirthConcurrent(amount)
    for i = 1, amount do
        task.spawn(fireRebirthRemote)
    end
end

local function rebirthLoop()
    while rebirthActive do
        fireRebirthConcurrent(rebirthConcurrent)
        task.wait(rebirthDelay)
        if rebirthStatusLabel and rebirthActive then
            task.spawn(function()
                pcall(function()
                    rebirthStatusLabel:Set(
                        string.format("♻️ Rebirths: %d | Lote: %dx", totalRebirths, rebirthConcurrent),
                        0,
                        Color3.fromRGB(180, 0, 255),
                        false
                    )
                end)
            end)
        end
    end
end

-- // ═══ ELEMENTOS REBIRTH ═══

local ToggleRebirth = TabRebirth:CreateToggle({
    Name = "▶️ Auto Rebirth",
    CurrentValue = false,
    Flag = "AutoRebirth",
    Callback = function(Value)
        rebirthActive = Value
        if Value then
            task.spawn(rebirthLoop)
            Rayfield:Notify({
                Title = "✅ Auto Rebirth Ativado",
                Content = string.format("%dx a cada %.2fs", rebirthConcurrent, rebirthDelay),
                Duration = 3
            })
        else
            rebirthActive = false
            if rebirthStatusLabel then
                pcall(function() rebirthStatusLabel:Set("⏸️ Rebirth Parado", 0, Color3.fromRGB(255, 255, 0), false) end)
            end
            Rayfield:Notify({
                Title = "⏹️ Auto Rebirth Desativado",
                Content = string.format("Total: %d rebirths", totalRebirths),
                Duration = 3
            })
        end
    end,
})

local DividerRebirth1 = TabRebirth:CreateDivider()
local SectionRebirthSpeed = TabRebirth:CreateSection("⏱️ Velocidade")

local SliderRebirthDelay = TabRebirth:CreateSlider({
    Name = "Delay entre rebirths (segundos)",
    Range = {0.1, 10},
    Increment = 0.1,
    Suffix = "s",
    CurrentValue = rebirthDelay,
    Flag = "RebirthDelay",
    Callback = function(Value) rebirthDelay = Value end,
})

local SliderRebirthConcurrent = TabRebirth:CreateSlider({
    Name = "Rebirths simultâneos por lote",
    Range = {1, 100},
    Increment = 1,
    Suffix = "x",
    CurrentValue = rebirthConcurrent,
    Flag = "RebirthConcurrent",
    Callback = function(Value)
        rebirthConcurrent = Value
        pcall(function()
            ButtonRebirthBatch:Set(string.format("♻️♻️ Disparar %dx (lote)", rebirthConcurrent))
        end)
    end,
})

local DividerRebirth2 = TabRebirth:CreateDivider()
local SectionRebirthStatus = TabRebirth:CreateSection("📊 Status")

rebirthStatusLabel = TabRebirth:CreateLabel("⏸️ Rebirth Parado", 0, Color3.fromRGB(255, 255, 0), false)

local totalRebirthLabel = TabRebirth:CreateLabel(
    string.format("Total Rebirths: %d", totalRebirths),
    0,
    Color3.fromRGB(200, 200, 200),
    false
)

local DividerRebirth3 = TabRebirth:CreateDivider()
local SectionRebirthManual = TabRebirth:CreateSection("🎯 Manual")

local ButtonRebirthOnce = TabRebirth:CreateButton({
    Name = "♻️ Fazer 1 Rebirth",
    Callback = function()
        local success = fireRebirthRemote()
        if success then
            pcall(function()
                rebirthStatusLabel:Set(string.format("♻️ Rebirths: %d", totalRebirths), 0, Color3.fromRGB(180, 0, 255), false)
                totalRebirthLabel:Set(string.format("Total Rebirths: %d", totalRebirths), 0, Color3.fromRGB(200, 200, 200), false)
            end)
            Rayfield:Notify({
                Title = "✅ Rebirth realizado",
                Content = string.format("Total: %d", totalRebirths),
                Duration = 2
            })
        else
            Rayfield:Notify({
                Title = "❌ Erro no Rebirth",
                Content = "Remote pode não estar disponível",
                Duration = 3
            })
        end
    end,
})

local ButtonRebirthBatch = TabRebirth:CreateButton({
    Name = string.format("♻️♻️ Disparar %dx (lote)", rebirthConcurrent),
    Callback = function()
        fireRebirthConcurrent(rebirthConcurrent)
        pcall(function()
            rebirthStatusLabel:Set(string.format("♻️ Rebirths: %d | Lote: %d", totalRebirths, rebirthConcurrent), 0, Color3.fromRGB(180, 0, 255), false)
            totalRebirthLabel:Set(string.format("Total Rebirths: %d", totalRebirths), 0, Color3.fromRGB(200, 200, 200), false)
        end)
        Rayfield:Notify({
            Title = "✅ Lote Rebirth enviado",
            Content = string.format("%dx chamadas (total: %d)", rebirthConcurrent, totalRebirths),
            Duration = 2
        })
    end,
})

local ButtonResetRebirth = TabRebirth:CreateButton({
    Name = "🔄 Resetar contador Rebirth",
    Callback = function()
        totalRebirths = 0
        pcall(function()
            totalRebirthLabel:Set("Total Rebirths: 0", 0, Color3.fromRGB(200, 200, 200), false)
            rebirthStatusLabel:Set("⏸️ Rebirth Parado", 0, Color3.fromRGB(255, 255, 0), false)
        end)
        Rayfield:Notify({
            Title = "🔄 Contador resetado",
            Content = "Total: 0 rebirths",
            Duration = 2
        })
    end,
})

-- ═══════════════════════════════════════════════════════════════════
-- TAB 3: AUTO EVOLUTION
-- ═══════════════════════════════════════════════════════════════════

local TabEvolution = Window:CreateTab("Auto Evolve", "sparkles")
local SectionEvolution = TabEvolution:CreateSection("⚙️ Controles de Evolution")

-- // ═══ VARIÁVEIS DE ESTADO (EVOLUTION) ═══
local evolveActive = false
local totalEvolves = 0
local evolveStatusLabel = nil
local evolveDelay = 0.5
local evolveConcurrent = 1

-- // ═══ FUNÇÕES EVOLUTION ═══
local function fireEvolutionRemote()
    local args = {
        [1] = {
            ["Action"] = "Evolve"
        }
    }
    local success, err = pcall(function()
        EvolutionRemote:FireServer(unpack(args))
    end)
    if success then
        totalEvolves = totalEvolves + 1
    end
    return success
end

local function fireEvolveConcurrent(amount)
    for i = 1, amount do
        task.spawn(fireEvolutionRemote)
    end
end

local function evolveLoop()
    while evolveActive do
        fireEvolveConcurrent(evolveConcurrent)
        task.wait(evolveDelay)
        if evolveStatusLabel and evolveActive then
            task.spawn(function()
                pcall(function()
                    evolveStatusLabel:Set(
                        string.format("✨ Evoluções: %d | Lote: %dx", totalEvolves, evolveConcurrent),
                        0,
                        Color3.fromRGB(255, 180, 0),
                        false
                    )
                end)
            end)
        end
    end
end

-- // ═══ ELEMENTOS EVOLUTION ═══

local ToggleEvolve = TabEvolution:CreateToggle({
    Name = "▶️ Auto Evolution",
    CurrentValue = false,
    Flag = "AutoEvolve",
    Callback = function(Value)
        evolveActive = Value
        if Value then
            task.spawn(evolveLoop)
            Rayfield:Notify({
                Title = "✅ Auto Evolution Ativado",
                Content = string.format("%dx a cada %.2fs", evolveConcurrent, evolveDelay),
                Duration = 3
            })
        else
            evolveActive = false
            if evolveStatusLabel then
                pcall(function() evolveStatusLabel:Set("⏸️ Evolution Parado", 0, Color3.fromRGB(255, 255, 0), false) end)
            end
            Rayfield:Notify({
                Title = "⏹️ Auto Evolution Desativado",
                Content = string.format("Total: %d evoluções", totalEvolves),
                Duration = 3
            })
        end
    end,
})

local DividerEvolve1 = TabEvolution:CreateDivider()
local SectionEvolveSpeed = TabEvolution:CreateSection("⏱️ Velocidade")

local SliderEvolveDelay = TabEvolution:CreateSlider({
    Name = "Delay entre lotes (segundos)",
    Range = {0.1, 10},
    Increment = 0.1,
    Suffix = "s",
    CurrentValue = evolveDelay,
    Flag = "EvolveDelay",
    Callback = function(Value) evolveDelay = Value end,
})

local SliderEvolveConcurrent = TabEvolution:CreateSlider({
    Name = "Evoluções simultâneas por lote",
    Range = {1, 100},
    Increment = 1,
    Suffix = "x",
    CurrentValue = evolveConcurrent,
    Flag = "EvolveConcurrent",
    Callback = function(Value)
        evolveConcurrent = Value
        pcall(function()
            ButtonEvolveBatch:Set(string.format("✨✨ Evoluir %dx (lote)", evolveConcurrent))
        end)
    end,
})

local DividerEvolve2 = TabEvolution:CreateDivider()
local SectionEvolveStatus = TabEvolution:CreateSection("📊 Status")

evolveStatusLabel = TabEvolution:CreateLabel("⏸️ Evolution Parado", 0, Color3.fromRGB(255, 255, 0), false)

local totalEvolveLabel = TabEvolution:CreateLabel(
    string.format("Total Evoluções: %d", totalEvolves),
    0,
    Color3.fromRGB(200, 200, 200),
    false
)

local DividerEvolve3 = TabEvolution:CreateDivider()
local SectionEvolveManual = TabEvolution:CreateSection("🎯 Manual")

local ButtonEvolveOnce = TabEvolution:CreateButton({
    Name = "✨ Evoluir 1 vez",
    Callback = function()
        local success = fireEvolutionRemote()
        if success then
            pcall(function()
                evolveStatusLabel:Set(string.format("✨ Evoluções: %d", totalEvolves), 0, Color3.fromRGB(255, 180, 0), false)
                totalEvolveLabel:Set(string.format("Total Evoluções: %d", totalEvolves), 0, Color3.fromRGB(200, 200, 200), false)
            end)
            Rayfield:Notify({
                Title = "✅ Evolução realizada",
                Content = string.format("Total: %d", totalEvolves),
                Duration = 2
            })
        else
            Rayfield:Notify({
                Title = "❌ Erro na Evolução",
                Content = "Remote pode não estar disponível",
                Duration = 3
            })
        end
    end,
})

local ButtonEvolveBatch = TabEvolution:CreateButton({
    Name = string.format("✨✨ Evoluir %dx (lote)", evolveConcurrent),
    Callback = function()
        fireEvolveConcurrent(evolveConcurrent)
        pcall(function()
            evolveStatusLabel:Set(string.format("✨ Evoluções: %d | Lote: %d", totalEvolves, evolveConcurrent), 0, Color3.fromRGB(255, 180, 0), false)
            totalEvolveLabel:Set(string.format("Total Evoluções: %d", totalEvolves), 0, Color3.fromRGB(200, 200, 200), false)
        end)
        Rayfield:Notify({
            Title = "✅ Lote Evolution enviado",
            Content = string.format("%dx chamadas (total: %d)", evolveConcurrent, totalEvolves),
            Duration = 2
        })
    end,
})

local ButtonResetEvolve = TabEvolution:CreateButton({
    Name = "🔄 Resetar contador Evolution",
    Callback = function()
        totalEvolves = 0
        pcall(function()
            totalEvolveLabel:Set("Total Evoluções: 0", 0, Color3.fromRGB(200, 200, 200), false)
            evolveStatusLabel:Set("⏸️ Evolution Parado", 0, Color3.fromRGB(255, 255, 0), false)
        end)
        Rayfield:Notify({
            Title = "🔄 Contador resetado",
            Content = "Total: 0 evoluções",
            Duration = 2
        })
    end,
})

-- ═══════════════════════════════════════════════════════════════════
-- TAB 4: TELEPORT
-- ═══════════════════════════════════════════════════════════════════

local TabTeleport = Window:CreateTab("Teleport", "map-pin")
local SectionTeleport = TabTeleport:CreateSection("📍 Teleporte para Wins.14")

local teleportLabel = TabTeleport:CreateLabel(
    "📍 Model: Workspace.Wins[\"14\"]",
    0,
    Color3.fromRGB(100, 200, 255),
    false
)

local ButtonTeleport = TabTeleport:CreateButton({
    Name = "🚀 Teleportar para Wins.14",
    Callback = function()
        local success, err = pcall(function()
            local wins = Workspace:WaitForChild("Wins", 5)
            if wins then
                local model14 = wins:FindFirstChild("14")
                if model14 then
                    -- Model criado com Instance.new, usa WorldPivot
                    local cf = model14:GetPivot()
                    if cf then
                        local player = game:GetService("Players").LocalPlayer
                        local char = player.Character or player.CharacterAdded:Wait()
                        local root = char:WaitForChild("HumanoidRootPart")
                        root.CFrame = cf * CFrame.new(0, 5, 0)
                        Rayfield:Notify({
                            Title = "✅ Teleportado!",
                            Content = "Você foi teleportado para Wins.14",
                            Duration = 3
                        })
                    else
                        Rayfield:Notify({
                            Title = "❌ Erro",
                            Content = "Model 14 não tem WorldPivot",
                            Duration = 4
                        })
                    end
                else
                    Rayfield:Notify({
                        Title = "❌ Erro",
                        Content = "Wins.14 não encontrado",
                        Duration = 4
                    })
                end
            else
                Rayfield:Notify({
                    Title = "❌ Erro",
                    Content = "Wins não encontrado no Workspace",
                    Duration = 4
                })
            end
        end)
        if not success then
            Rayfield:Notify({
                Title = "❌ Erro no teleporte",
                Content = tostring(err),
                Duration = 4
            })
        end
    end,
})

local DividerTeleport1 = TabTeleport:CreateDivider()
local SectionTeleportInfo = TabTeleport:CreateSection("ℹ️ Info")

local ParagraphTeleport = TabTeleport:CreateParagraph({
    Title = "Teleporte para Wins.14",
    Content = [[Teleporta seu personagem para o modelo
Workspace.Wins["14"].

O modelo é criado com Instance.new
e usa WorldPivot como referência
de posição (7981, 202.75, 480).]]
})

-- ═══════════════════════════════════════════════════════════════════
-- TAB 5: INFO
-- ═══════════════════════════════════════════════════════════════════

local TabInfo = Window:CreateTab("Info", "info")

local ParagraphInfo = TabInfo:CreateParagraph({
    Title = "Slim Hub — feito por chad",
    Content = [[Quatro ferramentas em um hub:


📈 Auto XP (Flow #25)
  - Remote: AddSpeedRemoteEvent
  - Controller: SpeedClient.handleStep
  - Efeito: XP +1 por disparo
  - Delay: 0.05s ~ 5s | Lote: 1~1000x

♻️ Auto Rebirth (Flow #1492)
  - Remote: RebirthRemoteEvent
  - Controller: RebirthClient
  - Efeito: Rebirth +1 (Speed reseta)
  - Delay: 0.1s ~ 10s | Lote: 1~100x

✨ Auto Evolution (Flow #163)
  - Remote: EvolutionRemoteEvent
  - Controller: EvolutionClient
  - Args: {Action = "Evolve"}
  - Delay: 0.1s ~ 10s | Lote: 1~100x

📍 Teleport para Wins.14
  - Workspace: Workspace.Wins["14"]
  - Teleporta automaticamente para o modelo

Use as abas para configurar e ativar.]]
})

-- // ═══ FINAL ═══
Rayfield:LoadConfiguration()

Rayfield:Notify({
    Title = "🚀 Slim Hub Carregado!",
    Content = "feito por chad — 5 abas disponíveis",
    Duration = 5
})