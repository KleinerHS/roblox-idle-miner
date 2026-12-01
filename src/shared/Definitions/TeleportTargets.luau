--!strict
-- Ziele des Teleporters (Gamepass, D-139): alle Läden und die eigene Base. Reihenfolge = Menü.
-- Shop = Schlüssel in LayoutConfig, Distance = Abstand vor der Ladenfront (Studs).

export type TeleportTarget = { Id: string, Title: string, Color: Color3, Shop: string?, Distance: number? }

local list: { TeleportTarget } = {
	{ Id = "base", Title = "MY BASE", Color = Color3.fromRGB(64, 190, 110) },
	{ Id = "equipment", Title = "PICKAXES & BACKPACKS", Color = Color3.fromRGB(44, 110, 220), Shop = "EquipmentShop", Distance = 9 },
	{ Id = "machine", Title = "DRILLS & MACHINES", Color = Color3.fromRGB(240, 130, 40), Shop = "MachineShop", Distance = 9 },
	{ Id = "vehicle", Title = "CARS", Color = Color3.fromRGB(226, 60, 70), Shop = "VehicleShop", Distance = 9 },
	{ Id = "truck", Title = "TRUCKS", Color = Color3.fromRGB(236, 176, 40), Shop = "TruckShop", Distance = 9 },
	{ Id = "robux", Title = "ROBUX SHOP", Color = Color3.fromRGB(148, 92, 236) },
}

local byId: { [string]: TeleportTarget } = {}
for _, t in list do
	byId[t.Id] = t
end

return table.freeze({ List = table.freeze(list), ById = table.freeze(byId) })
