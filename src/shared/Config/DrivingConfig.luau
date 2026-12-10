--!strict
-- Einfache Fahrphysik (D-168, Felix 2026-12-10: „die Fahrphysik ist viel zu unclean und
-- kompliziert … die Autos brauchen keine besonderen Kleinheiten, sie müssen nur gut funktionieren“).
--
-- Statt A-Chassis (echte Räder, Federn, Getriebe) ist jedes Fahrzeug ein unsichtbarer Block
-- ("Chassis"), an dem Karosserie und Radoptik fest hängen. Vier Bodenfühler (Raycasts) halten ihn
-- auf fester Höhe und richten ihn an Steigungen aus; Gas/Bremse/Lenkung setzen direkt die
-- Geschwindigkeit und Richtung (LinearVelocity + AlignOrientation). Gerechnet wird auf dem Client
-- des Fahrers (SimpleDriveController), der Server baut nur und verteilt den Netzwerkbesitz.
-- Höchstgeschwindigkeit und Beschleunigung je Fahrzeug stehen in Definitions/Vehicles.luau.

local DrivingConfig = {
	-- Umschalter: true = neue einfache Physik, false = wieder A-Chassis wie bis 0.86.6.
	-- Gilt seit D-169 auch für Lastzüge (Anhänger folgen rechnerisch, SimpleDriveController).
	SimpleDrive = true,

	-- Beschleunigung in Studs/s² bei Vehicles.Acceleration = 1
	Accel = 24,
	-- Bremsen (S gegen die Fahrtrichtung) in Studs/s²
	Brake = 80,
	-- Ausrollen ohne Gas in Studs/s²
	Coast = 10,
	-- Rückwärts: Anteil der Höchstgeschwindigkeit, Anteil der Beschleunigung
	ReverseSpeedFactor = 0.4,
	ReverseAccelFactor = 0.7,
	-- Lenkeinschlag (Grad) langsam bzw. bei Höchstgeschwindigkeit
	SteerSlow = 38,
	SteerFast = 13,
	-- wie schnell die Lenkung der Taste folgt (1/s)
	SteerResponse = 7,

	-- Bodenfühler: Federsteife (1/s), Grenzen der Höhenkorrektur (Studs/s), Reichweite unter
	-- der Sollhöhe (Studs) – darüber hinaus fliegt das Fahrzeug (Schwerkraft)
	HoverStiffness = 10,
	HoverMaxUp = 30,
	HoverMaxDown = 40,
	ProbeExtra = 3,
	-- steiler als das gilt nicht mehr als Fahrbahn (Kosinus des Winkels, 0.5 = 60°)
	MinGroundUp = 0.5,

	-- Antriebskraft als Vielfaches der Gewichtskraft (begrenzt das Schieben gegen Wände)
	ForceFactor = 4,
	-- Ausrichtung: Ansprechzeit (größer = straffer)
	AlignResponsiveness = 30,
}

return table.freeze(DrivingConfig)
