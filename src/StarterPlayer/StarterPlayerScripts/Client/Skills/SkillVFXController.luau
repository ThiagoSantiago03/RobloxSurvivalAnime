--!strict
-- SkillVFXController.luau
-- Roteador modular (Trilha B) para VFX 3D dedicados de habilidades vindos de "Animações de skills/".
-- Escuta o RemoteEvent existente "AutoCastVFX" (sem alterar arquivos LOCKED da Trilha A como AutoCastService ou AutoCastVFXController).
--
-- COMO ADICIONAR NOVAS SKILLS DE PERSONAGENS FUTUROS (Goku, Naruto, etc.):
--   1) Importe o módulo da skill em ReplicatedStorage.SkillVFX.<Personagem>.<NomeSkill>
--   2) Registre a skill abaixo na tabela SKILL_HANDLERS usando exatamente o `skillName` definido em CardCatalog.luau.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local SkillVFXFolder = ReplicatedStorage:WaitForChild("SkillVFX")
local LuffyGatling = require(SkillVFXFolder:WaitForChild("Luffy"):WaitForChild("Gatling"))
local TanjiroSunBreathing = require(SkillVFXFolder:WaitForChild("Tanjiro"):WaitForChild("SunBreathing"))

local SkillVFXController = {}

local MAX_ORIGIN_MATCH_STUDS = 16
local MAX_VISIBLE_DISTANCE_STUDS = 190
local LOW_QUALITY_DISTANCE_STUDS = 75
local GATLING_AUDIO_COOLDOWN_SEC = 4.2
local GATLING_BURST_DURATION_SEC = 4.0
local SUN_AUDIO_COOLDOWN_SEC = 5.0

local activeGatlingByChar: { [Model]: LuffyGatling.GatlingHandle } = setmetatable({}, { __mode = "k" }) :: any
local activeSunByChar: { [Model]: TanjiroSunBreathing.SunBreathingHandle } = setmetatable({}, { __mode = "k" }) :: any
local lastGatlingSoundByChar: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local lastSunSoundByChar: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local initialized = false

local function getViewerPosition(): Vector3?
	local localPlayer = Players.LocalPlayer
	local localChar = if localPlayer then localPlayer.Character else nil
	local localRoot = if localChar then localChar:FindFirstChild("HumanoidRootPart") else nil
	if localRoot and localRoot:IsA("BasePart") then
		return localRoot.Position
	end
	local cam = Workspace.CurrentCamera
	return if cam then cam.CFrame.Position else nil
end

local function findCasterFromOrigin(origin: Vector3): (Player?, Model?, BasePart?)
	local bestPlayer: Player? = nil
	local bestChar: Model? = nil
	local bestRoot: BasePart? = nil
	local bestDist = MAX_ORIGIN_MATCH_STUDS

	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if char and root and root:IsA("BasePart") and hum and hum.Health > 0 then
			local d = (root.Position - origin).Magnitude
			-- Em caso de empate muito próximo, prioriza o jogador local
			if plr == Players.LocalPlayer then
				d -= 0.5
			end
			if d <= bestDist then
				bestDist = d
				bestPlayer = plr
				bestChar = char
				bestRoot = root
			end
		end
	end

	return bestPlayer, bestChar, bestRoot
end

local function resolveCasterContext(payload: { [string]: any }): (Model?, boolean, number)
	if typeof(payload.origin) ~= "Vector3" or typeof(payload.target) ~= "Vector3" then
		return nil, false, 0
	end

	local casterPlayer, casterChar, casterRoot = findCasterFromOrigin(payload.origin)
	if not casterChar or not casterRoot then
		return nil, false, 0
	end

	local isLocal = (casterPlayer == Players.LocalPlayer)
	local viewerPos = getViewerPosition()
	local distToViewer = if viewerPos then (casterRoot.Position - viewerPos).Magnitude else 0

	-- Otimização para servidor de 8 bases: ignora VFX 3D pesados de bases muito distantes
	if not isLocal and distToViewer > MAX_VISIBLE_DISTANCE_STUDS then
		return nil, false, distToViewer
	end

	return casterChar, isLocal, distToViewer
end

local function handleGomuGatling(payload: { [string]: any })
	local casterChar, isLocal, distToViewer = resolveCasterContext(payload)
	if not casterChar then
		return
	end

	local existing = activeGatlingByChar[casterChar]
	if existing and not existing.Finished then
		-- Mantém a animação original de 4s sem reiniciar do zero; apenas atualiza a direção do alvo
		existing:RefreshTarget(payload.target)
		return
	end

	local now = os.clock()
	local lastAudioAt = lastGatlingSoundByChar[casterChar] or -999
	local canPlaySound = (now - lastAudioAt) >= GATLING_AUDIO_COOLDOWN_SEC
	if canPlaySound and LuffyGatling.SoundId ~= "" then
		lastGatlingSoundByChar[casterChar] = now
	end

	local handle = LuffyGatling.Play(casterChar, {
		TargetPosition = payload.target,
		Scale = 1,
		LowQuality = (not isLocal) and (distToViewer > LOW_QUALITY_DISTANCE_STUDS),
		SkipIntro = false,
		LoopDuringDuration = false,
		Duration = GATLING_BURST_DURATION_SEC,
		PlaySound = canPlaySound,
	})
	activeGatlingByChar[casterChar] = handle
end

local function handleHinokamiKagura(payload: { [string]: any })
	local casterChar, isLocal, distToViewer = resolveCasterContext(payload)
	if not casterChar then
		return
	end

	-- Mantém a volta completa de 350° (5s) fluindo sem interromper no meio do corte
	local existing = activeSunByChar[casterChar]
	if existing and not existing.Finished then
		return
	end

	local now = os.clock()
	local lastAudioAt = lastSunSoundByChar[casterChar] or -999
	local canPlaySound = (now - lastAudioAt) >= SUN_AUDIO_COOLDOWN_SEC
	if canPlaySound and TanjiroSunBreathing.SoundId ~= "" then
		lastSunSoundByChar[casterChar] = now
	end

	local handle = TanjiroSunBreathing.Play(casterChar, {
		TargetPosition = payload.target,
		Scale = 1,
		LowQuality = (not isLocal) and (distToViewer > LOW_QUALITY_DISTANCE_STUDS),
		PlaySound = canPlaySound,
	})
	activeSunByChar[casterChar] = handle
end

-- Tabela extensível de handlers por `skillName` (ver ReplicatedStorage.Shared.Config.CardCatalog)
local SKILL_HANDLERS: { [string]: ({ [string]: any }) -> () } = {
	["Gomu Gatling"] = handleGomuGatling,
	["Hinokami Kagura"] = handleHinokamiKagura,
}

local function cancelCharacterSkills(char: Model)
	local gatling = activeGatlingByChar[char]
	if gatling and not gatling.Finished then
		gatling:Cancel()
	end
	activeGatlingByChar[char] = nil

	local sun = activeSunByChar[char]
	if sun and not sun.Finished then
		sun:Cancel()
	end
	activeSunByChar[char] = nil
end

local function cancelLocalActiveSkills()
	local localPlayer = Players.LocalPlayer
	local char = if localPlayer then localPlayer.Character else nil
	if char then
		cancelCharacterSkills(char)
	end
end

function SkillVFXController.Init()
	if initialized then
		return
	end
	initialized = true

	Remotes.GetEvent("AutoCastVFX").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local skillName = payload.skillName
		if typeof(skillName) ~= "string" then
			return
		end
		local handler = SKILL_HANDLERS[skillName]
		if handler then
			handler(payload)
		end
	end)

	Remotes.GetEvent("RunStateChanged").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) == "table" and payload.active == false then
			cancelLocalActiveSkills()
		end
	end)

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		localPlayer.CharacterRemoving:Connect(function(oldChar: Model)
			cancelCharacterSkills(oldChar)
		end)
	end
end

return SkillVFXController
