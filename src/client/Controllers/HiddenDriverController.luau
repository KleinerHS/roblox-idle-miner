--!strict
-- Fahrer in Autos unsichtbar (Felix 2026-12-10, D-166: „bei vielen Autos am besten sieht man den
-- Spieler einfach gar nicht, da man ja eh in alle Autos nicht reinschauen kann“). Bei vielen
-- Modellen ragt der Avatar durchs Dach. Wer in einem Fahrzeug (Model mit Attribut VehicleId) sitzt,
-- wird auf jedem Client ausgeblendet (LocalTransparencyModifier, auch Accessoires und Gesicht).
-- Der Gabelstapler ist offen und hat keine VehicleId – dort bleibt man sichtbar.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local HiddenDriverController = {}

local hidden: { [Model]: boolean } = {}

local function inVehicle(character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local node: Instance? = seat
	while node and node ~= workspace do
		if node:GetAttribute("VehicleId") ~= nil then
			return true
		end
		node = node.Parent
	end
	return false
end

local function setHidden(character: Model, value: number)
	for _, d in character:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = value
		end
	end
end

local function update()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			if inVehicle(character) then
				-- jedes Bild setzen: das Kamera-Skript setzt den Wert für den eigenen Charakter sonst zurück
				setHidden(character, 1)
				hidden[character] = true
			elseif hidden[character] then
				setHidden(character, 0)
				hidden[character] = nil
			end
		end
	end
	for character in hidden do
		if not character.Parent then
			hidden[character] = nil
		end
	end
end

function HiddenDriverController.Init() end

function HiddenDriverController.Start()
	RunService:BindToRenderStep("HiddenDriver", Enum.RenderPriority.Camera.Value + 1, update)
end

return HiddenDriverController
