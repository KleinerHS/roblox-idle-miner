# Implementation Status

## Version 0.87.1 (2026-12-10) – Lastzüge auf einfacher Fahrphysik, Anhänger folgen rechnerisch (D-169)

| System | Dateien | Status |
|---|---|---|
| Zugmaschinen der Lastzüge mit der einfachen Physik (kein Wegrutschen/Ausbrechen mehr) | `VehicleService.luau`, `VehicleModelBuilder.luau` | TESTING_REQUIRED |
| Anhänger ohne Gelenk-/Radphysik: Zapfen exakt auf der Kupplung (Mitte), Achse wird nachgezogen, Höhe aus Bodenfühler, Knickwinkel max. 75°; ohne Kollision | `TrailerBuilder.luau` (buildSimple), `SimpleDriveController.luau` | TESTING_REQUIRED |

Nur Rojo-Build plus Bau-Probe in Studio (Edit), von Claude nicht im Spiel getestet.

## Version 0.87.0 (2026-12-10) – Einfache Fahrphysik für Autos und LKW, Schritt a (D-168)

| System | Dateien | Status |
|---|---|---|
| Neue einfache Fahrphysik: unsichtbarer Block, 4 Bodenfühler, direkte Geschwindigkeit und Lenkung; Werte in DrivingConfig, Umschalter `SimpleDrive` | `DrivingConfig.luau` (neu), `SimpleDriveController.luau` (neu), `VehicleModelBuilder.luau` (buildSimple), `VehicleService.luau` | TESTING_REQUIRED |
| Geparkt verankert, beim Einsteigen Physik an den Fahrer; sitzender Fahrer kollidiert mit nichts | `VehicleService.luau` | TESTING_REQUIRED |
| Radoptik dreht und lenkt (alle Fahrzeuge mit neuer Physik); kein Tacho | `SimpleDriveController.luau`, `DrivingController.luau` | TESTING_REQUIRED |
| Lastzüge fahren vorerst weiter mit A-Chassis (Schritt b) | – | offen |

Sicherung vorher: Git-Tag `backup/vor-fahrphysik-2026-12-10`, Place-Version 469 („Backup vor neuer Fahrphysik“). Nur Rojo-Build plus Bau-Probe in Studio (Edit), von Claude nicht im Spiel getestet.

## Version 0.86.6 (2026-12-10) – Lastzüge im LKW-Laden kaufbar (D-167)

| System | Dateien | Status |
|---|---|---|
| Tipper Road Train (Level 65, $20 Mio.) und Grain Road Train (Level 80, $190 Mio.) im LKW-Laden freigegeben | `Vehicles.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.86.5 (2026-12-10) – Fahrer im Auto unsichtbar (D-166)

| System | Dateien | Status |
|---|---|---|
| Spieler in einem Fahrzeug werden auf allen Clients ausgeblendet (Körper, Accessoires, Gesicht); Gabelstapler ausgenommen | `HiddenDriverController.luau` (neu), `Bootstrap.client.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.86.4 (2026-12-10) – Fix: Kopf der Bestenbüste über die Map gezogen (D-165)

| System | Dateien | Status |
|---|---|---|
| Büste: nur Oberkörper verankert, Kopf/Arme/Accessoires bleiben an ihren Gelenken | `TopPlayerService.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.86.3 (2026-12-10) – Gabelstapler etwas schneller (D-164)

| System | Dateien | Status |
|---|---|---|
| Höchstgeschwindigkeit vorwärts 19 statt 16 Studs/s, rückwärts 10 statt 8 | `ForkliftService.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.86.2 (2026-12-10) – Gabelstapler: Hecklenkung, drehende Räder, Lenkrad (D-163)

| System | Dateien | Status |
|---|---|---|
| Hinterräder lenken ein (bis 35°), alle Räder drehen passend zur Geschwindigkeit, Lenkrad dreht mit | `ForkliftController.luau` (neu), `ForkliftService.luau` (Motor6D), `Bootstrap.client.luau` | TESTING_REQUIRED |
| Lenkrad sitzt senkrecht auf der Lenksäule, zum Fahrer geneigt (vorher nach vorne gekippt) | `ForkliftService.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.86.1 (2026-12-10) – Fix: Gabelstapler nicht fahrbar (D-162)

| System | Dateien | Status |
|---|---|---|
| Fahrbar ist nur der eine Gabelstapler in der Lagerhalle; Erkennung über Name + Sitz im Lagergebäude, damit auch der Stapler aus dem Studio-Layout (HallLayout) erkannt wird | `ForkliftService.luau`, `ForkliftBuilder.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.86.0 (2026-12-09) – Gabelstapler fahrbar (D-161)

| System | Dateien | Status |
|---|---|---|
| Alle Gabelstapler auf den Plots (Halle und gekaufte Deko) fahrbar: F zum Einsteigen, WASD, nur Plot-Besitzer, keine Spielfunktion | `ForkliftService.luau` (neu), `ForkliftBuilder.luau` (Tag), `Bootstrap.server.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.85.7 (2026-12-09) – Lagerliste scrollbar (D-160)

| System | Dateien | Status |
|---|---|---|
| Lagerfenster: Materialliste wird bis 330 px hoch, danach scrollt sie (Mausrad/Wischen, Scrollbalken) statt die Kamera zu zoomen | `StorageController.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.85.6 (2026-12-09) – Seen entfernt (D-159)

| System | Dateien | Status |
|---|---|---|
| Die drei Seen zwischen den Plots entfernt, dort stehen jetzt Bäume/Wiese | `LayoutConfig.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.85.5 (2026-12-09) – Stärkere Bremsen für alle Fahrzeuge (D-158)

| System | Dateien | Status |
|---|---|---|
| Bremskraft aller 20 A-Chassis-Tunes verdoppelt, Bremse greift schneller (BrakeAccel mind. 0,3) | Place: `ServerStorage.Vendor.AChassis.Tunes` (Backup `assets/AChassis.rbxm`) | TESTING_REQUIRED |
| Anhängerbremse der Lastzüge doppelt so stark | `TrailerBuilder.luau` | TESTING_REQUIRED |

Place in Studio geändert, muss von Felix gespeichert/veröffentlicht werden. Nicht im Spiel getestet.

## Version 0.85.4 (2026-12-09) – Beladen auch während der Fahrt (D-157, ersetzt D-156)

| System | Dateien | Status |
|---|---|---|
| Verladeturm lädt ohne Stillstand, sobald die Ladefläche im Feld unter dem Rüssel ist; Anzeige „Drive under the chute“ | `LoadingService.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.85.3 (2026-12-09) – Fix: Verladeturm lädt beim Fahren (D-156)

| System | Dateien | Status |
|---|---|---|
| Beladen nur, wenn das Fahrzeug 0,3 s ununterbrochen langsamer als 2 Studs/s ist (D-149 hatte 4 Studs/s ohne Wartezeit) | `LoadingService.luau` | ersetzt durch D-157 |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.85.2 (2026-12-09) – Elevator: viele kleine, bezahlbare Stufen (D-155)

| System | Dateien | Status |
|---|---|---|
| Elevator-Kapazität in 29 statt 10 Stufen: $90 … $32 Mio. (vorher bis $130 Mio.), Endkapazität 2.400 statt 2.200 Erz/Fahrt | `BalanceConfig.luau` | TESTING_REQUIRED |

Werte sind Vorschläge (TODO_BALANCE). Bereits gekaufte Kapazität bleibt; die nächste Stufe ist die erste mit mehr Kapazität. Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.85.1 (2026-12-06) – Nach „Spawn“ im Laden direkt im Auto (D-154)

| System | Dateien | Status |
|---|---|---|
| „Spawn“ im Autohaus/LKW-Laden setzt den Spieler ans Steuer und schließt den Laden | `VehicleService.luau`, `ShopController.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.85.0 (2026-12-06) – „Best company in town“ über der Mitte (D-153)

| System | Dateien | Status |
|---|---|---|
| Büste (Kopf und Schultern) des besten Spielers auf dem Server schwebt 72 Studs über der Mitte, 9-fach groß, dreht sich langsam | `TopPlayerService.luau` (neu), `PlotMarkerController.luau`, `Bootstrap.server.luau` | TESTING_REQUIRED |
| Darunter Firmenname und „Best company in town“ | `TopPlayerService.luau` | TESTING_REQUIRED |

Bester = Prestige, dann Mining-Level, dann Geld; nur Spieler mit Firma; Prüfung alle 10 s. Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.84.5 (2026-12-06) – „SELL“ über der Mitte (D-152)

| System | Dateien | Status |
|---|---|---|
| Großes grünes „SELL ▼“ 110 Studs über der Map-Mitte, nur oben, verschwindet näher als 320 Studs zur Mitte | `PlotMarkerController.luau`, `Strings.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.84.4 (2026-12-06) – „YOUR PLOT“ über dem eigenen Plot (D-151)

| System | Dateien | Status |
|---|---|---|
| Großes goldenes „YOUR PLOT ▼“ hoch über der eigenen Halle, nur für den Besitzer, durch Wände sichtbar, in der Mine aus | `PlotMarkerController.luau` (neu), `Bootstrap.client.luau`, `Strings.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.84.3 (2026-12-06) – Schmelzer später in den Aufgaben (D-150)

| System | Dateien | Status |
|---|---|---|
| Neue Aufgaben zwischen Drill und Schmelzer: Mine 04, Copper Prospector, Gold-Hacke, 8 Miner, Bronze Drill Pack | `Quests.luau`, `BalanceConfig.luau` | TESTING_REQUIRED |

Belohnungen der neuen Aufgaben sind Vorschläge (TODO_BALANCE). Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.84.2 (2026-12-06) – Größerer Ladebereich, Rüssel reagiert schneller (D-149)

| System | Dateien | Status |
|---|---|---|
| Ladebereich größer: Toleranz längs ±6 (vorher 2,5), quer ±5 (vorher 2) Studs; leuchtendes Feld 24 × 18 (vorher 14 × 14) | `LoadingService.luau`, `GarageTemplate.luau` | TESTING_REQUIRED |
| Schnellere Reaktion: Takt 0,2 s (vorher 0,5), „steht“ unter 4 Studs/s (vorher 2), Rüssel fährt in 0,35 s aus (vorher 0,8) | `LoadingService.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.84.1 (2026-12-06) – Verladestelle deutlicher (D-148)

| System | Dateien | Status |
|---|---|---|
| Ladefeld unter dem Rüssel leuchtet (Rahmen und Fläche), Farbe je Zustand, Schrift „LOAD HERE“ | `GarageTemplate.luau` | TESTING_REQUIRED |
| Schild „Vehicle loading · Drive in here ▼“ über der Einfahrt der Verladestraße | `GarageTemplate.luau` | TESTING_REQUIRED |
| Anzeige im Leerlauf „Drive under the chute & stop“ statt „Ready“ | `LoadingService.luau` | TESTING_REQUIRED |
| Wegweiser beim Fahren mit freier Ladefläche: zur Einfahrt, dann zum Ladefeld | `QuestController.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet.

## Version 0.84.0 (2026-12-05) – Aufgabenbalken, Lager früher (D-147)

| System | Dateien | Status |
|---|---|---|
| Aufgabenbalken oben mittig (Aufgabe, Fortschritt, Belohnung), serverseitig bestimmt | `Quests.luau`, `QuestService.luau`, `QuestController.luau`, `SellingService.luau`, `BalanceConfig.luau`, `Types.luau`, `Strings.luau` | TESTING_REQUIRED |
| Wegweiser (Punktspur und Pfeil zum Ziel) | `QuestController.luau` | TESTING_REQUIRED |
| Lager direkt nach dem Elevator ($150, Level 1), Miner früh | `BuildSteps.luau` | TESTING_REQUIRED |
| Minen-Anzeige und Meldungen unter den Balken verschoben | `ElevatorController.luau`, `NotificationController.luau` | TESTING_REQUIRED |

Nur Rojo-Build, von Claude nicht im Spiel getestet. Felix 2026-12-05: „jo passt“ (Belohnungen bestätigt, kein Einklappen); Status bleibt TESTING_REQUIRED, bis Felix den Ablauf im Spiel bestätigt.

## Version 0.83.1 (2026-12-03) – Kein „Slow down“ beim schnellen Klicken (D-146)

| System | Dateien | Status |
|---|---|---|
| Remote-Grenzen mind. 20/s, Ablehnung ohne Meldung | `RemoteService.luau`, `NotificationController.luau`, `Strings.luau`, `Remotes.luau` | TESTING_REQUIRED |

Nur Rojo-Build, nicht im Spiel getestet.

## Version 0.83.0 (2026-12-03) – Hacken im Inventar wechseln (D-145)

| System | Dateien | Status |
|---|---|---|
| Normale Hacke und alle Robux-Hacken als eigene Werkzeuge, Wechsel durch In-die-Hand-Nehmen | `MiningService.luau`, `ToolBuilder.luau`, `MiningController.luau` | TESTING_REQUIRED |

Nur Rojo-Build, nicht im Spiel getestet.

## Version 0.82.0 (2026-12-03) – Belohnungsbalken zählt echte Käufe (D-144)

| System | Dateien | Status |
|---|---|---|
| Robux-Ausgaben zählen (Geldpakete, Gamepässe), Stufen automatisch vergeben, Drill MK14 bleibt bei Prestige | `RobuxSpendService.luau` (neu), `RobuxService.luau`, `DataService.luau`, `PrestigeService.luau`, `Types.luau` | TESTING_REQUIRED |
| Balken zeigt echten Stand | `RobuxShopController.luau`, `RobuxShopView.luau`, `Strings.luau` | TESTING_REQUIRED |
| Verkauf der Geldpakete bei Roblox | Open Cloud | IMPLEMENTED (seit 2026-12-03 im Verkauf) |

Nur Rojo-Build, nicht im Spiel getestet.

## Version 0.81.0 (2026-12-03) – Geldpakete kaufbar, Anhänger-Teile ersetzt (D-143)

| System | Dateien | Status |
|---|---|---|
| Geldpakete kaufen (ProcessReceipt, keine doppelte Gutschrift, Gutschrift erst nach Speichern) | `RobuxService.luau`, `DataService.luau` (`SaveAndWait`), `RobuxProducts.luau`, `Types.luau`, `RobuxShopView.luau`, `Strings.luau` | TESTING_REQUIRED |
| Verkauf der Developer Products bei Roblox | Open Cloud | IMPLEMENTED (seit 2026-12-03 im Verkauf) |
| Anhänger Roadtrain/Hauler: 7 Träger ersetzt, 2 Flaggen entfernt (Studio-Warnung „7 Objekte weisen Probleme auf“) | Studio `VehicleBodies`, `assets/VehicleBodies.rbxm` | TESTING_REQUIRED |

Nur Rojo-Build, nicht im Spiel getestet.

## Version 0.80.0 (2026-12-03) – Robux-Gegenstände (D-142)

| System | Dateien | Status |
|---|---|---|
| Vergabe bei Pass-Besitz (Kauf, Beitritt, Prestige) | `RobuxItemService.luau` (neu), `PrestigeService.luau`, `RobuxProducts.luau` | TESTING_REQUIRED |
| Huckleberry's Pickaxe (Glück ×5) und Drill Pickaxe (doppelte Menge) | `Pickaxes.luau`, `RareDropLogic.luau`, `MiningService.luau`, `ShopService.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Black Hole Backpack, unendlich, Anzeige ∞ | `Backpacks.luau`, `BackpackHudController.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Futonen Drill, doppelte Produktion, eigenes Modell im Slot | `Drills.luau`, `DrillModelBuilder.luau`, `DrillSlotController.luau` | TESTING_REQUIRED |
| Hypercar schnellstes Auto | `Vehicles.luau`, Studio `Tunes/vehicle_hypercar` | TESTING_REQUIRED |
| Verkauf der fünf Pässe bei Roblox | Open Cloud | IMPLEMENTED (seit 2026-12-03 im Verkauf) |

Nur Rojo-Build, nicht im Spiel getestet.

## Version 0.79.3 (2026-12-02) – Gamepässe angelegt (D-141)

| System | Dateien | Status |
|---|---|---|
| Kauf Auto Sell, Auto Clicker, Teleporter mit echten Gamepass-IDs | `RobuxProducts.luau` | TESTING_REQUIRED (vorher BLOCKED) |
| Übrige Artikel bei Roblox angelegt, nicht im Verkauf | `RobuxProducts.luau` (IDs als Kommentar) | Kauf/Wirkung noch nicht gebaut |

## Version 0.79.2 (2026-12-01) – Preise für $10.000.000 und Futonen Drill, BUG-023

| System | Dateien | Status |
|---|---|---|
| Futonen Drill im Robux-Shop nicht mehr abgeschnitten (BUG-023) | `RobuxShopView.luau` | TESTING_REQUIRED |
| Preise: $10.000.000 = 600, Futonen Drill = 600 Robux | `RobuxProducts.luau` | TESTING_REQUIRED |

## Version 0.79.1 (2026-12-01) – Preise im Robux-Shop (D-140)

| System | Dateien | Status |
|---|---|---|
| Preise für Hypercar, Hacken, Rucksack und Geld; neues Paket $100.000.000 | `RobuxProducts.luau`, `RobuxShopView.luau`, `RobuxIcon.luau` | TESTING_REQUIRED |
| Kauf und Wirkung dieser Artikel | – | noch nicht gebaut |

Nur Rojo-Build, in Studio nicht getestet. Preis für $10.000.000 und Futonen Drill offen.

## Version 0.79.0 (2026-12-01) – Teleporter für 100 Robux (D-139)

| System | Dateien | Status |
|---|---|---|
| Werkzeug „Teleporter“ mit Menü: alle Läden und eigene Base | `TeleporterService.luau`, `TeleporterController.luau`, `TeleporterTool.luau`, `TeleportTargets.luau` (neu), `ElevatorService.luau`, `RobuxService.luau`, `MiningController.luau` | TESTING_REQUIRED |
| Kauf des Gamepasses | `RobuxProducts.luau` (`GamePassId` = 0) | BLOCKED (Felix muss den Gamepass anlegen und die ID nennen) |

Nur Rojo-Build, in Studio nicht getestet. Test ohne Pass: Attribut `TestRobux` = true an ServerStorage (nur in Studio, danach entfernen).

## Version 0.78.0 (2026-12-01) – Auto Clicker für 50 Robux (D-138)

| System | Dateien | Status |
|---|---|---|
| Auto Clicker: baut im Stehen am Mining-Slot von selbst ab, ON/OFF im Robux-Menü | `MiningController.luau`, `RobuxService.luau`, `RobuxShopController.luau`, `Remotes.luau`, `Types.luau` | TESTING_REQUIRED |
| Kauf des Gamepasses | `RobuxProducts.luau` (`GamePassId` = 0) | BLOCKED (Felix muss den Gamepass anlegen und die ID nennen) |

Nur Rojo-Build, in Studio nicht getestet. Test ohne Pass: Attribut `TestRobux` = true an ServerStorage (ersetzt `TestAutoSell`, schaltet beide Pässe frei, nur in Studio, danach entfernen).

## Version 0.77.0 (2026-12-01) – Auto Sell für 150 Robux (D-137)

| System | Dateien | Status |
|---|---|---|
| Auto Sell: Rucksack wird jede Sekunde verkauft, ON/OFF im Robux-Menü | `RobuxService.luau` (neu), `SellingService.luau`, `RobuxShopController.luau`, `RobuxShopView.luau`, `Remotes.luau`, `Types.luau`, `Strings.luau` | TESTING_REQUIRED |
| Kauf des Gamepasses | `RobuxProducts.luau` (`GamePassId` = 0) | BLOCKED (Felix muss den Gamepass anlegen und die ID nennen) |

Nur Rojo-Build, in Studio nicht getestet. Vor echten Käufen Test nötig (Freigabe von Felix angefragt). Test ohne Pass: Attribut `TestAutoSell` = true an ServerStorage (wirkt nur in Studio, danach entfernen).

## Version 0.76.3 (2026-12-01) – Dritte Stufe im Belohnungsbalken (D-136)

| System | Dateien | Status |
|---|---|---|
| 280 Robux → $500,000 (nur Oberfläche) | `RobuxProducts.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.76.2 (2026-12-01) – Geschenkter Drill bleibt beim Prestige (D-136)

| System | Dateien | Status |
|---|---|---|
| Belohnung Drill MK14 als prestigefest markiert (Umsetzung folgt mit der Vergabe) | `RobuxProducts.luau` | IMPLEMENTED (nur Daten) |

Nur Rojo-Build, in Studio nicht getestet.

## Version 0.76.1 (2026-12-01) – Zweite Stufe im Belohnungsbalken (D-136)

| System | Dateien | Status |
|---|---|---|
| 120 Robux → Drill MK14; alle Stufen als Geschenke auf dem Balken (nur Oberfläche) | `RobuxProducts.luau`, `RobuxShopView.luau`, `Strings.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.76.0 (2026-12-01) – Belohnungsbalken im Robux-Menü, nur Oberfläche (D-136)

| System | Dateien | Status |
|---|---|---|
| Balken oben im Menü: 20 Robux → $80,000, steht bis zu den Käufen auf 0 | `RobuxProducts.luau`, `RobuxShopView.luau`, `RobuxIcon.luau`, `Strings.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.75.4 (2026-12-01) – Modernere Symbole bei HELPERS (D-135)

| System | Dateien | Status |
|---|---|---|
| Neue Symbole für Auto Sell, Auto Clicker und Teleporter | `RobuxIcon.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.75.3 (2026-12-01) – Echtes Bild vom Hypercar (D-132)

| System | Dateien | Status |
|---|---|---|
| Robux-Menü: Hypercar mit echtem Modell, auch in „Robux UI“, schräg von vorne | `RobuxIcon.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.75.2 (2026-12-01) – Black Hole Backpack mit Felix' Modell (D-134)

| System | Dateien | Status |
|---|---|---|
| GEAR: Black Hole Backpack mit echtem, animiertem Modell; am Rücken tragbar | `assets/BlackHoleBackpack.rbxm`, `default.project.json`, `RobuxProducts.luau`, `RobuxIcon.luau`, `BackpackVisualService.luau` | TESTING_REQUIRED |

Die Verdrahtung lag bereits lokal vor (anderer Assistent) und ist jetzt im Branch. Geprüft: Datei gleich mit Felix' Anhang, beide Skripte gelesen (nur Drehung), Rojo-Build. In Studio nicht getestet (Felix prüft selbst).

## Version 0.75.1 (2026-12-01) – Schreibweise Huckleberry's Pickaxe (D-133)

| System | Dateien | Status |
|---|---|---|
| Robux-Menü: Name „Huckleberry's Pickaxe“ | `RobuxProducts.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst). Preise und Werte kommen ganz am Ende.

## Version 0.75.0 (2026-12-01) – Felix' Modelle im Robux-Menü (D-133)

| System | Dateien | Status |
|---|---|---|
| GEAR: Huckelberrys Pickaxe, Drill Pickaxe (neu) und Futonen Drill mit echten Modellen | `assets/*.rbxm` (3), `default.project.json`, `RobuxProducts.luau`, `RobuxIcon.luau`, `PickaxeModels.luau` | TESTING_REQUIRED |

Die Verdrahtung lag bereits lokal vor (anderer Assistent) und ist jetzt im Branch. Geprüft: Dateien gleich mit Felix' Anhängen, keine Skripte enthalten, Rojo-Build. In Studio nicht getestet (Felix prüft selbst).

## Version 0.74.0 (2026-11-30) – Hypercar nur für Robux, Auto Clicker im Menü (D-132)

| System | Dateien | Status |
|---|---|---|
| Hypercar nicht mehr für Spielgeld (Katalog, Ausstellung, Server) | `Vehicles.luau`, `ShopService.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Robux-Menü: Hypercar mit echtem Modell, Auto Clicker (ohne Funktion) | `RobuxProducts.luau`, `RobuxIcon.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.73.0 (2026-11-30) – Robux-Menü bunt und verspielt (D-131)

| System | Dateien | Status |
|---|---|---|
| Robux-Menü neu gestaltet: Streifentafeln, große Karten, dicke Umrisse, Sprungknöpfe | `RobuxShopView.luau`, `RobuxProducts.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.72.2 (2026-11-30) – Robux-Menü ohne Spieltest ansehen (D-130)

| System | Dateien | Status |
|---|---|---|
| Studio-Plugin: Knopf „Robux UI“ zeigt das Robux-Menü im Bearbeitungsmodus | `plugin/EditPreview.server.luau` (Plugin neu gebaut und installiert), `RobuxShopView.luau` (neu), `RobuxShopController.luau` | TESTING_REQUIRED |

Nur Rojo-Builds (Spiel und Plugin), in Studio nicht getestet (Felix prüft selbst).

## Version 0.72.1 (2026-11-30) – Robux-Menü als eine scrollbare Seite (D-129)

| System | Dateien | Status |
|---|---|---|
| Reiter entfernt, alle Angebote auf einer Seite zum Runterscrollen | `RobuxShopController.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.72.0 (2026-11-30) – Robux-Menü, nur Oberfläche (D-129)

| System | Dateien | Status |
|---|---|---|
| Prompt am Robux-Stand öffnet das Menü mit vier Reitern und 12 Karten, alles „COMING SOON“ | `RobuxProducts.luau`, `RobuxShopController.luau`, `RobuxIcon.luau` (neu), `RobuxStandBuilder.luau`, `Strings.luau`, `Bootstrap.client.luau` | TESTING_REQUIRED |

Nur Rojo-Build, in Studio nicht getestet (Felix prüft selbst).

## Version 0.71.1 (2026-11-30) – Robux-Stand ohne Gems und Ware (D-128)

| System | Dateien | Status |
|---|---|---|
| Alle Edelsteine, Auslage-Kisten und Regal-Schachteln am Robux-Stand entfernt | `RobuxStandBuilder.luau` | TESTING_REQUIRED |

Selbsttest (Edit-Vorschau): 0 Edelsteine, 0 Warenteile, Kasse, Regal und Tresensperre vorhanden, Screenshot von vorne geprüft.

## Version 0.71.0 (2026-11-30) – Robux-Stand, erster Wurf (D-128)

| System | Dateien | Status |
|---|---|---|
| Offener Robux-Stand am großen Parkplatz statt Holzhütte 2 (nur Optik, keine Käufe) | `RobuxStandBuilder.luau` (neu), `CenterBuilder.luau`, `EnvironmentBuilder.luau`, `LayoutConfig.luau` (`RobuxStand`) | TESTING_REQUIRED |

Selbsttest: Edit-Vorschau per Screenshot von vorne und hinten; Vergleich alt/neu: nur die 12 Teile der Hütte fehlen, sonst nichts verschoben. Play (Testprofil): Stand wird gebaut, keine Skriptfehler, Tresen blockiert von vorne, seitlich begehbar. Testmodus danach aus.

## Version 0.70.7 (2026-11-30) – Zaunlücke am früheren Windrad geschlossen (D-127)

| System | Dateien | Status |
|---|---|---|
| Zaun neben dem Autohaus läuft an der Windrad-Stelle durch | `CenterBuilder.luau` | TESTING_REQUIRED |

Selbsttest (Edit): alten und neuen Platz gebaut und verglichen, genau 2 Pfosten und 4 Latten dazu, sonst unverändert, keine Überschneidung. Screenshot geprüft.

## Version 0.70.6 (2026-11-30) – Windrad neben dem Autohaus entfernt (D-127)

| System | Dateien | Status |
|---|---|---|
| Windrad entfernt, übrige Umgebung unverändert | `EnvironmentBuilder.luau`, `LayoutConfig.luau` (Kommentar) | TESTING_REQUIRED |

Selbsttest (Edit): alte und neue Umgebung gebaut und verglichen, 7.742 → 7.724 Teile, es fehlen genau die 18 Windrad-Teile. Screenshot der Stelle geprüft.

## Version 0.70.5 (2026-11-30) – Showroom-Drehteller komplett gedreht (Korrektur D-126)

| System | Dateien | Status |
|---|---|---|
| Beide Drehteller im Drill-Shop samt Drill und Namensschild um 180° gedreht (0.70.4 drehte nur die Drills) | `MachineShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest (Edit-Vorschau): per Screenshot geprüft, Schilder MK5 und MK12 vom Laden aus lesbar, ohne Überschneidung.

## Version 0.70.4 (2026-11-29) – Showroom-Drills im Drill-Shop gedreht (D-126)

| System | Dateien | Status |
|---|---|---|
| Deko-Drills auf den zwei runden Podesten vorne im Drill-Shop um 180° gedreht | `MachineShopBuilder.luau` | TESTING_REQUIRED |

## Version 0.70.3 (2026-11-29) – Runde Kaufknöpfe (D-125)

| System | Dateien | Status |
|---|---|---|
| Claim-Knopf und alle Bau-/Upgrade-/Deko-Knöpfe am Boden rund statt eckig | `PlotService.luau`, `BuildingService.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Claim-Knopf rund (Ø 10), Grundstück per Betreten übernommen; Bau-Knopf „BUILD OFFICE“ rund (Ø 7), per Betreten gekauft, Büro steht. Testmodus danach aus.

## Version 0.70.2 (2026-11-29) – Drill-Manager-Terminal (D-124)

| System | Dateien | Status |
|---|---|---|
| Drill-Manager an jedem Mining-Slot: Terminal mit Bildschirm „DRILL MANAGER“ statt Pfosten, Prompt „Manage Drills“ | `MineShaftBuilder.luau` | TESTING_REQUIRED |

Selbsttest (Edit, Test-Mine aufgebaut): Screenshot des Terminals, beide Terminals schauen zur Raummitte, keine Überschneidung mit anderen Teilen; Test-Mine danach gelöscht.

## Version 0.70.1 (2026-11-29) – Laptop Employees: neuer Minen-Wähler (D-123)

| System | Dateien | Status |
|---|---|---|
| Minen-Auswahl bei den Workern: ‹ / › mit großer Anzeige der Mine + scrollbare Nummern-Leiste, alle Minen erreichbar | `LaptopController.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil, 40 Minen frei): › wechselt zu Mine 02, Chip „20“ wählt Mine 20 (Chromium), Leiste scrollt 20 in die Mitte, Anzeige „20 / 40“. Testmodus danach aus.

## Version 0.70.0 (2026-11-29) – Handel Rucksack ↔ Rucksack, kinderfreundliches Fenster (D-122)

| System | Dateien | Status |
|---|---|---|
| Handel: Materialien aus dem Rucksack in den Rucksack des anderen, max. so viel wie dort Platz ist (Server prüft beim Hinzufügen und vor dem Tausch); keine Drills, kein Lager | `TradeService.luau`, `Result.luau` (`TRADE_NO_ROOM`), `Remotes.luau` | TESTING_REQUIRED |
| Neues, kinderfreundliches Handelsfenster (große Karten YOU GIVE / YOU GET, Rucksack-Kacheln mit +1/+10/ALL, Platz-Anzeige, I'M READY / TRADE!) | `TradeController.luau`, `Strings.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Fenster mit Test-Daten geöffnet und per Screenshot geprüft (Kacheln, READY-Abzeichen, Platz-Anzeige, Countdown). Ein echter Tausch braucht zwei Spieler und ist noch **nicht** getestet (Studio: Test → 2 Spieler starten). Testmodus danach aus.

## Version 0.69.6 (2026-11-29) – Starter-Büro ohne Türrahmen (D-121)

| System | Dateien | Status |
|---|---|---|
| Türrahmen am Starter-Büro (Wellblech-Container) gelöscht, Durchgang = volle Wandöffnung | Place: `HallLayout.Office.StarterHut` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (alte Sicherung minus `DoorFrame`, 5 Objekte; in Studio geladen und verglichen) | TESTING_REQUIRED |

Nachtrag: Felix hat bestätigt, dass er das Lager-Terminal selbst umgebaut hat (Ausgabetisch „DispatchDesk“ mit Laptop, Klemmbrett, Scanner; Prompt unverändert). Die Sicherung `assets/HallLayout.rbxm` enthält jetzt auch diesen Stand (Terminal aus Studio exportiert und eingesetzt; Vergleich mit Studio: nur die 8 Union-Teile von Bett/Stuhl fehlen wie bisher, die das Export-Tool nicht lesen kann).

## Version 0.69.5 (2026-11-29) – Spitzhacke in der Hand leuchtet, etwas größer (D-120)

| System | Dateien | Status |
|---|---|---|
| Hacke in der Hand: ab Stufe 7 Licht in Akzentfarbe (wie an der Wand), Größe 1,04 → 1,12; Leucht-Funktion gemeinsam in `PickaxeModels.addGlow` | `PickaxeModels.luau`, `ToolBuilder.luau`, `EquipmentShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Primal-King-Hacke ausgerüstet → Licht vorhanden, kein Teil verankert, Hacke sitzt normal in der Hand; Standard-Hacke ohne Licht. Testmodus danach aus.

## Version 0.69.4 (2026-11-29) – Spitzhacken-Wand leuchtet, etwas größer (D-120)

| System | Dateien | Status |
|---|---|---|
| Spitzhacken-Wand: Hacken ab Stufe 7 leuchten in ihrer Akzentfarbe (höher = heller), alle Hacken 4,1 → 4,4 Studs | `EquipmentShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest (Edit-Vorschau): 19 Hacken mit Licht, Farbschein auf Wand sichtbar, keine Überschneidung mit Kopfleiste oder Schildern.

## Version 0.69.3 (2026-11-29) – Schönere Schaufensterpuppen, Regal-Fix (D-119)

| System | Dateien | Status |
|---|---|---|
| Schaufensterpuppen im Ausrüstungsladen: stilisiert-clean (runder Fuß, Schultern/Taille/Hüfte, Arme, Kragen, Helm mit Krempe und Stirnlampe) | `ShopInterior.luau` | TESTING_REQUIRED |
| Wandregale: keine Ware mehr im Seitenpfosten | `ShopInterior.luau` | TESTING_REQUIRED |

Selbsttest (Edit-Vorschau): Puppen per Screenshot geprüft, Rucksäcke sitzen weiter am Rücken; Regal-Prüfung beider Shop-Regale: 0 Waren über den Pfosten.

## Version 0.69.2 (2026-11-28) – Schmelzer kostet $35,000 (D-118)

| System | Dateien | Status |
|---|---|---|
| Bauschritt Schmelzer: Preis $2,800 → $35,000 (Level 10 bleibt) | `BuildSteps.luau` | TESTING_REQUIRED |

## Version 0.69.1 (2026-11-28) – SPAWN-Knopf für gekaufte Fahrzeuge (D-117)

| System | Dateien | Status |
|---|---|---|
| Autohaus/LKW-Laden: gekauftes Fahrzeug zeigt „SPAWN“; Spawn parkt das bisher ausgeparkte Fahrzeug ein und stellt das gewählte vor den Laden | `ShopService.luau` (Remote `SpawnVehicle`), `VehicleService.luau` (`SpawnFromShop`, `IsAreaFreeFor`), `VehicleShopBuilder.luau` (`spawnCFrame`, `spawnArea`), `ShopController.luau`, `Remotes.luau`, `Result.luau` (`SPAWN_BLOCKED`), `Strings.luau` | USER_APPROVED |

Selbsttest (Play, Testprofil): Garage gebaut, Hypercar + Pickup gegeben, an der Autohaus-Kasse Hypercar gespawnt, dann Pickup → nur noch der Pickup draußen; danach wieder Hypercar → nur Hypercar draußen, steht auf dem Platz (126, -62) ohne Überschneidung. Testmodus danach aus.

## Version 0.69.0 (2026-11-28) – Drill-Shop-Vorrat mit Countdown (D-116), Spielstand v16

| System | Dateien | Status |
|---|---|---|
| Drill-Shop: je Sorte und Spieler 2 Stück alle 10 Minuten (für alle gleichzeitig), danach „SOLD OUT“; Vorrat im Spielstand (v16) | `DrillShopLogic.luau` (neu), `BalanceConfig.luau` (`DrillShop`), `ShopService.luau`, `DataSchema.luau` (v15 → v16), `DataService.luau`, `Types.luau`, `Result.luau`, `ShopController.luau`, `Strings.luau` | TESTING_REQUIRED |
| Schild „SHOP RESETS IN mm:ss“ an der Rückwand hinter dem Drill-Drehteller, zählt jede Sekunde | `MachineShopBuilder.luau`, `ShopService.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Level 10, 2× Drill MK1 gekauft, 3. Kauf „OUT_OF_STOCK“, MK2 weiter kaufbar; nach Ablauf des Countdowns MK1 wieder kaufbar, Schild sprang auf 09:59; Kauffenster zeigt „Available 0 / 2 (new in 08:58)“ und „SOLD OUT“. Testmodus danach aus.

**Wichtig:** Spielstand-Version 16 – nach dem Testen im echten Spiel sofort veröffentlichen, sonst werden Spieler auf alten Servern wegen „neuerer Spielversion“ getrennt.

## Version 0.68.7 (2026-11-28) – Lager-Terminal wieder da (D-115)

| System | Dateien | Status |
|---|---|---|
| Lager-Terminal („Unload & take ore“) wieder in Felix' Hallen-Anordnung (Originalplatz vorne im Lager, frei von anderen Teilen) | Place: `HallLayout.Storage.Terminal` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.565 Objekte, 0 Abweichungen) | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Rucksack 700 Kohle eingelagert (Anzeige 700 / 2,000), 100 wieder rausgeholt (600 / 2,000, Rucksack-Wert $200). Testmodus danach aus.

## Version 0.68.6 (2026-11-28) – Gemeinsamer Lagerplatz, Kisten nur Optik (D-114)

| System | Dateien | Status |
|---|---|---|
| Lagerplatz gemeinsam für alle Sorten (Kapazität = Kisten × 1.000); Kisten zeigen nur noch die Füllung (der Reihe nach, Farbe der größten Sorte je Kiste); gilt auch für die Ofen-Lager | `CrateLogic.luau`, `CrateRackBuilder.luau`, `HallTemplates.luau`, Texte in `LaptopController.luau`/`Strings.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): 2 Kisten, 900 Kohle + 300 Kupfer + 300 Zinn → Anzeige „1,500 / 2,000 · 2 of 2 crates in use“, Kiste 1 voll, Kiste 2 halb (vorher hätten drei Sorten drei Kisten gebraucht). CrateLogic-Prüfung: freier Platz 500 für jede Sorte, +500 passt, +501 nicht. Keine Skriptfehler. Testmodus danach aus.

## Version 0.68.5 (2026-11-28) – Lagerkisten ohne Beschriftung, Elevator gibt übrige Sorten ab (D-113)

| System | Dateien | Status |
|---|---|---|
| Lagerkisten zeigen keinen Inhaltsnamen mehr, nur die farbige Füllung | `WoodCrate.luau` | TESTING_REQUIRED |
| Elevator-Fahrt: passt eine Sorte nicht ins Lager, werden die übrigen Sorten trotzdem abgegeben (vorher stoppte die Fahrt bei der ersten vollen Sorte) | `ProductionService.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Lager mit Kohle und Kupfer, Kisten-Etiketten leer, Füllung sichtbar, keine Skriptfehler. Die Elevator-Änderung ist per Code geprüft (im Executor nicht nachstellbar). Testmodus danach aus.

## Version 0.68.4 (2026-11-28) – Lager-Schrift auf halber Raumhöhe (D-112)

| System | Dateien | Status |
|---|---|---|
| Schwebende Lager-Anzeige („Storage · 0 / 0 · crates in use“) von 37,4 auf 17,5 Studs (halbe Raumhöhe, Decke ab ≈ 34) | Place: `HallLayout.Storage.StorageDisplay` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.557 Objekte, 0 Abweichungen); Rückfall-Vorlage `HallTemplates.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Lager gebaut, Schrift gut lesbar vor den Regalen, nicht mehr in der Decke (Foto). Testmodus danach aus.

## Version 0.68.3 (2026-11-28) – Elevator-Upgrade ohne Level-Sperre (D-111)

| System | Dateien | Status |
|---|---|---|
| Elevator-Kapazität im Laptop nur noch gegen Geld, ohne Mining-Level (Lager-Upgrades unverändert) | `UpgradeService.luau`, `LaptopController.luau`, `BalanceConfig.luau` (Kommentar) | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Level 1, 10 Mio. $ – vier Elevator-Stufen nacheinander gekauft (100 → 160 → 240 → 350, vorher ab Level 5/10/18/26). Testmodus danach aus.

## Version 0.68.2 (2026-11-28) – Lagerwert im HUD (D-110)

| System | Dateien | Status |
|---|---|---|
| HUD oben rechts: unter Geld und Rucksack-Wert der Wert des Lagers (Erze und Barren × Verkaufswert × Prestige-Bonus), eigenes Symbol (blaues Hochregal mit Kisten und Goldmünze); nur sichtbar, wenn das Lager gebaut ist | `HudController.luau`, `CategoryIcon.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Lager gebaut, 100 Kohle + 50 Kupfer → „$320“ (100 × 2 + 50 × 2,4); Rucksack 40 Kohle → „$80“; Anzeige ohne Lager ausgeblendet. Testmodus danach aus.

## Version 0.68.1 (2026-11-28) – Zwei weitere Drehteller im Autohaus (D-109)

| System | Dateien | Status |
|---|---|---|
| Zwei neue Drehteller in der Mitte links/rechts; ausgestellt: Hybrid Hypercar und Supercar Spyder; Hypercar bleibt auf dem großen Teller (fester Platz je Fahrzeug über `ShowroomSlot`) | `VehicleShopBuilder.luau`, `Vehicles.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): 6 Teller mit Pickup, Van, High-Roof Van, Hypercar, Hybrid Hypercar, Supercar Spyder; keine Überschneidung der neuen Autos mit anderen Teilen; Foto zeigt alle sauber platziert. Testmodus danach aus.

## Version 0.68.0 (2026-11-21) – Fünf weitere Autos (D-108)

| System | Dateien | Status |
|---|---|---|
| Neue Fahrzeuge „Hot Hatch“, „Compact Coupe“, „Sport Estate“, „Grand SUV“, „Supercar Spyder“ (Creator-Store-Modelle ohne Logos, Kennzeichen und Zubehör; Scheiben dunkel), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.*`, `Vendor.AChassis.Tunes.*` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Sichtprüfung auf Logos (in Texturen) | – | TESTING_REQUIRED (Studio-Bild schwarz) |
| Werte (siehe D-108) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): alle fünf per DevTool gegeben, ausgeparkt, eingestiegen und je 4 s gefahren (150–285 Studs) ohne Fehler. Rücktest Sicherungen 0 Abweichungen (Unions und namenlose Teile wie bekannt ausgenommen). Testmodus danach aus.

## Version 0.67.8 (2026-11-20) – Hybrid Hypercar (D-107)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Hybrid Hypercar“ (Creator-Store-Modell, keine Logo-Teile; Scheiben dunkel), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_hybridhyper`, `Vendor.AChassis.Tunes.vehicle_hybridhyper` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Sichtprüfung (Logos evtl. in Texturen) | – | TESTING_REQUIRED (Studio-Bild schwarz) |
| Werte (Preis 248.000, Ladung 8.000, Tempo 75, Beschleunigung 1,6) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren (336 Studs in 4 s) ohne Fehler. Rücktest Sicherungen 0 Abweichungen. Testmodus danach aus.

## Version 0.67.7 (2026-11-20) – Luxury SUV (D-106)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Luxury SUV“ (Creator-Store-Modell ohne Felgen-Logos, Heck-Schriftzug, Lenkrad-Logo; Scheiben dunkel), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_luxurysuv`, `Vendor.AChassis.Tunes.vehicle_luxurysuv` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Sichtprüfung (Logo vorne evtl. in Textur) | – | TESTING_REQUIRED (Studio-Bild schwarz) |
| Werte (Preis 220.000, Ladung 14.000, Tempo 68, Beschleunigung 1,25) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren (310 Studs in 4 s) ohne Fehler. Rücktest Sicherungen 0 Abweichungen. Testmodus danach aus.

## Version 0.67.6 (2026-11-20) – Wedge GT (D-105)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Wedge GT“ (Creator-Store-Modell ohne Logos/Kennzeichen, Scheiben dunkel), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_wedge`, `Vendor.AChassis.Tunes.vehicle_wedge` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Sichtprüfung (Logos, große Glasfläche inkl. evtl. Scheinwerfer-Abdeckung jetzt dunkel) | – | TESTING_REQUIRED (Studio-Bild schwarz) |
| Werte (Preis 245.000, Ladung 8.000, Tempo 75, Beschleunigung 1,55) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren (313 Studs in 4 s) ohne Fehler. Rücktest Sicherungen 0 Abweichungen. Testmodus danach aus.

## Version 0.67.5 (2026-11-20) – Supercar (D-104)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Supercar“ (Creator-Store-Modell ohne Logos/Wappen, Lenkrad-Logo entfernt, Scheiben dunkel), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_supercar`, `Vendor.AChassis.Tunes.vehicle_supercar` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Werte (Preis 240.000, Ladung 8.000, Tempo 75, Beschleunigung 1,55) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren (300 Studs in 4 s) ohne Fehler. Fotos nicht möglich (Studio-Bild schwarz) – Sichtprüfung offen. Rücktest Sicherungen 0 Abweichungen. Testmodus danach aus.

## Version 0.67.4 (2026-11-20) – Classic Sports Car (D-103)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Classic Sports Car“ (Creator-Store-Modell, Wappen-Teil und Kennzeichen-Bild entfernt, Scheiben dunkel), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_classicsport`, `Vendor.AChassis.Tunes.vehicle_classicsport` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Sichtprüfung auf Logos in den Texturen | – | TESTING_REQUIRED (Studio-Bild war beim Test schwarz, Fotos nicht möglich) |
| Werte (Preis 230.000, Ladung 8.000, Tempo 74, Beschleunigung 1,5) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren ohne Fehler. Rücktest Sicherungen 0 Abweichungen. Testmodus danach aus.

## Version 0.67.3 (2026-11-20) – Track Car (D-102)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Track Car“ (Creator-Store-Modell ohne Logos, Schriftzüge, Nummernschild; dunkle Scheiben, fehlende Seitenscheiben ergänzt), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_trackcar`, `Vendor.AChassis.Tunes.vehicle_trackcar` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Werte (Preis 210.000, Ladung 8.500, Tempo 74, Beschleunigung 1,55) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren ohne Fehler; Fotos von vorne und von der Seite ohne Logos, Scheiben dunkel. Rücktest Sicherungen 0 Abweichungen. Testmodus danach aus.

## Version 0.67.2 (2026-11-20) – Sports Coupe (D-101)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Sports Coupe“ (Creator-Store-Modell ohne Logos, Aufkleber, Nummernschild; Fahrwerks-Hilfsteile entfernt; dunkle Scheiben), nur im Kauf-Fenster | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_sportscoupe`, `Vendor.AChassis.Tunes.vehicle_sportscoupe` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm` (ohne die 25 Unions des Coupés), `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Werte (Preis 180.000, Ladung 9.000, Tempo 72, Beschleunigung 1,45) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren ohne Fehler; Foto von vorne ohne Logos. Rücktest Sicherungen 0 Abweichungen (Unions sind per Skript nicht exportierbar). Testmodus danach aus.

## Version 0.67.1 (2026-11-20) – Sport Sedan (D-100)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Sport Sedan“ (Creator-Store-Modell ohne Logos/Nummernschild, dunkle Scheiben), nur im Kauf-Fenster (alle Drehteller belegt) | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_sedan`, `Vendor.AChassis.Tunes.vehicle_sedan` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Werte (Preis 120.000, Ladung 10.000, Tempo 68, Beschleunigung 1,3) | `Vehicles.luau` | TODO_BALANCE |

Selbsttest (Play, Testprofil): per DevTool gegeben und ausgeparkt, Einsteigen und Fahren ohne Fehler; Fotos von vorne/hinten ohne Markenlogos. Rücktest Sicherungen 0 Abweichungen (außer den bekannten zwei namenlosen Pickup-Teilen). Testmodus danach aus.

## Version 0.67.0 (2026-11-20) – Hypercar im Autohaus (D-099)

| System | Dateien | Status |
|---|---|---|
| Neues Fahrzeug „Hypercar“ (Creator-Store-Modell ohne Markenlogos, dunkle Scheiben) auf dem großen Drehteller hinten im Autohaus, kaufbar und fahrbar | `Vehicles.luau`; Place: `Vendor.VehicleBodies.vehicle_hypercar`, `Vendor.AChassis.Tunes.vehicle_hypercar` – **Place speichern!** Sicherungen `assets/VehicleBodies.rbxm`, `assets/AChassis.rbxm` | TESTING_REQUIRED |
| Werte (Preis 250.000, Ladung 8.000, Tempo 75, Beschleunigung 1,6) | `Vehicles.luau` | TODO_BALANCE |
| Export-Werkzeug: Mesh-Verweise (MeshId/TextureID) wieder in den Sicherungen | `tools/ExportRbxmx.luau`; neu gesichert `assets/HallLayout.rbxm`, `assets/VehicleBodies.rbxm` | IMPLEMENTED |

Selbsttest (Play, Testprofil): Hypercar steht im Autohaus (Teller 4), per DevTool gegeben und ausgeparkt, Einsteigen und Fahren (≈ 70 Studs/s) ohne Fehler. Rücktest Sicherungen: HallLayout 6.557 Objekte 0 Abweichungen (inkl. MeshId), VehicleBodies 0 Abweichungen außer den bekannten zwei namenlosen Pickup-Teilen, AChassis 879 Objekte 0 Abweichungen. Testmodus danach aus.

## Version 0.66.0 (2026-11-20) – Felix' Mine V5 und neuer Förderkorb (D-098)

| System | Dateien | Status |
|---|---|---|
| Mine-Shaft-Raum aus Felix' Modell V5 (406 Teile, Podest weiter hinten, Deckennische für die Winde) | `MineShaftLayout.luau` (neu, erzeugt), `MineShaftBuilder.luau`, `LayoutConfig.luau` | TESTING_REQUIRED |
| Förderkorb V5 mit Schiebetoren, Pult, „01“, Warnleuchte, Seilwinde – unten und oben gleich | `CageLayout.luau` (neu, erzeugt), `ElevatorCageBuilder.luau`, `BuildTemplates.luau`; Place: `HallLayout.Elevator.Cage` ersetzt – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.557 Objekte, 0 Abweichungen) | TESTING_REQUIRED |
| Umwandler OBJ → Luau-Daten | `tools/obj_to_luau.py` | IMPLEMENTED |

Selbsttest (Play, Testprofil): Mine wird ohne Fehler gebaut (800 Teile inkl. Korb), Tore schließen/öffnen, Warnleuchte an/aus; Fahrt Oberfläche → Mine 1 → Oberfläche funktioniert; Korb oben sieht aus wie Felix' Bild (Pult links, „01“ lesbar, Motor links). Testmodus danach aus.

## Version 0.65.3 (2026-11-19) – Level-Sperren Drills/Fahrzeuge, Deko-Mitarbeiter weg (D-097)

| System | Dateien | Status |
|---|---|---|
| Drills: alle ab Level 10 (danach nur Geld und Vorgänger), Fahrzeuge ohne Level, Rucksäcke unverändert | `BalanceConfig.luau` (`DrillShopLevel`), `ShopService.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Deko-Mitarbeiter in Schmelze (2) und Garagenwerkstatt (1) entfernt | Place: `HallLayout.Smelter`, `HallLayout.Garage` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.343 Objekte, 0 Abweichungen); Vorlagen `SmelterTemplate`, `GarageTemplate`, `HallTemplates` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Level 1 → Lieferwagen kaufbar; Drill Mk1 bei Level 1 „Level zu niedrig“; bei Level 10 Mk1, Mk2 (vorher Level 12) und Mk3 (vorher 16) kaufbar. Keine Skriptfehler. Testmodus danach aus.

## Version 0.65.2 (2026-11-19) – Rucksack-Wert im HUD, frühe Minen teurer, Spitzhacken-Werte lesbar, Rucksack-Puppen (D-096, BUG-022)

| System | Dateien | Status |
|---|---|---|
| HUD: Rucksack-Symbol unter dem Geld zeigt den Verkaufswert des Rucksacks (mit Prestige-Bonus) | `HudController.luau` | TESTING_REQUIRED |
| Minen 3–19 teurer (Faktor ~2,5 abnehmend) | `BalanceConfig.luau` | TESTING_REQUIRED |
| Shop-Ansicht: Werte untereinander statt abgeschnitten | `ShopController.luau` | TESTING_REQUIRED |
| Equipment-Shop: Rucksack-Tisch weg, 6 Schaufensterpuppen (5 zufällig, letzte bester Rucksack) | `EquipmentShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): 40 Kohle im Rucksack → HUD „$80“ unter dem Geld; Mine 3 kostet $150; Puppen 1–5 mit verschiedenen Rucksäcken, Puppe 6 `backpack_void_emperor`, kein Tisch mehr; Werte-Zeile passt zweizeilig (TextFits). Keine Skriptfehler. Testmodus danach wieder aus.

## Version 0.65.1 (2026-11-19) – Spitzhacken ohne Level, Minenliste aktualisiert sich (D-095, BUG-021)

| System | Dateien | Status |
|---|---|---|
| Spitzhacken ohne Level-Sperre (nur Geld und Vorgänger) | `ShopService.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Elevator-Minenliste: nach dem Kauf sofort „GO“ | `ElevatorController.luau` | TESTING_REQUIRED |

## Version 0.65.0 (2026-11-19) – Felix' Liste: Claim-Wegweiser, Garage kaufen, Verkaufen im Auto (D-094)

| System | Dateien | Status |
|---|---|---|
| Große CLAIM-Anzeige über freien Grundstücken, gepunktete Wellen-Linie zum Auto und zum Grundstück | `ClaimGuideController.luau` (neu), `PlotService.luau` | TESTING_REQUIRED |
| Garage (Verladeturm, Tor, Fahrspur) wieder als Kaufschritt; Pickup parkt ohne Garage auf dem Vorplatz | `BuildSteps.luau`, `VehicleService.luau`, `LayoutConfig.luau` | TESTING_REQUIRED |
| Spitzhacke im Auto weggelegt | `MiningController.luau` | TESTING_REQUIRED |
| Im Verkaufskreis Ladung und Rucksack zusammen verkaufen | `SellingService.luau` | TESTING_REQUIRED |
| Lager-Arbeiter (Deko) entfernt, Gabelstapler auf den Boden | Place: `HallLayout.Storage` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.347 Objekte, 0 Abweichungen) | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): 6 CLAIM-Anzeigen sichtbar (auch über 600 Studs), Punkte führen zum Pickup, im Auto zum nächsten Grundstück; Einsteigen mit Spitzhacke in der Hand → Hacke weg; Claim per Auto → nur Büro-Knopf, keine Garage; im Auto im Verkaufskreis: Ladung $400/200 XP und Rucksack $100/50 XP in einem Durchgang; Gabelstapler-Räder auf Bodenhöhe. Keine Skriptfehler.

## Separates 3D-Modell – Förderkorb mit Dachwinde

| System | Datei | Status |
|---|---|---|
| Förderkorb mit kompakter Seilwinde als eigene Baugruppe | `outputs/foerderkorb/Foerderkorb.rbxm` | TESTING_REQUIRED |

Korb optisch überarbeitet. Einstieg mit Rampe, Torrahmen mit Griffen und Kennschild, verstärkte Seitenbleche, Handläufe und neues Bedienpult. Export und Vorschau geprüft. Studio-Checkpoint: Aktualisierte Datei in einer Test-Place über das Workspace-Kontextmenü einfügen, mit **F** fokussieren und im Play-Modus über die Rampe in den Korb laufen. Einstieg, Torbeschläge und Bedienpult aus der Nähe prüfen.

Korrektur an der Seiltrommel: Flanschschrauben auf die Außenseiten gesetzt, das ablaufende Seil tangential an die Wicklungen geführt und die Bodendurchführung mitversetzt. Abstände und korrigierte Vorschau geprüft. In Studio die aktualisierte Datei neu einfügen und die Trommel von beiden Seiten aus der Nähe prüfen.

Modell mit Rojo exportiert und als 3D-Vorschau geprüft. Studio-Checkpoint: In einer Test-Place die Datei über das Workspace-Kontextmenü einfügen, das Modell auswählen und mit **F** heranzoomen. Die Dachwinde von vorne und seitlich prüfen. Für eine Anprobe am bestehenden Korb nur die Baugruppe `Dachwinde` kopieren und ihren Drehpunkt auf der Dachmitte ausrichten.

## Version 0.64.4 (2026-11-13) – BUG-020 Testmodus-Warnung

| System | Dateien | Status |
|---|---|---|
| Spielstand wurde wegen mitgespeichertem Testmodus nicht geladen; Attribut entfernt, Warnung im Testmodus | `DataService.luau`, `Strings.luau` | TESTING_REQUIRED |

## Version 0.64.3 (2026-11-13) – Garagen-Deko zum Kaufen (D-093)

| System | Dateien | Status |
|---|---|---|
| Paletten, Regale und Werkstatt der Garage nur noch über die Deko-Pakete ($500, $1.100, $1.600) | `Decor.luau`, `PlotDecor.luau`, `BuildingService.luau` | TESTING_REQUIRED |

Selbsttest: Namenszuordnung gegen die Garage im HallLayout geprüft (14 Paletten-Teile, 2 Regale, 7 Werkstatt-Teile, nichts übrig). Im Spiel noch nicht getestet (Felix war im Play-Modus).

## Version 0.64.2 (2026-11-13) – Blechhütte höher (D-092)

| System | Dateien | Status |
|---|---|---|
| Hütte 25 % höher (ab Bodenoberkante gestreckt): Schrank stößt nicht mehr an die Deckenstreben; Kollision, Dach und Deckenlampe mit angepasst | Place: `HallLayout.Office.StarterHut`, `Office.CeilingLamp` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.355 Objekte, 0 Abweichungen) | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Schrank-Oberkante 9,74, unterste Deckenstrebe jetzt 10,05 (vorher 8,2); Bild geprüft, Schrank steht frei unter den Streben; Wände sitzen auf dem Boden (Unterkante 0,78).

## Thumbnail-Checkpoint – 2026-11-13

| System | Dateien | Status |
|---|---|---|
| Zweite Serie mit fünf Thumbnails für Mining Company Tycoon | `outputs/thumbnails-20261113/` | TESTING_REQUIRED |

Ancient-Fund, Grundstück, Minenaufzug, Verladung und Goldbarren wurden als eigene Motive exportiert. Alle fünf JPEGs sind 1920 × 1080 Pixel groß und unter 1 MB. Die Hauptmotive wurden in einer 240 × 135 Pixel großen Vorschau geprüft.

Test in Roblox Studio: Im Play-Modus den Grundstücksknopf, den geöffneten Minenaufzug, den Verladeplatz und das Förderband mit den Motiven vergleichen. Erzfund, Figuren und Fracht sind stilisiert. Anschließend im Creator Dashboard unter „Thumbnails“ die gewünschte Bildreihenfolge in der Vorschau prüfen.

## Thumbnail-Checkpoint – 2026-11-12

| System | Dateien | Status |
|---|---|---|
| Fünf Roblox-Thumbnails für Mining Company Tycoon | `outputs/thumbnails-20261112/` | TESTING_REQUIRED |

Alle fünf JPEGs haben 1920 × 1080 Pixel und liegen unter 3 MB. Spitzhacke, Drill, Schmelzhalle, Lkw im Verkaufskreis und Diamantfund bleiben in der 240 × 135 Pixel großen Vorschau erkennbar.

Test in Roblox Studio: Im Play-Modus Schacht, Schmelzhalle und Verkaufskreis zum Vergleich öffnen. Die Bilder zeigen dieselben Spielmechaniken als stilisierte Illustrationen. Im Creator Dashboard die Motive unter „Thumbnails“ in der Vorschau der Experience prüfen.

## Version 0.64.1 (2026-11-12) – Deko zum Kaufen (D-091)

| System | Dateien | Status |
|---|---|---|
| 10 Deko-Pakete, Kaufknopf auf dem Vorplatz ab Hallenwänden, Preise $150–$5.400 | `Decor.luau` (neu), `PlotDecor.luau` (neu), `BuildingService.luau`, `LayoutConfig.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Auf freien Plots ist die Deko versteckt (58 Teile), Zaun/Vorplatz bleiben. Nach Claim und Wänden steht der Knopf „DECOR: FLOWER BEDS · $150“; drei Käufe nacheinander → Beete, Laternen und Tannen vorne erscheinen, Geld wird abgezogen, nächster Knopf „PINE ROW · $600“. Keine Skriptfehler.

## Version 0.64.0 (2026-11-12) – Plot-Claim, Starterauto, Start vor dem Autohaus (D-090)

| System | Dateien | Status |
|---|---|---|
| Claim-Knopf auf dem Vorplatz an der Straße (zu Fuß oder mit dem Auto), Knopf kommt nach Verlassen wieder | `PlotService.luau`, `LayoutConfig.luau` | TESTING_REQUIRED |
| Wiederkehrende Spieler bekommen ihren Plot automatisch (`Stats.PlotClaimed`) | `PlotService.luau`, `Types.luau`, `DataSchema.luau` | TESTING_REQUIRED |
| Kostenloser Pickup für jeden (auch nach Prestige), Start vor dem Autohaus vor dem eigenen Pickup | `StarterService.luau` (neu), `VehicleService.luau`, `Vehicles.luau`, `PrestigeService.luau`, `CenterBuilder.luau` | TESTING_REQUIRED |
| Garage kommt kostenlos mit dem Grundstück | `BuildSteps.luau` (`AutoBuild`), `BuildingService.luau` | TESTING_REQUIRED |
| Spawn in der Hütte vor dem Bett | Place: `HallLayout.Office.Bed.SpawnAnchor` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.355 Objekte, 0 Abweichungen); `BuildTemplates.luau` | TESTING_REQUIRED |

Selbsttest (Play, Testprofil): Start auf dem Parkplatz vor dem Autohaus neben dem eigenen Pickup; mit dem Pickup über den Claim-Knopf von Plot 1 → Plot gehört dem Spieler, Garage steht, Knopf weg; Büro gebaut, Respawn steht in der Hütte vor dem Bett; keine Skriptfehler. Nicht getestet: Wiederkehrender Spieler mit automatischem Plot (Testprofil wird bei jedem Start neu angelegt).

## Version 0.63.3 (2026-11-12) – Laufgeschwindigkeit 22

| System | Dateien | Status |
|---|---|---|
| Laufgeschwindigkeit 22 statt 20 (Felix: „noch ein kleines wenig hoch“) | `GameConfig.luau` (`Player.WalkSpeed`) | TESTING_REQUIRED |

## Version 0.63.2 (2026-11-12) – Laufen, Abbauen, Elevator-Tore

| System | Dateien | Status |
|---|---|---|
| Laufgeschwindigkeit 20 statt 16 (`GameConfig.Player.WalkSpeed`) | `GameConfig`, `PlotService` | TESTING_REQUIRED |
| Abbauen per gedrückter Maustaste im Takt der Spitzhacke, Abbruch bei Fehlermeldung | `MiningController` | TESTING_REQUIRED |
| BUG-019 Elevator-Tore verdrehen sich | `ElevatorCageBuilder` | TESTING_REQUIRED |

Testanleitung Studio: Play, in der Halle laufen (spürbar schneller). In Mine 01 fahren: Maustaste an der Erzwand gedrückt halten → schlägt durchgehend, Loslassen stoppt; Rucksack voll → stoppt mit einer Meldung. Elevator Surface ↔ Mine: Tore schließen beim Abfahren und öffnen bei Ankunft seitlich, nichts verdreht.

## Phase 20c (Version 0.63.1, 2026-11-12) – Felix' Antworten zum Balancing (D-089)

| System | Dateien | Status |
|---|---|---|
| Drill- und Minenpreise aufsteigend, XP ab 101 +3 %, Rucksack max. 55.000, Büro Lv25/$35.000, Prestige-Tempo 5 %, Ancient 1 : 6 Mio., Offline 15–25 % | `Drills`, `BalanceConfig`, `Backpacks`, `OfficeUpgrades` | TESTING_REQUIRED |
| Neustart: neuer DataStore `PlayerData_2` | `GameConfig` | TESTING_REQUIRED |

Selbsttest (Luau-CLI): Drillpreise streng steigend (30 Stufen), Minenpreise nie fallend, XP L100 7.647.031 → L101 7.876.442 → L120 13.811.389, größter Rucksack 55.000, Offline 0,15/0,25, Büro 25/$35.000, Store `PlayerData_2`. Kein Play-Test in Studio.

## Phase 20b (Version 0.63.0, 2026-11-11) – Neubalancing: Regeln im Spiel (D-088)

| System | Dateien | Status |
|---|---|---|
| Offline nur Geld (30 %, 8 h, Elevator-Deckel, Prestige-Geldbonus) | `OfflineSimulation`, `OfflineService`, `OfflineLogic`, `OfflineController` | TESTING_REQUIRED |
| Offline-Upgrades Effizienz/Dauer im Laptop (App Company) | `OfflineService`, `LaptopController`, `Remotes` | TESTING_REQUIRED |
| Prestige setzt Fahrzeuge, Luck, Offline-Upgrades zurück | `PrestigeReset`, `Strings` | TESTING_REQUIRED |
| Vorgänger-Regel Spitzhacken/Rucksäcke/Drills | `ShopService`, `ShopController`, `Result` | TESTING_REQUIRED |
| Funde je Hit (Sonderfund/nächstes Erz/Mengenbonus), 150 Sonderfund-Materialien, nicht handelbar | `RareDropLogic`, `Materials`, `MiningService`, `TradeService`, `MiningController`, `OreIcon` | TESTING_REQUIRED |
| Verladen: Erz nur für den Ofen zurückhalten, wenn es dorthin kann | `LoadingService` | TESTING_REQUIRED |
| Spielstand v15 (BoughtTypes, Offline-Stufen) | `DataSchema`, `Types`, `DataService` | TESTING_REQUIRED |

Selbsttest (Luau-CLI, Module gebündelt): Wurfhäufigkeiten über 2 Mio. Würfe passen zu den Chancen; Offline-Lauf Testprofil 8 h = $26.000 (Elevator-gedeckelt); Prestige-Reset entfernt Fahrzeuge, Luck, Offline-Stufen, behält Spitzhacken; Umstellung v14→v15 markiert bei besessenem Drill MK4 (`drill_mk7`) alle Stufen MK1–MK4 und das Förderband; fehlende Offline-Stufen ergänzt Reconcile; Sonderfunde existieren und sind nicht handelbar. Typprüfung ohne neue echte Fehler. Kein Play-Test in Studio.

## Phase 20a (Version 0.62.0, 2026-11-11) – Neubalancing: Werte im Spiel (D-087)

| System | Dateien | Status |
|---|---|---|
| Alle Werte aus Felix' Balancing-Datei (Erze, Barren, Minen, Ausrüstung, Drills, Fahrzeuge, Gebäude, Worker, Elevator, Kisten, Luck, Drill-Level, Prestige) | `BalanceConfig.luau`, `Pickaxes`, `Backpacks`, `Drills`, `Vehicles`, `BuildSteps`, `OfficeUpgrades`, `Conveyors`, `Mines` | TESTING_REQUIRED |
| XP-Bedarf je Level als Tabelle 1–120 | `Leveling.luau` | TESTING_REQUIRED |
| Schmelzer 1.500 Barren/min, gebündelt (online und offline) | `SmelterLogic.luau`, `SmelterService.luau`, `OfflineSimulation.luau` | TESTING_REQUIRED |
| Spielstand-Umstellung v14 (Fortschritt im Level anteilig, Elevator-Stufe) | `DataSchema.luau` | TESTING_REQUIRED |
| Studio-Testmodus `UseMockData` (frisches Profil nur im Speicher) | `DataService.luau` | TESTING_REQUIRED |

Selbsttest: In Studio mit frischen Modul-Kopien geprüft: XP-Tabelle (L1 45, L120 7.647.031), Minen (Mine 09 Level 9 / $140), Luck-Stufen, Kistenpreise 1/192, Fahrzeug- und Drillwerte, Schmelzer (1 s = 25 Barren, 60 s = 1.500, volles Ausgangslager begrenzt). Umstellung an Testprofilen: Level 17 mit 3.967 XP → 1.433 von 13.122 (gleicher Anteil), Elevator 350 bleibt, 10.000 → 2.200, 1.500 → 1.200. Play mit Testmodus: frisches Profil v14 mit $80, Verkauf von 100 Coal = $200 und 100 XP (Level 2), Schmelzer schmilzt im Spiel gut 1.500 Barren pro Minute, keine Skriptfehler. Felix' echter Spielstand wurde NICHT geladen und nicht gesichert (Lesezugriff blockiert); er wird beim ersten normalen Play auf v14 umgestellt.

## Balancing-Checkpoint – 2026-11-11: Fracht und Fortschritt

- Status `TESTING_REQUIRED`. Felix wünscht größere Fahrzeugladungen und ein zügiges Spielgefühl. Die Zeiten sind Richtwerte. Claude übernimmt die Änderungen am Spielcode.
- Aktuelle Arbeitskopie `outputs/balancing-20261111/Balancing_Neuentwurf.xlsx`. Box Truck 110.000, Tipper 145.000 und Grain 180.000 Fracht. Der Schmelzer ist für 1.500 Barren pro Minute vorgesehen.
- Referenz mit vier kaufbaren Fahrzeugen erreicht Level 100 nach 26,17 aktiven Stunden. Die kürzeste Frachtreserve beträgt mit zwei Drills 28,19 und mit vier Drills 15,82 Minuten. Späte XP-Schwellen und Preise wurden abgestimmt, um lange Pausen zwischen Käufen zu verkürzen.
- Zwölf Modellläufe samt Bilanzprüfung. MK22 und MK23 werden im Referenzlauf gemeinsam gekauft. Beide produzieren.
- Studio-Testanleitung und Codeübergabe in `docs/BALANCING_UEBERGABE_CLAUDE.md`. Modellprüfung und Kapazitätsergebnisse in `TESTING/BALANCING_2026-11-11.md`. Ein bestehender Spielstand von Felix wird bei der Übernahme separat geprüft.
- Checkpoint nach Revision und Übergabe. Der nächste Hauptschritt erfordert Felix' ausdrückliche Freigabe.

## Balancing-Checkpoint – 2026-11-11: Prüfung vor der Spielübernahme

- Status `TESTING_REQUIRED`. Excel und Referenzlauf stimmen überein. Die Veröffentlichung setzt einen angepassten und getesteten Studio-Stand voraus.
- Wesentliche Abweichungen sind der Schmelzer mit maximal 60 statt modellierten 3.000 Barren/min, die für den Kauf gesperrten Lastzüge, der getrennte Rucksackverkauf und fehlende Anpassungen für Einzelwerte, Altprofile, Offline-Cash, Prestige und seltene Funde.
- Gegenprobe mit kaufbaren Fahrzeugen und dem heutigen Schmelzerlimit ergibt 34,81 Stunden bis Level 100 sowie 10,25 Minuten minimale Frachtreserve. Das Modell verwendet weiterhin seinen vereinfachten Verkaufsablauf.
- Befunde, Belege und Roblox-Studio-Testanleitung stehen in `TESTING/BALANCING_RELEASE_REVIEW_2026-11-11.md`. Diese Prüfung hat keine neue Spielumsetzung freigegeben.
- Checkpoint nach der Prüfung. Der nächste Hauptschritt erfordert Felix' ausdrückliche Freigabe gemäß AGENTS.md.

## Balancing-Checkpoint – 2026-11-09: Excel-Rechenentwurf

- Status: TESTING_REQUIRED. Zielbild durch Felix am 2026-11-09 mit „weiter“ für die Excel-Arbeitskopie freigegeben; konkrete Zahlen noch nicht USER_APPROVED.
- Arbeitskopie: `outputs/balancing-20261109/Balancing_Neuentwurf.xlsx`. Originaldatei auf dem Desktop und Spielcode bleiben unverändert.
- Erhalten: zwölf ursprüngliche Blätter, numerische Ist-Spalten, fünf Filter mit lokalen Namen, eingefrorene Identitätsspalten sowie ursprüngliche Ansichts-/Berechnungsmetadaten. Neue Werte in Neu-Spalten; neue XP-/Kistenkurven ersetzen die entsprechenden Vorschauformeln.
- Ergänzt: Ergebnisdiagramm, zehn berechnete Läufe, Kauf-/Verkaufsereignisse, Levelstände, Rezepte, Sonderfunde/Luck-/Offline-Upgrades, Kapazitätsvorschau, Eingabeabgleich und 200-Slot-Belastungstest. Berechnung mit Artifact Tool; Quell-Metadaten nach Export gezielt wiederhergestellt.
- Verifiziert: Cash-/XP-Bilanzen aller zehn Läufe, Materialbilanzen der sechs vollständig protokollierten Läufe, streng steigende Drillleistungen, eindeutige IDs, Formelprüfung, Eingabeänderung und Wiederherstellung, visuelle Prüfung aller 24 Tabellenblätter. Keine nativen Excel- oder Studio-Spieltests behauptet.
- Exakte endgültige Laufzeiten und Grenzen: `TESTING/BALANCING_2026-11-09.md`; Modellbasis reproduzierbar unter `tools/balancing_20261109/`.
- Modellgrenzen: feste Kaufstrategien, angenommene Wege, typische statt beliebige Bestückung, Offline-Cash ohne XP, Level 100 als Endkriterium statt vollständiger Inhaltskauf. Neue Sonderfunde und optionale Upgrades sind Vorschläge, in den regulären Fortschrittsläufen nicht bereits gekauft/eingerechnet.
- Offene Designentscheidung vor späterer Offline-Spielumsetzung: Q-037 (Rückkehrbonus versus untätiger Onlinebetrieb).
- Studio-Test jetzt: neue Werte sind noch nicht im Spiel. Testanleitung für die spätere Umsetzung und sofort mögliche Excel-Prüfung siehe den genannten Testbericht.
- STOPP nach Hauptschritt Rechenentwurf. Weitere Zahlenänderungen oder Spielumsetzung erst nach ausdrücklicher Freigabe dieses Ergebnisses.

## Balancing-Checkpoint – 2026-11-08: neues Zielbild

- Status: TESTING_REQUIRED. Richtungsfragen Q-033 bis Q-036 beantwortet; D-084 dokumentiert. Keine offene Grundfrage für den nächsten Rechenschritt.
- Neues Zielbild: `docs/BALANCING_ZIELBILD_2026-11-08.md`. L10 ca. 30 Minuten, L50 ca. sechs Stunden, L100 ca. 30 aktive Stunden; 30 Drill-Stufen L10 bis ca. L90; früh ca. 15 Minuten ohne Verkaufszwang.
- Neue gewünschte Regeln: acht Stunden Offline-Ansammlung bei zunächst ca. 30 % Cash-Leistung; bei Prestige normale Spitzhacken/Rucksäcke sofort nutzbar behalten, Fahrzeuge/Luck künftig resetten.
- Geprüft: 30 vorgeschlagene Drill-Level eindeutig/aufsteigend; Kapazitätsbeispiele, Offline-Zeitäquivalente und 15%-Dauerrechnung unabhängig nachgerechnet; bestehender Simulator deckt Offline/Prestige/Schmelzer bislang nicht ab. Keine erreichten Levelzeiten oder Bindungswirkung behauptet.
- Quellen: offizielle Grow-a-Garden-Spielbeschreibung und Roblox-Retention-Dokumentation, Recherche 2026-11-08; keine fremden internen Balancewerte unterstellt.
- Excel-Datei und Spielcode unverändert. Nur Zielbild, Antworten, Spezifikationshinweise und Testplanung aktualisiert. Vorschläge bleiben TODO_BALANCE; konkrete Balance ist nicht USER_APPROVED.
- Studio-Test: jetzt keiner nötig; nach Umsetzung Testanleitung im Zielbild verwenden (frisches Profil, frühe Meilensteine, 15-Minuten-Kapazitäten, Offline-Anspruch ohne Doppelgutschrift, Prestige).
- STOPP nach Hauptschritt Zielbild. Nächster Schritt nach ausdrücklicher Freigabe: Excel-Arbeitskopie und vollständiges Rechenmodell einschließlich Kaufpfad, Verarbeitung, Offline- und Prestige-Szenarien.

## Balancing-Checkpoint – 2026-11-02

- Status: TESTING_REQUIRED. Bestandsaufnahme der externen `Balancing.xlsx` (Stand 0.61.1): 12 Blätter; bestehende Werte und Vorschauformeln wurden ausgelesen, noch nicht neu berechnet oder verändert.
- Neuere Entscheidungen D-033 bis D-046 gegenüber dem ursprünglichen Prompt berücksichtigt: Equipment/Fahrzeuge bleiben, keine Transport-Worker, offline keine Löhne, Förderband ab Level 12, Ziel erstes Prestige etwa 50 aktive Stunden.
- Offene Richtungsentscheidungen: Q-033 in `QUESTIONS/OPEN_QUESTIONS.md`.
- Excel-Datei und Spielcode unverändert. Noch keine simulierten Zielzeiten oder abgeschlossenen Formeltests behauptet.
- Studio-Test jetzt: keiner erforderlich, da keine Spieländerung. Nach Zahlenfreigabe frühe Verkäufe/Upgrades zeitlich messen, Produktionsengpässe und Verkaufsfahrten prüfen sowie Prestige und Offline-Rückkehr testen.
- Checkpoint: Antworten und ausdrückliche Freigabe abwarten, bevor neue Balancewerte eingetragen werden.

Statuswerte: `IMPLEMENTED` · `TESTING_REQUIRED` · `USER_APPROVED` · `BUGGED` · `BLOCKED` · `NOT_STARTED`

## Phasen

| Phase | Inhalt | Status |
|---|---|---|
| Setup | GitHub-Repo, Rojo-Projekt, Doku-Ordner | USER_APPROVED |
| 0 | Dokumentations-Audit | USER_APPROVED (Freigabe „weiter“, 2026-10-04) |
| 1 | Project Skeleton | USER_APPROVED (Felix „passt“, 2026-10-04; Zwei-Spieler-Test wird in Phase 2 nachgeholt) |
| 2 | Vertical Slice A | USER_APPROVED (Felix, 2026-10-04) |
| 3 | Vertical Slice B (Equipment, Mine 02) | USER_APPROVED (Felix, 2026-10-04) |
| 4 | Storage + Worker (Worker erst nach Lager, D-004) | USER_APPROVED (4a, 4b, 4c) |
| 5 | Drill | TESTING_REQUIRED (5a, 5b; Test von Felix zurückgestellt, 2026-10-05) |
| 6 | Garage & Vehicles | TESTING_REQUIRED (6a, 6b, 6c) |
| 7 | Conveyors (7a Minenkauf & Schmelzer vorgezogen, D-024) | TESTING_REQUIRED (7a und 7b selbst getestet) |
| 8 | Smelter | TESTING_REQUIRED (mit 7a vorgezogen gebaut: Schmelzer, Rezepte, Barren, D-024/D-028) |
| 9 | Multiplayer Hardening / Trading | TESTING_REQUIRED (Handel braucht den Zwei-Spieler-Test) |
| 10 | Offline Production | TESTING_REQUIRED (Version 0.17.0) |
| 11 | Prestige | TESTING_REQUIRED (Version 0.18.0; Bonus D-034 und Reset-Liste D-033 bestätigt) |
| 12 | Content Expansion | TESTING_REQUIRED (12a D-035, 12b D-036, 12c Fahrzeuge – Werte Q-028 offen) |
| 13 | Visual Polish | TESTING_REQUIRED (13a Map & Umgebung, 13b Halle/Lager/Ofen, 13c Mine-Shaft, 13d Licht/Effekte/Sound, 13e UI-Feinschliff; alle Teilschritte warten auf Felix' Test) |
| 14 | Balance | TESTING_REQUIRED (14a Simulation & Bericht, 14b Umsetzung D-041–D-043, 14c Drill-Stufen D-044) |
| 15 | Rare Drops & Mining Luck | TESTING_REQUIRED (15a, D-045) |
| 16 | Verkauf & Spätspiel-Geld | TESTING_REQUIRED (16a, D-046) |
| 17 | Icons | TESTING_REQUIRED (17a Erz- und Barren-Icons, 17b Kategorie-Icons) |
| 18 | Fahrzeuge aus Felix' Modellen, Map-Mitte | TESTING_REQUIRED (18a: 4 Fahrzeuge; 18b: Durchfahr-Verladestraße, D-052; 18c: Lastzug mit echten Anhängern, D-053; 18d–18g Nachbesserungen, Startauto, Verkaufskreis; 18h Mitte D-057; 18i LKW-Laden D-058; 18j Kreisel D-059; 18k Shops D-060; 18l Lastzüge im Kreisel D-061; 18m Shops größer D-062; 18n Läden innen D-063; 18o Parkplätze D-064/D-065/D-067; 18p Podium D-070; 18q Spitzhacken-Pack D-071; 18r Autohaus-Drehteller D-072; 18s großer Parkplatz D-073; 18t Rucksack-Pack D-074; 18u Drill-Pack D-075, Rucksack-Leuchten D-076; 18x Laptop Mine OS D-079; 18z Starter-Blechhütte D-081) |
| 19 | Büro-Ausbaustufen | TESTING_REQUIRED (19a: Premium-Büro als Stufe 2, D-082) |

## Setup – Details

- Rojo-Projekt `default.project.json` mit `src/shared`, `src/server`, `src/client`
- Sync-Check: `Bootstrap.server.luau` und `Bootstrap.client.luau` geben Version aus `Shared/Version` aus
- Spezifikation 00–20 und Visual References in `docs/`
- `QUESTIONS/` und `TESTING/` angelegt
- Test 2026-10-04 durch Felix in Studio (lokaler Place, Rokit 1.2.0, Rojo 7.4.4): Sync ok, Play-Output `[Server] … gestartet` und `[Client] … gestartet`, keine Fehler → USER_APPROVED

## Phase 1 – Project Skeleton – Details

Stand: 2026-10-04 · Version 0.1.0

| System | Dateien | Status |
|---|---|---|
| Zentrale Configs | `src/shared/Config/` GameConfig, BalanceConfig (TODO_BALANCE), LayoutConfig (TODO_LAYOUT), UITheme | TESTING_REQUIRED |
| Definitionen | `src/shared/Definitions/` Ores (50), Mines (100), Pickaxes, Backpacks, BuildSteps, CompanyIdentity | TESTING_REQUIRED |
| Shared Utils | `src/shared/Util/` Result, Signal, NumberFormat, Log, Leveling · `src/shared/Types.luau` | TESTING_REQUIRED |
| Remote Registry | `src/shared/Remotes.luau`, `src/server/Services/RemoteService.luau`, `src/server/Util/` RateLimiter, Validate | TESTING_REQUIRED |
| Service Bootstrap | `src/server/Bootstrap.server.luau` (Init → Start, feste Reihenfolge) | TESTING_REQUIRED |
| Controller Bootstrap | `src/client/Bootstrap.client.luau`, `src/client/Net.luau`, Controllers State/Plot | TESTING_REQUIRED |
| Data Schema v1 + DataService | `src/server/Data/DataSchema.luau`, `src/server/Services/DataService.luau`, ProfileStore (`src/server/Packages`) | TESTING_REQUIRED (Speichern erst nach Veröffentlichung testbar) |
| Plot Ownership | `src/server/Services/PlotService.luau`, `src/server/World/PlotBuilder.luau` (Platzhalter-Geometrie) | TESTING_REQUIRED |
| StreamingEnabled | `default.project.json` (Workspace) | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04, unveröffentlichter Place, DataStore im Testmodus):
- Server startet 3 Services ohne Fehler, Client 2 Controller.
- Join → Plot 1, Schild „Plot 1 / Name“, Spawn am Plot-Spawnpunkt, Plots 2–6 „Frei“.
- Profil v1 geladen: Cash 800, Level 1, XP 0/100, Starter-Rucksack 100.
- 50 Erze, 100 Minen (mine_045 = Ruby, mine_100 = Diamond), Leveling und Zahlenformat korrekt.
- Exploit-Test: GetState mit Müll-Argumenten → keine Wirkung; 7× in Folge → ab dem 6. `RATE_LIMITED`; Client-Aufrufe auf ServerToClient-Remotes werden ignoriert.
- Speichertest 2026-10-04 im veröffentlichten Place „10042026_2“ (placeId 74322463877243, API-Zugriff an): `DataStore verbunden`, 1. Play `Joins 1`, 2. Play `Joins 2` → Speichern und Laden funktionieren.
- Noch nicht getestet: zwei Spieler (Test 1.6, 1.7) → wird in Schritt 2d nachgeholt.

## Phase 2 – Vertical Slice A – Details

Phase 2 ist in Hauptschritte geteilt, nach jedem wird gestoppt: 2a Tycoon & Firma · 2b Elevator & Mine 01 · 2c Mining & Rucksack · 2d Verkauf, Cash/XP, Level-HUD, Save/Rejoin, Zwei-Spieler-Test.

### 2a – Tycoon & Firmeneinrichtung (Version 0.2.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Tycoon-Baukette (nur nächster Button, Kauf per Betreten, serverseitige Prüfung) | `src/server/Services/BuildingService.luau`, `src/shared/Definitions/BuildSteps.luau` | TESTING_REQUIRED |
| Blechhütte (Schreibtisch, Laptop, Stuhl, Bett = Spawn, Regal, Lampe) – Platzhalter | `src/server/World/BuildTemplates.luau` | TESTING_REQUIRED |
| Elevator-Käfig – nur Modell, Funktion folgt in 2b | `src/server/World/BuildTemplates.luau` | TESTING_REQUIRED |
| Firmeneinrichtung (Name mit Textfilter, Logo, Farbe) | `src/server/Services/CompanyService.luau`, `src/client/Controllers/CompanySetupController.luau` | TESTING_REQUIRED |
| Firmenschild mit Logo, Name, Akzentfarbe | `src/server/World/PlotBuilder.luau` | TESTING_REQUIRED |
| Bodenmarkierungen der Endhalle (D-002) | `src/server/World/PlotBuilder.luau`, `LayoutConfig.HallZones` | TESTING_REQUIRED |
| Meldungen (Toasts, ohne Popup-Flut) | `src/client/Controllers/NotificationController.luau`, `src/client/UI/Strings.luau` | TESTING_REQUIRED |
| UI-Grundbausteine | `src/client/UI/Create.luau`, `src/client/UI/Components/Button.luau` | TESTING_REQUIRED |
| Studio-Reset des Testspielstands | `src/server/Services/DevService.luau` (nur in Studio aktiv) | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04, Place „10042026_2“, DataStore aktiv):
- Button „BUILD OFFICE / FREE“ → Betreten → Hütte erscheint, Button weg, Firmendialog öffnet sich.
- Ungültige Eingaben abgelehnt: Name zu kurz und Steuerzeichen (`NAME_INVALID`), falsche Logo-ID oder Zahl statt Text (`INVALID_ARGUMENT`), Spam (`RATE_LIMITED`).
- Gültiger Name „  Deep   Rock Mining “ → gespeichert als „Deep Rock Mining“, Schild zeigt ⛏ + Name + Akzentfarbe, Dialog schließt.
- Danach Button „BUILD ELEVATOR / $200“ → Kauf → Cash 800 → 600, Elevator-Käfig erscheint, kein weiterer Button.
- Rejoin: Büro, Elevator, Schild, Cash 600 wiederhergestellt, Spawn auf dem Bett.
- Reset per `ServerStorage.DevTools.ResetProgress` → Ausgangszustand (Cash 800, nur Büro-Button).
- Test durch Felix 2026-10-04: Büro → Firma „Fullucks“ → Elevator ($800 → $600) → Rejoin, alles da, Spawn im Bett → USER_APPROVED.

### 2b – Elevator & Mine Shaft 01 (Version 0.3.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Elevator-Navigation (Prompt am Käfig, Besitz-, Nähe- und Level-Prüfung, Teleport) | `src/server/Services/ElevatorService.luau` | TESTING_REQUIRED |
| Minenauswahl (Liste aller 100 Minen, GO / LOCKED, Oberfläche) | `src/client/Controllers/ElevatorController.luau` | TESTING_REQUIRED |
| Übergang (Abblenden mit Shaft-Titel, leichtes Kamera-Ruckeln) | `src/client/Controllers/ElevatorController.luau` | TESTING_REQUIRED |
| Shaft-Anzeige oben mittig in der Mine | `src/client/Controllers/ElevatorController.luau` | TESTING_REQUIRED |
| Mine-Shaft-Raum je Plot (Podest mit Treppe, Käfig, 2 Erzadern mit Holzstützen, Lampen, Kisten, Fässer) – Platzhalter | `src/server/World/MineShaftBuilder.luau`, `LayoutConfig.MineShaft` | TESTING_REQUIRED |
| Umkonfiguration je Mine (Erzfarbe, Felsfarbe ab Mine 30 dunkler, Schild) | `MineShaftBuilder.configure`, `Ores.Color`, `Mines.RockColor` | TESTING_REQUIRED |
| Mine-Atmosphäre (lokal kein Oberflächen-Dunst) | `src/client/Controllers/ElevatorController.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Prompt „Use Elevator“ am eigenen Käfig öffnet „SELECT MINE“: Mine 01 GO, Mine 02–100 „LOCKED · Coming soon“ (Level-Anforderungen sind TODO_BALANCE).
- Fahrt in Mine 01: Abblenden, Ankunft im Käfig, Anzeige „MINE SHAFT 01 · COAL“.
- Abgelehnt: gesperrte Mine (`NOT_AVAILABLE`), unbekannte ID oder Zahl (`INVALID_ARGUMENT`), Ziel = aktueller Ort (`ALREADY_DONE`), Fahrtwunsch weit weg vom Käfig (`NOT_AVAILABLE`).
- Rückfahrt zur Oberfläche: Anzeige verschwindet, Dunst wieder normal.
- Tod in der Mine → Respawn im Bett, Ort = Oberfläche.

Rückmeldung Felix (2026-10-04) und Überarbeitung:
- Abbauplätze nicht wie im Referenzbild angeordnet → jetzt Platz 1 hinten links, Platz 2 rechts an der Wand, jeweils großer Erzhaufen vor einer offenen Erzwand; Korb mittig hinten (`LayoutConfig.MineShaft`).
- BUG-001: Käfig in der Mine nicht verlassbar → behoben (siehe `TESTING/BUGS.md`).
- Elevator zu billig → neuer gemeinsamer Förderkorb für Oberfläche und Mine: I-Träger-Rahmen, Gitterstäbe, Schiebegitter-Tor, Förderturm mit Seilrad und Kreuzverband, Bedienpult mit Leuchttastern, Warnleuchte (leuchtet während der Fahrt), Innenlampe (`src/server/World/ElevatorCageBuilder.luau`). Oben auf Schachtrahmen mit Rampe, unten auf Podest mit Treppe und Geländer.
- Holzbalken ohne Sinn → Türstockausbau an Rück- und Seitenwänden (Stempel, Kappe, Kopfbänder, Bretterverschalung, Laternen), an den Abbauplätzen schwerer Stützrahmen über der offenen Erzwand; dunkles, unterschiedlich getöntes Grubenholz. Fels dunkler.
- Zweite Rückmeldung Felix (2026-10-04): „Die zwei Haufen vor den Abbauplätzen müssen weg, damit Platz ist für die Miner, sonst alles gut.“ → Erzhaufen und Kiste/Spitzhacke davor entfernt, Fläche vor der Erzwand ist frei; Abbauzone liegt jetzt direkt vor der Erzwand (16 × 12).
- Status 2b: USER_APPROVED (Freigabe „sonst alles gut“, Haufen-Änderung von mir per Studio-Test geprüft).

### 2c – Mining & Rucksack (Version 0.4.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Starter-Spitzhacke als Tool (Platzhalter aus Parts, keine Scripts im Tool) | `src/server/World/ToolBuilder.luau`, Vergabe in `MiningService` | TESTING_REQUIRED |
| Servervalidiertes Mining: Ort = Mine, Spitzhacke in der Hand, eigener Slot, Abstand ≤ 7, Cooldown nach Mining Speed, Rucksackkapazität; Menge = Mining Power; Erz = Erz der Mine | `src/server/Services/MiningService.luau`, `GameConfig.Mining` | TESTING_REQUIRED |
| Rare-Drop-Einhängepunkt (`rollRareDrop`, liefert noch nichts, D-006) | `MiningService` | TESTING_REQUIRED |
| Client: Klick → zur Erzwand drehen → Schlag-Animation → Hit-Anfrage → bei Bestätigung Brocken-Effekt, „+1 Coal“, leichtes Kamera-Ruckeln | `src/client/Controllers/MiningController.luau` | TESTING_REQUIRED |
| Rucksackanzeige unten rechts (in der Mine oder mit Inhalt), „BACKPACK FULL“ rot | `src/client/Controllers/BackpackHudController.luau` | TESTING_REQUIRED |
| Studio-Testwerkzeug Rucksack füllen | `DevService` → `ServerStorage.DevTools.FillBackpack` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Spitzhacke liegt nach Join im Inventar (Hotbar 1).
- An der Oberfläche: `NOT_IN_MINE`; ohne Spitzhacke in der Hand: `NO_PICKAXE`.
- In Mine 01 vor der Erzwand: +1 Coal pro Hit, Rucksack zählt hoch (Anzeige z. B. „12 / 100“).
- Zweiter Hit sofort danach: `COOLDOWN`; anderer Slot zu weit weg: `TOO_FAR`; Slot 7, Text, 1.5: `INVALID_ARGUMENT`.
- Rucksack auf 99 gefüllt → ein Hit → 100/100 → nächster Hit `BACKPACK_FULL`, Anzeige „BACKPACK FULL“ rot.
- Rucksack danach wieder auf 0 gesetzt.
- Test durch Felix 2026-10-04: alles getestet, funktioniert → USER_APPROVED.

### 2d – Verkauf, Cash & Mining Level (Version 0.5.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Verkaufsgebäude in der Mitte (Holz/Glas, grünes „$ SELL“-Schild, Vordach, Tresen, „ORE BUYER“-Tafel, markierte Fahrzeug-Verkaufszone ohne Funktion) – Platzhalter | `src/server/World/SellingBuilder.luau`, `LayoutConfig.SellingBuilding` | TESTING_REQUIRED |
| Verkauf am Tresen: Prompt „Sell Ore“ → Fenster mit Rucksackinhalt, Schätzwert und XP → SELL ALL; Server prüft Nähe, rechnet Geld (Menge × SellValue) und XP (Menge × XPValue) getrennt, atomar, Erze ohne Balancewert bleiben | `src/server/Services/SellingService.luau`, `src/client/Controllers/SellController.luau` | TESTING_REQUIRED |
| Mining XP nur beim Verkauf, Level-Ups über `Leveling.addXP` (kein Maximallevel) | `SellingService`, `src/shared/Util/Leveling.luau` | TESTING_REQUIRED |
| HUD: Geld oben rechts (zählt flüssig hoch), Mining Level + XP-Balken unten mittig über der Hotbar (Firmenfarbe als Akzent), „SOLD“- und „LEVEL UP!“-Meldung | `src/client/Controllers/HudController.luau` | TESTING_REQUIRED |
| Speichern nach Verkauf (RequestSave) | `SellingService` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Verkaufsgebäude steht vorne in der Mitte an der Straße Richtung Plot 5, Eingang zur Straße.
- Leerer Rucksack: `NOTHING_TO_SELL`; zu weit vom Tresen: `TOO_FAR`.
- 99 Coal verkauft → +$99, +99 XP, HUD $600 → $699, „99 / 100 XP“; zweiter Verkauf `NOTHING_TO_SELL`.
- 5 Coal verkauft → Level 2, 4 / 282 XP, „LEVEL UP!“-Meldung, XP-Balken in Firmenfarbe.
- Noch offen: Zwei-Spieler-Test (1.6, 1.7, 2a.9, 2b.7) – kann nur Felix starten.
- Freigabe Felix 2026-10-04 („passt“). Der Zwei-Spieler-Test wurde dabei nicht ausdrücklich bestätigt und bleibt in der Regression-Checkliste offen.

## Phase 3 – Vertical Slice B – Details

Laut D-004 kommen Worker erst mit dem Lager (Phase 4). Phase 3 umfasst daher Equipment-Shop, bessere Ausrüstung und Mine 02.

### 3a – Equipment-Shop & Mine 02 (Version 0.6.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Equipment-Shop-Gebäude links der Mitte (blau, „⛏ EQUIPMENT“, Spitzhacken an der Wand, Rucksäcke auf dem Tisch, Tresen) – Platzhalter | `src/server/World/EquipmentShopBuilder.luau`, `LayoutConfig.EquipmentShop` | TESTING_REQUIRED |
| Kaufen/Ausrüsten serverseitig (Kategorie + ID vom Client, Preis/Level aus Definitionen, Nähe zum Tresen, kein Doppelkauf, nur besessene Items ausrüsten, Kauf rüstet direkt aus) | `src/server/Services/ShopService.luau` | TESTING_REQUIRED |
| Shop-Fenster mit Reitern, Stats-Vergleich alt → neu, Status EQUIPPED/EQUIP/BUY/LOCKED/COMING SOON | `src/client/Controllers/ShopController.luau` | TESTING_REQUIRED |
| Ausrüstung: Iron Pickaxe ($1.000, Lv 2), Reinforced Backpack (1.000 Kapazität, $1.000, Lv 2); Steel Pickaxe (3 Erz/Schlag, 1,25/s, $3.000, Lv 4), Cargo Pack (2.500, $3.500, Lv 4) (D-017, D-019); Minenpreis-Formel ab Mine 03 ($3.000, +50 % je Mine) | `Definitions/Pickaxes.luau`, `Definitions/Backpacks.luau` | TESTING_REQUIRED |
| Hackenkopf-Farbe je Stufe, Tool wechselt beim Ausrüsten | `ToolBuilder`, `MiningService.RefreshPickaxe` | TESTING_REQUIRED |
| Mine 02 ab Level 3, „NEW MINE UNLOCKED“ nach Level-Up | `BalanceConfig.MineUnlocks`, `HudController` | TESTING_REQUIRED |
| Studio-Testwerkzeug Geld setzen | `DevService` → `ServerStorage.DevTools.SetCash` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Shop-Prompt öffnet „EQUIPMENT“: Starter = EQUIPPED, Iron = BUY $1K mit Vergleich „1 → 2“, Steel = COMING SOON.
- Abgelehnt: zu wenig Geld (`NOT_ENOUGH_MONEY`), Steel (`NOT_AVAILABLE`), falsche Kategorie/ID (`INVALID_ARGUMENT`), nicht besessenes Item ausrüsten (`NOT_OWNED`), doppelt (`ALREADY_DONE`).
- Mit $2.500: Iron Pickaxe + Reinforced Backpack gekauft → $500, Tool = Iron, Rucksack „0 / 1,000“; Wechsel Starter ↔ Iron tauscht das Tool.
- 300 Coal verkauft → Level 3 → „NEW MINE UNLOCKED · MINE 02 · COAL“; Fahrt in Mine 02 ok („MINE SHAFT 02 · COAL“), Mine 03 gesperrt.
- Freigabe Felix 2026-10-04 („alles gut, nächster Schritt“).

## Phase 4 – Storage + Worker – Details

Schritte: 4a Halle & Lager · 4b Worker (Mining/Transport, Lohn, Rückstau) · 4c Laptop-Apps (Dashboard, Employees, Storage, Elevator).

### 4a – Halle & Lager (Version 0.7.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Bauschritte Wände ($1.500, Lv 3), Dach ($2.500, Lv 4), Lager ($5.000, Lv 5) (D-002, D-020) | `Definitions/BuildSteps.luau`, `LayoutConfig.BuildButtons` | TESTING_REQUIRED |
| Hallenwände mit Sockel, Fensterband, Stützen und offenem Rolltor; Flachdach mit Oberlichtern und Hallenleuchten – Platzhalter | `src/server/World/HallTemplates.luau` | TESTING_REQUIRED |
| Lager: Regale mit Kisten, Silo mit Füllanzeige „STORAGE x / 1,000“ (grün/gelb/rot), Terminal (D-010) | `HallTemplates.buildStorage` | TESTING_REQUIRED |
| Lager-Service: Rucksack abladen (bis Kapazität, Rest bleibt), Material entnehmen (bis Rucksack voll), nur Besitzer am Terminal; API `GetFree`/`Add` für Worker (4b) | `src/server/Services/StorageService.luau` | TESTING_REQUIRED |
| Lagerfenster (Füllstand, Bestand, TAKE, DEPOSIT BACKPACK) | `src/client/Controllers/StorageController.luau` | TESTING_REQUIRED |
| Datenschema v2 mit Migration v1 → v2 (Storage) | `src/server/Data/DataSchema.luau` | TESTING_REQUIRED |
| Studio-Testwerkzeug Level setzen | `DevService` → `DevTools.SetLevel` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Bestehender Spielstand v1 wurde beim Laden auf v2 migriert („geladen: v2“), alle Daten erhalten.
- Buttons in Reihenfolge: BUILD WALLS $1,500 → BUILD ROOF (bei Level 3: „Requires Mining Level 4“, kein Kauf) → nach Level 5: Roof → BUILD STORAGE $5,000 → alle Modelle stehen.
- 600 Coal abgeladen → Silo „600 / 1,000“; 100 entnommen; ungültige Erz-ID/Menge abgelehnt; Fenster öffnet über den Terminal-Prompt.
- 900 im Rucksack, Lager 500 frei → 500 abgeladen, 400 bleiben im Rucksack, danach `STORAGE_FULL`, Silo-Balken rot.
- Freigabe Felix 2026-10-04 („geht alles, machen wir weiter“).

### 4b – Worker & Laptop (Version 0.8.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Worker-Werte (Einstellung, Lohn, Rate, Puffer, Elevator) – Platzhalter Q-018 | `BalanceConfig.Workers`, `BalanceConfig.Elevator`, `Definitions/WorkerRoles.luau` | TESTING_REQUIRED |
| Datenschema v3 (Workers, WorkerSeq, Production-Puffer) mit Migration v2 → v3 | `src/server/Data/DataSchema.luau` | TESTING_REQUIRED |
| Einstellen/Entlassen am Laptop (nur mit Lager, nur am eigenen Laptop, Slot frei, Mine freigeschaltet, Geld), Lohn jede Minute, Unbezahlte pausieren | `src/server/Services/WorkerService.luau` | TESTING_REQUIRED |
| Zentraler Produktionstakt: Mining → Slot-Puffer → Transport → Elevator-Puffer → Fahrt → Lager, Rückstau statt Vernichtung, Status je Worker | `src/server/Services/ProductionService.luau` | TESTING_REQUIRED |
| Worker-Figuren in der Mine (nur Darstellung, Helm/Weste, Hacken bzw. Kiste tragen, keine Kollision mit Spielern) | `src/server/Services/WorkerVisualService.luau` | TESTING_REQUIRED |
| Laptop mit Kamera-Zoom, App-Leiste, EMPLOYEES-App (Minen-Reiter, 4 Slots, HIRE/FIRE, Status, Lohn, Puffer/Elevator-Anzeige) | `src/client/Controllers/LaptopController.luau`, Laptop-Prompt in `BuildTemplates` | TESTING_REQUIRED |
| Gebündelte Snapshots für Produktion (alle 2 s) | `DataService.MutateQuiet` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Migration v2 → v3 beim Laden („geladen: v3“), alle Daten erhalten.
- Einstellen: Mining Slot 1 (w1) und Transport Slot 1 (w2) ok; gleicher Slot → `SLOT_TAKEN`; Slot 3 / Rolle „Boss“ → `INVALID_ARGUMENT`; gesperrte Mine → `NOT_AVAILABLE`.
- Laptop-Prompt öffnet den Laptop mit Firmenname, EMPLOYEES zeigt Worker mit Status „Working“ und Lohn.
- Lohn: jede Minute $9 abgezogen ($5 + $4), keine Unbezahlten.
- Produktion: Lager in 22 s von 445 auf 455 (≈ 30 Kohle/Min eines Mining-Workers).
- In Mine 01: 2 Worker-Figuren sichtbar (Mining-Worker an der Wand, Transport-Worker mit Kiste).

### 4c – Laptop-Apps & Upgrades (Version 0.9.0) – USER_APPROVED

| System | Dateien | Status |
|---|---|---|
| Upgrade-Stufen Lager (4) und Elevator (5) – bestätigt (D-022) | `BalanceConfig.Storage.Upgrades`, `BalanceConfig.Elevator.Upgrades`, `Definitions/Upgrades.luau` | TESTING_REQUIRED |
| Upgrade kaufen (Remote `BuyUpgrade`): Gebäude vorhanden, am eigenen Laptop, Level, Geld, nächste Stufe; Stufe aus gespeicherter Kapazität (kein neues Datenfeld, keine Migration) | `src/server/Services/UpgradeService.luau` | TESTING_REQUIRED |
| Laptop DASHBOARD (Level/XP, Cash, Lager mit Balken, Mitarbeiter nach Status, Produktion Erz/Min + Elevator-Füllstand) | `LaptopController.luau` | TESTING_REQUIRED |
| Laptop STORAGE (Belegung mit Balken, Bestand je Erz, Upgrade-Karte) | `LaptopController.luau` | TESTING_REQUIRED |
| Laptop ELEVATOR (Kapazität pro Fahrt, Takt, max. Erz/Min, Inhalt, Status Idle/Transporting/Storage Full, Upgrade-Karte) | `LaptopController.luau` | TESTING_REQUIRED |
| Laptop startet auf DASHBOARD; Fehlermeldungen zeigen Preis/Level | `LaptopController.luau` | TESTING_REQUIRED |
| DevTool `SetCapacities(player, lager, elevator)` (nur Studio) | `DevService.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Ungültige Art → `INVALID_ARGUMENT`; Lager 1.000 → 2.500 für $3.000 (Lv 5); nächste Stufe bei Lv 5 → `LEVEL_TOO_LOW`; Elevator 100 → 200 für $2.000; zu wenig Geld → `NOT_ENOUGH_MONEY`; 40 Studs vom Laptop weg → `TOO_FAR`.
- Elevator bis 1.000 durchgekauft (−$75.000), danach `ALREADY_DONE`; App zeigt „MAX LEVEL“.
- DASHBOARD zeigt Level 12, $124.99K, Lager 529 / 2,500, 2 Mitarbeiter (1 Active · 1 Waiting), 30 ore / min, Elevator 3 / 1,000.
- STORAGE: Upgrade-Button in der App gedrückt → 2.500 → 5.000, Karte springt auf „Upgrade 2 / 4“.
- Felix' Profil danach zurückgesetzt (Level 5, $6.473, Lager 1.000, Elevator 100). XP im Level ist dabei auf 0 gefallen (vorher 1.000 / 1.118).
- Freigabe Felix 2026-10-04 („passt“).

## Phase 5 – Drill – Details

Schritte: 5a Machine-Shop & Drill-Kauf ins Inventar · 5b Platzieren in der Mine, Produktion, Animation, Entfernen, Laptop-Anzeige.

### 5a – Machine-Shop & Drills (Version 0.10.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Drill-Definitionen MK1–MK3 (Level, Preis, Erz pro Zyklus, Zykluszeit, Output-Puffer) – Vorschlag Q-020, `TODO_BALANCE` | `src/shared/Definitions/Drills.luau` | TESTING_REQUIRED |
| Datenschema v4: `Machines.Drills` (Instanz-ID je Exemplar, Typ, Mine/Slot wenn platziert) + `Machines.Seq`, Migration v3 → v4; Snapshot `Drills` | `DataSchema.luau`, `Types.luau`, `DataService.luau` | TESTING_REQUIRED |
| Drill-Modell (Kufenrahmen, Motorgehäuse, Ausleger mit Hydraulik, Bohrkopf mit Zähnen, Auswurfschacht, Bedienpult, Statuslampe; Größe je Stufe) | `src/server/World/DrillModelBuilder.luau` | TESTING_REQUIRED |
| Machine-Shop in der Mitte (hinten rechts zwischen den Straßen zu Plot 2 und 3): Trapezblech orange, Stahlstützen, offenes Rolltor, Plattform mit MK1/MK3, Werkzeugwand, Werkbank, Tresen mit Prompt | `src/server/World/MachineShopBuilder.luau`, `LayoutConfig.MachineShop` | TESTING_REQUIRED |
| Drill-Kauf (Remote `BuyMachine`): am Tresen, Level, Geld; mehrfach kaufbar, landet unplatziert im Inventar | `ShopService.luau`, `Remotes.luau` | TESTING_REQUIRED |
| Shop-Fenster für beide Shops, Machine-Shop mit Reiter DRILLS: Produktion/Min, Output-Puffer, Inventar Owned/Placed/Available, BUY/LOCKED | `ShopController.luau`, `Strings.luau` | TESTING_REQUIRED |
| DevTool `ClearDrills(player)`; Edit-Vorschau zeigt den Machine-Shop | `DevService.luau`, `plugin/EditPreview.server.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-04):
- Migration v3 → v4 beim Laden („geladen: v4“), alle Daten erhalten.
- Machine-Shop steht (408 Teile), Front mit Schild „MACHINES“ und offenem Rolltor, Plattform mit Drill MK1 und MK3 (Screenshots geprüft).
- Kauf: ungültige ID → `INVALID_ARGUMENT`; MK1 bei Level 5 → `LEVEL_TOO_LOW`; bei Level 6 zwei MK1 gekauft (d1, d2), dritter → `NOT_ENOUGH_MONEY`; MK2 → `LEVEL_TOO_LOW`; 60 Studs vom Tresen → `TOO_FAR`.
- Shop-Fenster: „MACHINES“, Reiter DRILLS, MK1 „Owned 2 · Placed 0 · Available 2“, MK2/MK3 „LOCKED“. Equipment-Shop danach unverändert.
- Gekaufte Drills nach Stop → Play erhalten. Felix' Profil danach zurückgesetzt (Level 5, $6.473, keine Drills).

### 5b – Drills in der Mine (Version 0.11.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Slot-Prompt „Manage Slot“ an jedem Mining-Slot (Pfosten mit Schild im Raum) | `MineShaftBuilder.luau` | TESTING_REQUIRED |
| Drill platzieren/entfernen (Remotes `PlaceDrill`, `RemoveDrill`, Event `OpenSlotMenu`): nur eigene Mine, in der man steht, Lager gebaut, Slot frei (kein Worker/Drill), freies Exemplar; Entfernen in der Mine oder am Laptop; Puffer bleibt erhalten | `src/server/Services/DrillService.luau` | TESTING_REQUIRED |
| Mining-Slot ist Worker ODER Drill: Einstellen auf Drill-Slot → `SLOT_TAKEN` | `WorkerService.luau` | TESTING_REQUIRED |
| Produktion: Drill liefert OrePerCycle alle CycleSeconds in den Slot-Puffer, Puffer wächst um OutputCapacity, voll → „OutputFull“ (Zyklus steht, nichts geht verloren); Status per `WorkerStatus` + Signal `StatusChanged` | `ProductionService.luau` | TESTING_REQUIRED |
| Drill-Modelle in der Mine (nur solange der Besitzer drin ist), Statuslampe Grün/Orange, Staub- und Steinpartikel nur im Betrieb, Kollision mit Spielern, nicht mit Worker-Figuren | `src/server/Services/DrillVisualService.luau`, `DrillModelBuilder.luau` | TESTING_REQUIRED |
| Bohrkopf dreht, Motor vibriert (Client, nur bei „Running“ und in Sichtweite) | `src/client/Controllers/DrillAnimController.luau` | TESTING_REQUIRED |
| Slot-Fenster: Worker-Hinweis / Drill mit Status und REMOVE / verfügbare Drills mit PLACE | `src/client/Controllers/DrillSlotController.luau` | TESTING_REQUIRED |
| Transport-Worker holen am Auswurf des Drills ab | `WorkerVisualService.luau` | TESTING_REQUIRED |
| Laptop: EMPLOYEES zeigt Drill im Mining-Slot (Status, Rate, REMOVE); neue App PRODUCTION (platzierte Drills mit Status, Inventar); Dashboard-Produktion inkl. laufender Drills | `LaptopController.luau`, `Strings.luau` | TESTING_REQUIRED |
| Client-Status zentral im StateController (`GetStatus`, `StatusChanged`) | `StateController.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-05):
- MK1 (d3) und MK2 (d4) gekauft, in Mine 01 gefahren.
- Platzieren: Slot 1 mit Worker → `SLOT_TAKEN`; Slot 3 → `INVALID_ARGUMENT`; Mine 02 (nicht dort) → `NOT_IN_MINE`; MK3 nicht im Besitz → `NOT_OWNED`; MK2 auf Slot 2 → OK; nochmal → `SLOT_TAKEN`.
- Drill-Modell steht im Slot (Bohrspitze 0,8 Studs vor der Wand, berührt nur das Erzflöz), Status „Running“, Partikel an; Slot-Pfosten überschneidet nichts.
- Produktion: Puffer 202 → 228 in 12 s (MK2 + Worker), Lager war voll → Rückstau korrekt, nichts verloren.
- Entfernen in der Mine: ungültige ID → `NOT_OWNED`, OK, zweites Mal → `ALREADY_DONE`; Modell weg, Puffer bleibt (264).
- An der Oberfläche fern vom Laptop entfernen → `TOO_FAR`; am Laptop: Einstellen auf Drill-Slot → `SLOT_TAKEN`; REMOVE in EMPLOYEES → Drill im Inventar.
- Laptop: DASHBOARD „90 ore / min“ (Worker 30 + MK1 60); PRODUCTION listet „Drill MK1 – MINE 01 · Mining Slot 2 · Running“ und „Drill MK2 × 1 available“; EMPLOYEES zeigt Slot 2 mit Drill.
- Slot-Fenster (über das Server-Event geöffnet): leerer Slot zeigt MK1/MK2 mit PLACE → PLACE platziert, Fenster zeigt danach Drill mit Status und REMOVE; Slot mit Worker zeigt den Hinweis.
- Stop → Play: platzierter Drill und Inventar erhalten. Felix' Profil danach zurückgesetzt (Level 5, $6.473, keine Drills); der Slot-Puffer von Mine 01 ist durch den Test auf 409 gestiegen.
- Nicht selbst prüfbar: Der Prompt selbst ließ sich im Hintergrund-Fenster nicht auslösen (wie zuvor beim Laptop), und Screenshots aus der Mine waren schwarz (Studio-Fenster im Hintergrund rendert nicht). Optik, Drehung und Prompt bitte in Studio ansehen.

## Phase 6 – Garage & Vehicles – Details

Felix hat am 2026-10-05 die Tests zurückgestellt („arbeite erst mal weiter“). Phase 6 wurde deshalb in einem Zug gebaut (6a–6c) und per Studio-MCP selbst getestet.

### 6a – Garage, Fahrzeughaus, Kauf (Version 0.12.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Fahrzeug-Definitionen Utility Pickup / Utility Van / Box Truck (Kapazität, Top Speed, Beschleunigung, Preis, Level) – Vorschlag Q-021, `TODO_BALANCE` (Pickup-Kapazität 1.000 fest) | `src/shared/Definitions/Vehicles.luau` | TESTING_REQUIRED |
| Bauschritt Garage nach dem Lager ($10.000, Level 7 – Q-021) | `BuildSteps.luau`, `LayoutConfig.BuildButtons/Garage` | TESTING_REQUIRED |
| Garage: 2 Stellplätze mit Markierung und Nummer, Leuchtring „VEHICLES“, Verladeturm mit Auslegern und Schurren über beiden Stellplätzen, Werkstatt-Details, Akzente in Firmenfarbe | `src/server/World/GarageTemplate.luau`, `BuildingService` (CompanyAccent) | TESTING_REQUIRED |
| Fahrzeugmodelle (Pickup mit Ladefläche, Kastenwagen, LKW mit Koffer; Lampen, Spiegel, Firmenstreifen und Firmenname an der Tür) | `src/server/World/VehicleModelBuilder.luau` | TESTING_REQUIRED |
| Fahrzeughaus in der Mitte (rechts, rot): Glasfront, Drehteller mit Pickup und Box Truck, Tresen | `src/server/World/VehicleShopBuilder.luau`, `LayoutConfig.VehicleShop` | TESTING_REQUIRED |
| Fahrzeugkauf (Remote `BuyVehicle`): je Typ einmal, nur mit Garage, Level, Geld; Shop-Reiter VEHICLES mit Kapazität/Top Speed/OWNED | `ShopService.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Datenschema v5: `Vehicles.Owned` (Instanz-ID, Typ, Ladung, Stellplatz) + `Vehicles.Seq`, Migration v4 → v5 | `DataSchema.luau`, `Types.luau`, `DataService.luau` | TESTING_REQUIRED |

### 6b – Ausparken, Fahren, Rolltor (Version 0.12.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Leuchtring öffnet die Fahrzeugauswahl (nur Besitzer, nicht im Fahrzeug); DRIVE / PARK AWAY / RESET; max. 2 Fahrzeuge in der Halle (D-016), Spieler sitzt direkt am Steuer | `src/server/Services/VehicleService.luau`, `src/client/Controllers/GarageController.luau` | TESTING_REQUIRED |
| Fahrphysik: schweres Chassis, Hinterradantrieb (Motor), Lenkung über Achsschenkel (Servo), Fahrer besitzt die Physik; kontrollierte Beschleunigung, Motorbremse, Lenkwinkel nimmt mit Tempo ab, Rückwärts langsamer | `VehicleModelBuilder.luau`, `src/client/Controllers/DrivingController.luau` | TESTING_REQUIRED |
| Nur der Besitzer kann fahren; Fahrzeuge kollidieren nicht mit anderen Fahrzeugen, Spielern, Worker-Figuren | `VehicleService.luau` | TESTING_REQUIRED |
| Fahranzeige (Tempo, Ladung, RESET VEHICLE) | `DrivingController.luau` | TESTING_REQUIRED |
| Glas-Rolltor in der Hallentür, rollt sich bei Annäherung (Spieler oder gefahrenes Fahrzeug) hoch, schließt nach 3 s | `GarageTemplate.luau`, `VehicleService.luau` | TESTING_REQUIRED |
| Fahrzeuge mit Stellplatz stehen nach Rejoin wieder in der Halle; beim Verlassen verschwinden sie, Ladung bleibt im Profil | `VehicleService.luau` | TESTING_REQUIRED |

### 6c – Verladeturm und Verkauf aus dem Fahrzeug (Version 0.12.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Prompt „Load Vehicle“ an den Schurren; Ladefenster mit Kapazität, je Material Lager/Fahrzeug, LOAD 100 / LOAD ALL, LOAD EVERYTHING, UNLOAD ALL; Transfer atomar (Lager − n / Fahrzeug + n) | `src/server/Services/LoadingService.luau`, `src/client/Controllers/LoadingController.luau` | TESTING_REQUIRED |
| Sichtbare Ladung auf der Ladefläche (kosmetisch) | `VehicleModelBuilder.setCargoVisual` | TESTING_REQUIRED |
| Fahrzeugverkauf: Einfahren mit Ladung in die Verkaufszone öffnet „SELL CARGO“, SELL ALL verkauft die Ladung (Geld und XP getrennt aus den Erzwerten), Fahrzeug danach leer | `SellingService.luau`, `SellController.luau` | TESTING_REQUIRED |
| DevTools `ClearVehicles(player)`, `SetBuilding(player, stepId, built)` | `DevService.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-05):
- Migration v4 → v5 beim Laden („geladen: v5“).
- Garage über den Bau-Button gekauft; Akzente (Turm-Band) in der Firmenfarbe; keine Überschneidung der Garage mit Wänden, Lager, Büro (Overlap-Prüfung).
- Kauf: ungültige ID → `INVALID_ARGUMENT`; Pickup (v1) OK; zweites Mal → `ALREADY_DONE`; Box Truck (v2) und Van (v3) OK; Geldabzug korrekt.
- Leuchtring öffnet „GARAGE · Bays in use 0 / 2“ mit allen Fahrzeugen; DRIVE setzt den Spieler ans Steuer.
- Fahren: Pickup 3 s W → 38 Studs geradeaus, bleibt aufrecht, fährt durch das sich öffnende Rolltor; W+D → Rechtskurve (−15°), nach dem Loslassen Stillstand (Bremse). Box Truck: 74 Studs bis auf die Zufahrt, stabil.
- PARK AWAY fern vom Ring → `TOO_FAR`; RESET → zurück auf Stellplatz 1, Spieler sitzt wieder am Steuer.
- Zwei Fahrzeuge in der Halle, drittes DRIVE → `BAYS_FULL`; PARK AWAY → OK, zweites Mal → `ALREADY_DONE`.
- Rejoin: Box Truck steht wieder auf Stellplatz 2.
- Beladen: ohne Fahrzeug unter dem Turm → `NO_VEHICLE`; ungültiges Erz → `INVALID_ARGUMENT`; LOAD 100 → 100; LOAD EVERYTHING → 900; danach `NOTHING_TO_LOAD`; UNLOAD ALL → 1.000 zurück; Ladefläche zeigt Ladung.
- Ladefenster (über Server-Event geöffnet) zeigt „LOAD VEHICLE · Box Truck · 1,000 / 6,000“ mit allen Knöpfen.
- Fahrzeug in die Verkaufszone gesetzt → „SELL CARGO“ öffnet sich automatisch mit 1.000 Coal ($1K, +1.000 XP); SELL ALL → +$1.000, +1.000 XP, Fahrzeug leer; nochmal → `NOTHING_TO_SELL`; fremde ID → `NOT_OWNED`.
- Tresen-Verkauf aus dem Rucksack unverändert (50 Coal → $50).
- Keine Fehler in der Konsole. Felix' Profil danach zurückgesetzt (Level 5, $6.473, Garage entfernt, keine Fahrzeuge).
- Nicht selbst prüfbar: Optik (Studio rendert im Hintergrund nicht), die Prompts selbst (Ring wurde per Betreten getestet, Turm-Prompt und Fahrgefühl bitte selbst ausprobieren).

### Rückmeldung Felix zu Phase 6 (2026-10-05) – umgesetzt, TESTING_REQUIRED

| Änderung | Dateien | Status |
|---|---|---|
| Verladeturm neu: ca. 22 Studs hohes Gitter-Gerüst mit Silo, Zuführrohr „FROM STORAGE“, Ausleger mit ausfahrbaren Teleskop-Schurren, Lampe und Anzeige je Stellplatz (D-025) | `GarageTemplate.luau` | TESTING_REQUIRED |
| Automatisches Beladen: Fahrzeug steht still unter der Schurre → direkt aus dem Lager, alles Verkaufbare, wertvollstes zuerst, 100/s (D-029); manuelles Beladen samt Fenster entfernt (D-025) | `LoadingService.luau`, `LoadingController.luau` (gelöscht) | TESTING_REQUIRED |
| Fahrphysik über A-Chassis 1.7.2 (MPL-2.0): unsere Karosserie auf dem Kit, Federung, Automatik (schaltet im Stand selbst in D/R), Tacho und Motorsound von A-Chassis; Abstimmung je Fahrzeug (D-026). Kit liegt in der Place-Datei unter `ServerStorage.Vendor.AChassis` | `VehicleModelBuilder.buildAChassis`, `VehicleService`, `DrivingController` (nur noch Ladung/RESET), `licenses/A-Chassis-LICENSE.txt` | TESTING_REQUIRED |
| Fahrzeughaus neu: 72 × 56 Glas-Showroom mit umlaufender Glasfassade, auskragendem Dach mit Lichtband, roter Attika, LED-Wand, drei Drehtellern (alle Fahrzeuge), Lounge, Pylon (D-027) | `VehicleShopBuilder.luau`, `LayoutConfig.VehicleShop` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-05):
- A-Chassis-Paket geprüft: keine nachgeladenen Fremd-Module (require mit Asset-ID), kein loadstring/getfenv/HTTP; Lizenz MPL-2.0. Plugins GForces/Tires/Controls/Ignition entfernt.
- Pickup, Van, Box Truck initialisieren ohne Fehler, Räder auf dem Boden, aufrecht. Pickup: W 4 s → 161 Studs, schaltet selbst in Gang 2, 71 Studs/s.
- Turm: geparkter Pickup wurde automatisch voll geladen (Anzeige „FULL · 1,000 / 1,000“, Lampe blau); nach Verkauf und Rückkehr wurde das Lager (429) komplett geladen, danach „STORAGE EMPTY“; Ladung auf der Ladefläche sichtbar.
- Fahrzeughaus: keine Überschneidung mit den anderen Gebäuden der Stadtmitte.
- Felix' Profil danach zurückgesetzt (Level 7, $83.658); die 429 Coal aus seinem Lager liegen jetzt im Pickup.
- Gefunden und behoben: Ladefläche liegt bei A-Chassis im Untermodell „Body“ → Suche nach „CargoFill“ rekursiv.

### 7a – Minenkauf & Schmelzer (Version 0.13.0, vorgezogen nach D-024) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Minenkauf ab Mine 03 im Elevator-Menü (Level + Geld, der Reihe nach), Popup „NEW MINE FOR SALE“; Level Mine 03–08 bestätigt (D-028) | `Mines.luau`, `ElevatorService`, `ElevatorController`, `HudController`, `BalanceConfig.MineUnlocks` | IMPLEMENTED |
| Rezepte (nur Metalle, D-011) und Barren mit Werten (Copper/Tin/Iron, D-028); gemeinsames Materialverzeichnis für Erze und Barren | `Recipes.luau`, `Materials.luau`, `BalanceConfig.BarValues` | IMPLEMENTED |
| Datenschema v6: `Smelter` (Input, Output, Priority), Migration v5 → v6 | `DataSchema.luau`, `Types.luau`, `DataService.luau` | IMPLEMENTED |
| Schmelzer-Gebäude (Bauschritt nach der Garage): Hochofen mit Glut/Feuer/Funken/Rauch nur im Betrieb, Trichter, Barrenablage, Kamin, Terminal mit Anzeige, Förderband-Anschlüsse | `SmelterTemplate.luau` | IMPLEMENTED |
| Verarbeitung (1-s-Takt), Rezeptwahl (Priorität, sonst wertvollster Barren), Befüllen/Abholen am Terminal, Laptop PRODUCTION zeigt den Schmelzer | `SmelterService.luau`, `SmelterLogic.luau`, `SmelterController.luau`, `LaptopController.luau` | IMPLEMENTED |
| DevTools `AddStorage(player, id, n)`, `SetMineUnlocked(player, mineId, bool)` | `DevService.luau` | IMPLEMENTED |

Selbsttest per Studio-MCP (2026-10-06):
- Minenkauf: Fahrt in Mine 03 ohne Kauf → `NOT_OWNED`; Mine 04 vor Mine 03 → `NOT_AVAILABLE`; Mine 02 (kostenlos) → `INVALID_ARGUMENT`; Mine 03 → OK ($3.000), zweites Mal → `ALREADY_DONE`; Mine 04 → OK ($4.500); Mine 05 bei Level 8 → `LEVEL_TOO_LOW`. Fahrt in Mine 03: Schild „MINE 03 · COPPER“.
- Elevator-Menü: Mine 04 „GO“, Mine 05/06 „LOCKED · Requires Mining Level 10/12“.
- Schmelzer über den Bau-Button gebaut (Level 10), Anzeige „IDLE“.
- Einfüllen: Coal → `INVALID_ARGUMENT`; 50 Copper → OK; nach 10 s Trichter 48 → 42, 4 Barren, Anzeige „RUNNING · IN 42 / 200 · OUT 4 / 100“; COLLECT → 4 Copper Bars im Lager.
- Fenster „SMELTER“: Status, „Smelting: Copper → Copper Bar“, Trichter/Ablage, AUTO-Priorität, FEED/FEED ALL/PREFER, COLLECT BARS.
- Gefunden: Der Verladeturm (D-025) zog schmelzbares Erz sofort in ein geparktes Fahrzeug → gelöst mit D-030 (nur mit Fahrer laden, schmelzbares Erz bleibt beim Schmelzer). Getestet: im Fahrzeug 107 Coal geladen, 100 Copper blieben im Lager; ausgestiegen → kein Laden, Anzeige „GET IN TO LOAD“.
- Felix' Profil zurückgesetzt (Level 7, $83.613, Minen 03/04 und Schmelzer entfernt, Barren entfernt). Durch den Test liegen 250 Copper im Pickup; im (abgebauten) Schmelzer stehen noch 28 Copper und 7 Barren in den Daten.

### 7b – Förderbänder (Version 0.15.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Förderband-Definitionen MK1–MK3 (Durchsatz, Preis, Level) – Vorschlag Q-024 | `src/shared/Definitions/Conveyors.luau` | TESTING_REQUIRED |
| Datenschema v7: `Machines.Conveyors` (Instanz-ID, Typ, Platz), Migration v6 → v7; Snapshot `Conveyors` | `DataSchema.luau`, `Types.luau`, `DataService.luau` | TESTING_REQUIRED |
| Feste Strecken Lager → Schmelzer-Trichter und Barren-Ablage → Lager | `LayoutConfig.ConveyorPaths` | TESTING_REQUIRED |
| Band-Modell (Gurt, Seitenwangen in Stufenfarbe, Umlenkrollen, Stützen), Vorschau „PLACE CONVEYOR HERE“ für freie Plätze | `src/server/World/ConveyorBuilder.luau` | TESTING_REQUIRED |
| Einsetzen/Entfernen am Pfosten (Prompt), Transport im 1-s-Takt (Erz: bevorzugtes zuerst, sonst wertvollstes; nur bis Trichter voll; Barren nur bis Lager voll), Band läuft sichtbar nur bei Bewegung | `src/server/Services/ConveyorService.luau` | TESTING_REQUIRED |
| Machine-Shop Reiter CONVEYORS (mehrfach kaufbar, Inventar) | `ShopService.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Platz-Fenster (INSTALL/REMOVE), wandernde Materialhaufen in Materialfarbe | `src/client/Controllers/ConveyorController.luau` | TESTING_REQUIRED |
| DevTool `ClearSmelter(player)` (Förderbänder + Schmelzer-Inhalt) | `DevService.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-06):
- Migration v6 → v7 ohne Fehler; mit Schmelzer erscheinen beide Vorschau-Strecken mit Pfosten.
- Kauf: 2 × MK1 (c5, c6); MK2 bei Level 35 → `LEVEL_TOO_LOW`.
- Einsetzen: zu weit vom Pfosten → `TOO_FAR`; falscher Platz → `INVALID_ARGUMENT`; MK3 nicht im Besitz → `NOT_OWNED`; MK1 → OK; zweites Mal → `SLOT_TAKEN`.
- Betrieb: Lager-Kupfer 197 → 167 in 16 s (≈ 2/s), Trichter füllt sich, Schmelzer läuft, Barren im Lager 2 → 26; Band A „Running“ mit 23 sichtbaren Haufen.
- Platz-Fenster zeigt „Conveyor MK1 · 120 / min · REMOVE“; REMOVE → Band im Inventar, Vorschau wieder da.
- Überschneidungen nur gewollt (Band mündet in den Trichter, startet an der Ablage); Pfosten von Band 2 vom Anschluss-Pad weggesetzt.
- Felix' Profil danach zurückgesetzt (Level 7, $84.363, keine Bänder, kein Schmelzer, Test-Kupfer/Barren entfernt).

## Phase 9 – Multiplayer Hardening & Handel (Version 0.16.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Prüfung aller Prompts/Remotes auf Besitz: Bau-Buttons, Elevator, Mine-Slots, Lager, Laptop, Schmelzer, Förderband-Pfosten, Garage/Fahrzeuge, Verkaufszone – alle nur für den Besitzer (bereits vorhanden, geprüft) | diverse Services | TESTING_REQUIRED |
| Spieler blockieren sich nicht gegenseitig (Kollisionsgruppe Players ↔ Players aus, docs/13 §4) | `WorkerVisualService.luau` | TESTING_REQUIRED |
| Datenschema v8: `Settings.TradeRequests`, Migration v7 → v8 | `DataSchema.luau`, `Types.luau`, `DataService.luau` | TESTING_REQUIRED |
| Handel: Prompt „Trade“ (Taste T) am anderen Spieler, Anfrage mit Ablaufzeit und Spam-Schutz, eine Sitzung pro Spieler, Angebote (Lager-Materialien, unplatzierte Drills), Änderung setzt Sperren zurück, LOCK → 3 s Bestätigungsphase → CONFIRM, Prüfung direkt vor dem Tausch (verbunden, Abstand, Bestand, Drill unplatziert, Lagerplatz), atomarer Tausch beider Profile, Drill erhält beim Empfänger neue Instanz-ID, kein XP, Abbruch bei Disconnect, Protokoll im Server-Log | `src/server/Services/TradeService.luau`, `GameConfig.Trade` | TESTING_REQUIRED |
| Handelsfenster (YOUR OFFER / THEIR OFFER, Lager mit Mengenfeld, Drills, LOCK/CONFIRM/CANCEL), Anfrage-Popup, eigener Prompt ausgeblendet | `src/client/Controllers/TradeController.luau` | TESTING_REQUIRED |
| Laptop-App COMPANY: Name, Logo, Farbe, Schalter „Trade requests ON/OFF“ | `LaptopController.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-10, ein Spieler):
- Migration v7 → v8 („geladen: v8“), 22 Services / 19 Controller ohne Fehler.
- Handel-Remotes ohne Partner: an sich selbst / unbekannte ID → `INVALID_ARGUMENT`; Antwort/Angebot/Bestätigen ohne Sitzung → `NOT_AVAILABLE`; Abbrechen → OK.
- Einstellung: Trade requests aus/an über Remote, Snapshot folgt; Laptop COMPANY zeigt Name, Farbe, Schalter.
- Eigener Trade-Prompt am Server vorhanden, lokal ausgeblendet.
- Nicht selbst prüfbar: der eigentliche Handel (braucht 2 Spieler) → Test 9.1–9.8.

## Phase 13 – Visual Polish – Details

Schritte (Vorschlag): 13a Map & Umgebung · 13b Halle/Plot von außen · 13c Mine-Shaft · 13d Licht, Atmosphäre, Effekte, Sound · 13e UI. Feinschliff einzelner Modelle (Fahrzeuge usw.) ganz am Ende (D-036).

### 13a – Map & Umgebung (Version 0.22.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Wiese statt grauer Baseplate (Baseplate zur Laufzeit grün eingefärbt, Place-Datei unverändert) | `EnvironmentBuilder.luau`, `PlotService.luau` | TESTING_REQUIRED |
| Bergkette (34 Berge) mit verschneiten Gipfeln rund um die Map, Nadelwald (420 Bäume), Felsen, drei Seen mit Sandufer zwischen den Plots | `EnvironmentBuilder.luau`, `LayoutConfig.Environment` | TESTING_REQUIRED |
| Zufahrtsstraßen: gestrichelte Mittellinie, Randlinien, Gehwege mit Bordstein, Laternen beidseitig | `EnvironmentBuilder.luau` | TESTING_REQUIRED |
| Platz: Pflaster statt Asphalt, Brunnen mit Wasserspiel, Beete mit Bäumen, Bänke, Laternen, Parkplätze vor Fahrzeughaus/Machine-/Equipment-Shop, drei Grüninseln, Baumreihe am Platzrand; Wasserturm und Windrad wie im Referenzbild | `EnvironmentBuilder.luau`, `PlotBuilder.luau` | TESTING_REQUIRED |
| Edit-Vorschau baut die Umgebung mit (Plugin neu bauen) | `plugin/EditPreview.server.luau` | TESTING_REQUIRED |

Nachtrag Felix (2026-10-10): Map doppelt so groß, Mitte mit mehr Platz wie im Map-Bild →
- Plots auf Radius 840 (vorher 420), Platz Radius 280 (vorher 140); Zufahrten entsprechend länger.
- Mitte neu: Kreisverkehr um den Brunnen, sechs Speichen in Verlängerung der Zufahrten (mit Zebrastreifen), Shops in den Sektoren dazwischen (Fahrzeughaus 0°, Machine-Shop 60°, Equipment-Shop 180°, Verkauf 300° mit Eingang zum Kreisverkehr), Parkplätze, Grüninseln, Holzhütten, Wasserturm, Windrad.
- Umgebung skaliert: Wiese als Kacheln, 52 Berge (240–420 hoch), 1.000 Bäume, 220 Felsen, größere Seen; Laternen alle 60 Studs.
- Prüfung: keine Überschneidung von Shops mit Straßen/Platzausstattung/Hütten/Wahrzeichen, keine Bäume/Felsen/Seen/Berge auf Plots oder Straßen; Play ohne Fehler. Gesamt ~10.000 Teile in der Vorschau.
- Hallengröße: Rückfrage an Felix (A: jede Seite ×2, B: doppelte Fläche).

Selbsttest per Studio-MCP (2026-10-10): Vorschau in Edit gebaut (0,1 s, ~3.400 Teile); keine Bäume/Felsen auf Plots oder Straßen, keine Überschneidung von Platzausstattung, Wasserturm und Windrad mit den Shops; Play ohne Fehler, ~55 FPS im Studio-Client.

### 13b – Halle wie FACTORY_MASTERPLAN_TOPDOWN.png (in Arbeit)

Felix (2026-10-10/13): Halle wie im Bild, nach erstem Entwurf (480 × 250) wieder kleiner; Hütte und Elevator kompakt neben dem Lager; Lager mit großen Hochregalen (4 Palettenboxen übereinander, ~30 Regale), Kisten à 1.000 je Erzsorte, am Laptop kaufbar (1. $100, 2. $500, 3. $1.000, dann ×1,5); Ofen etwas kleiner und wie im Foto mit Glühen im Betrieb, Eingangs- und Ausgangslager mit je 4 Hochregalen, je ein Förderband; später ein großes Lager hinter der Halle (offen).

Teilschritte: 13b-1 Halle/Grundriss/Außenbereich · 13b-2 Kisten-Logik und Kauf · 13b-3 Lager-Hochregale · 13b-4 Ofen mit Lagern, Bändern und Tanks.

| 13b-1 | Dateien | Status |
|---|---|---|
| Halle 300 × 200, Wände 36 hoch, Glastor 100 breit / 26 hoch; Plot 390 × 290 | `LayoutConfig` | IMPLEMENTED |
| Grundriss wie im Bild: Hütte und Elevator kompakt links neben dem Lager, Lager hinten Mitte (150 × 110), Schmelze rechts über die ganze Tiefe, Garage vorne; Kaufknöpfe, Spawn, Stellplätze, Turm, Ring, Garagen-Deko an der linken Wand angepasst | `LayoutConfig`, `GarageTemplate.luau` | IMPLEMENTED |
| Außenbereich: Holzzaun, Asphalt-Vorplatz mit Bordsteinen und Haltelinie, Gehweg an der Hallenfront, Beete mit Bäumen und Büschen, Pförtnerhäuschen, Gabelstapler, Kisten, Laternen; rechts vorne zwei Hochregale mit Kisten und grüner Container; Kies-Seitenhöfe mit Regalen, Reifen, Fässern, Felsen; Hinterhof mit Bäumen, Klimageräten, Laternen | `src/server/World/PlotExterior.luau`, `PlotBuilder.luau` | IMPLEMENTED |
| Edit-Vorschau-Plugin ohne Umhängen von ReplicatedStorage.Shared (störte Rojo) | `plugin/EditPreview.server.luau` | IMPLEMENTED |

Selbsttest 13b-1 (2026-10-13): Vorschau gebaut, Draufsicht ohne Dach mit dem Referenzbild verglichen; keine Überschneidung zwischen Außenbereich und Halle, Hallenbauten untereinander nur gewollte Berührungen (Feuerlöscher an Stütze, Glastor im Torrahmen).

| 13b-2 | Dateien | Status |
|---|---|---|
| Kisten-Logik: jede Kiste 1.000 einer Sorte; Platz je Sorte = freie Kisten; gilt für Lager, Ofen-Eingang (16 Kisten) und Ofen-Ausgang (16 Kisten) – Rucksack abladen, Elevator, Förderbänder, Ofen befüllen/abholen, Offline-Rechnung, Handel | `src/shared/Util/CrateLogic.luau`, `StorageService`, `ConveyorService`, `SmelterService`, `SmelterLogic`, `OfflineSimulation`, `TradeService` | TESTING_REQUIRED |
| Datenschema v9: `Storage.Crates` (Capacity = Kisten × 1.000); Migration übernimmt die alte Kapazität als Kisten (mindestens so viele, wie der Bestand belegt) | `DataSchema`, `Types`, `DataService` | TESTING_REQUIRED |
| Kisten kaufen am Laptop (STORAGE → PALLET CRATES): 1. $100, 2. $500, 3. $1.000, danach × 1,5; max. 128 (32 Regale × 4); ersetzt die Lager-Upgrades; neues Profil startet mit 0 Kisten | Remote `BuyStorageCrate`, `LaptopController`, `BalanceConfig.Storage` | TESTING_REQUIRED |
| Ofen-Anzeigen in Kisten („Input … · 2 / 16 crates“), DevTool `SetCapacities` rundet auf Kisten | `SmelterController`, `LaptopController`, `DevService` | TESTING_REQUIRED |

Selbsttest 13b-2 (2026-10-13): Felix' Profil v8 → v9 migriert (6.000 → 6 Kisten); Kauf Kiste 7 für $5.063 (Geld danach erstattet, Kiste 7 behalten, weil der Elevator sie sofort belegt hat); Kisten-Regeln mit Testdaten geprüft (Platz je Sorte, Gesamtbelegung, voll); Offline-Rechnung mit Kisten (Zinn bleibt im Elevator, wenn alle Kisten belegt sind); Laptop zeigt „7 used · 6 owned · max 128“ und den Kaufknopf.

| 13b-3 | Dateien | Status |
|---|---|---|
| Hochregallager statt Silo: 32 große Regale in vier Reihen (eine Doppelreihe), je 4 Paletten übereinander = 128 Plätze; Gitterboxen mit niedriger Klappe zum Fahrweg, Erz sichtbar in Farbe und Füllhöhe; nicht gekaufte Plätze leer; Anfahrschutz, Fahrwege, Gabelstapler, Leerpaletten; Anzeige vorne mit Bestand und Kisten („7 / 20 crates“), Terminal | `HallTemplates.buildStorage`, `HallTemplates.setStorageDisplay`, `StorageService` | TESTING_REQUIRED |

Selbsttest 13b-3 (2026-10-13): Vorschau mit 20 Kisten und sechs Sorten – Boxen erscheinen der Reihe nach in der vorderen Reihe, Farben und Füllhöhe passen; keine Box berührt einen Regalbalken; Lager überschneidet nichts in der Halle.

| 13b-4 | Dateien | Status |
|---|---|---|
| Ofen wie im Foto, etwas kleiner: Drehrohrofen in Längsrichtung mit Laufringen, Tragrollen auf Sockeln, Zahnkranz und Antrieb; Brennerhaube vorne mit glühender Öffnung, heißer Rohrzone, Feuer, Funken und Rauch aus dem Kamin nur im Betrieb | `SmelterTemplate.luau` | TESTING_REQUIRED |
| Eingangslager hinten (4 Hochregale, 16 Kisten Erz) mit Zuführband zum Aufgabetrichter; Ausgangslager vorne (der „viereckige Klotz“, 4 Hochregale, 16 Kisten Barren) mit Schnecke von der Haube; Kisten zeigen Erz/Barren | `SmelterTemplate.luau`, `CrateRackBuilder.luau`, `SmelterService.updateVisual` | TESTING_REQUIRED |
| Je ein Förderband: Lager → Eingangslager, Ausgangslager → Lager (Strecken neu) | `LayoutConfig.ConveyorPaths` | TESTING_REQUIRED |
| Zwei Tanks außen an der rechten Wand mit Leitungen in die Halle | `SmelterTemplate.luau` | TESTING_REQUIRED |
| Gemeinsamer Hochregal-Baustein für Lager und Ofen-Lager | `src/server/World/CrateRackBuilder.luau`, `HallTemplates.luau` | TESTING_REQUIRED |

Selbsttest 13b-4 (2026-10-13): Vorschau im Betrieb (Glut, heiße Zone, Partikel) und Draufsicht ohne Dach mit dem Referenzbild verglichen; keine ungewollten Überschneidungen (nur Bodenplatte, Leitungen in die Wand, Tankbeine auf Kies); Play mit Felix' Profil ohne Fehler, Lager zeigt 7 Kisten, Ofen-Anzeige läuft, Förderbänder vorhanden.

| 13b-5 (Version 0.24.0) | Dateien | Status |
|---|---|---|
| Lager: 12 Regale je Reihe bis zur gelben Bodenmarkierung (48 Regale, 192 Plätze); jedes Regal ein eigenes Model mit eigenen Rahmen (keine doppelten Stützen mehr), Doppelreihe mit Spalt | `CrateRackBuilder.luau`, `HallTemplates.luau`, `BalanceConfig.Storage.MaxCrates` | TESTING_REQUIRED |
| Ofen näher am Bild: gelbes Stahlgerüst hinter/über dem Ofenende mit Kreuzverstrebungen, Laufrost, Geländer, Treppe, Aufgabebehälter, Maschinen auf dem Rost, Schaltschränke darunter; Ofen in Abschnitten (Glocke, Hals, Trommel, Konus) mit Flanschen; Schnecke im gelben Käfig mit Trichter (Spitzdach) zum Ausgangslager; Zuführband vom Eingangslager auf den Rost | `SmelterTemplate.luau` | TESTING_REQUIRED |
| Mehr Industrie-Details: schwarze Rippenschläuche auf gelben Böcken, Anlagen mit gelbem Käfig, orange Maschinen mit Geländern, gelbe Bodenleitungen, kleine Zäune zur Hallenmitte, Poller, Kabeltrasse, Schaltkästen, Feuerlöscher | `SmelterTemplate.luau` | TESTING_REQUIRED |
| Schilder ersetzt durch schwebende, freundliche Schrift (runde Schrift, weiche Kontur, ohne Tafel): Lager, Ofen-Status, Ofen-Lager, Garage-Stellplätze, Turm | `src/server/World/FloatingText.luau`, `HallTemplates`, `SmelterTemplate`, `GarageTemplate`, `LoadingService`, `SmelterService` | TESTING_REQUIRED |
| Hallen-Layout zum Selbst-Verschieben: `Workspace.HallLayout` (je Gebäude ein Model, darin jedes Objekt einzeln gruppiert, plus Außenbereich). Der Server übernimmt es beim Start für alle Plots; fehlende Teile werden per Code gebaut. Plugin-Knopf „Hall Layout“ legt es neu an | `src/server/World/HallLayout.luau`, `BuildTemplates`, `PlotBuilder`, `PlotService`, `plugin/EditPreview.server.luau` | TESTING_REQUIRED |

Selbsttest 13b-5 (2026-10-13): Überschneidungsprüfung Ofen/Lager/Halle – nur gewollte Berührungen (Fallrohr in die Ofenglocke, Tankleitungen in die Wand, Feuerlöscherhalter an Stütze); Screenshots mit dem Referenzbild verglichen; HallLayout angelegt (7 Gebäude + Außenbereich); Play mit Felix' Profil: Server übernimmt HallLayout, alle 6 Plots korrekt versetzt/gedreht, Lager zeigt 8 von 8 Kisten, Ofen- und Stellplatz-Anzeigen laufen, Förderbänder vorhanden, keine Fehler.

| 13b-6 Hallen-Leben (Version 0.25.0) | Dateien | Status |
|---|---|---|
| Bewegung (nur Client-Optik, nur in Kameranähe): Gabelstapler fährt im vorderen Lagergang hin und her, Wandlüfter drehen sich, orange Rundumleuchten (Turm immer, Ofen nur im Betrieb), Ofentrommel und Schnecke drehen sich beim Schmelzen, Kontroll-LEDs blinken | `src/shared/Definitions/AmbientTags.luau`, `src/client/Controllers/HallAmbienceController.luau`, `SmelterTemplate` (Attribut `Running`) | TESTING_REQUIRED |
| Arbeiter (dekorative Figuren) laufen feste Wege und arbeiten an den Enden: Packplatz, Pausenecke, Werkstatt, Ofen-Gehweg, Ausgangslager (6 Wege) | `AmbientProps.staffPath`, `HallAmbienceController` | TESTING_REQUIRED |
| Mehr Einrichtung: Packplatz (Packtisch, gewickelte Paletten, Hubwagen, Hütchen), Pausenecke (Tisch mit Hockern, Spinde, Getränkeautomat, Wasserspender), Werkstattecke in der Garage (Werkbank mit Werkzeugwand, Ölfässer auf Wanne, Teileregal, Reifenstapel, Paletten, Hubwagen, Leitkegel), 8 Wandlüfter | `src/server/World/AmbientProps.luau`, `HallTemplates`, `GarageTemplate` | TESTING_REQUIRED |
| HallLayout neu erzeugt (Felix hatte noch nichts verschoben – geprüft) | `Workspace.HallLayout` | TESTING_REQUIRED |

Selbsttest 13b-6 (2026-10-13): Überschneidungsprüfung der neuen Teile, Fahrweg des Staplers und alle Laufwege frei; Play: Stapler fährt, Lüfter/Leuchten/Ofen/Schnecke drehen (Ofen nur mit Running), 5 Arbeiter in Sichtweite unterwegs, keine Fehler.

| 13b-7 Holzkisten & Stapler (Version 0.26.0) | Dateien | Status |
|---|---|---|
| Kisten wie in Felix' Foto: Holzpalette mit Klötzen und Deckbrettern, je Seite 4 Fichtenbretter mit Fugen, Eckpfosten; Name des Inhalts vorne auf dem Holz aufgedruckt (z. B. „COAL“); Erz als Füllung; Kisten werden nur für gekaufte Plätze gebaut; Regale mit Gitterrosten | `src/server/World/WoodCrate.luau`, `CrateRackBuilder.luau` | TESTING_REQUIRED |
| Großer, realistischer Gabelstapler (Gasflasche, Gegengewicht, Räder mit Felgen, Schutzdach, Sitz, Lenkrad, Hebel, Duplex-Mast mit Ketten/Zylindern, Lastschutzgitter, Gabeln, Lichter, Fahrer) fährt mit einer Kohle-Kiste im vorderen Lagergang; statt des alten, einfachen Staplers steht ein zweiter realistischer Stapler (ohne Last) geparkt vorne in der Mitte (Felix: „nicht so hingerotzt“); Stapler sind nicht vom Spieler fahrbar | `src/server/World/ForkliftBuilder.luau`, `HallTemplates.buildStorage` | TESTING_REQUIRED |
| HallLayout mit Ursprungs-Marker „LayoutOrigin“: das ganze Layout darf gedreht/verschoben werden (Felix hatte es gerade zum Raster gedreht – wird jetzt korrekt auf die Plots übertragen) | `HallLayout.luau`, Plugin | TESTING_REQUIRED |

Selbsttest 13b-7 (2026-10-13): Layout neu erzeugt in Felix' Drehung/Lage; Play: Halle auf Plot 1 an richtiger Stelle, 8 Kisten mit Aufschrift (6 × COAL, 2 × COPPER), Stapler fährt mit Kiste, keine Überschneidungen auf dem Fahrweg, keine Fehler.

| 13b-8 Verladestation (Version 0.27.0) | Dateien | Status |
|---|---|---|
| Verladeturm neu wie eine echte LKW-Verladestation, Farben wie die Halle (gelbe I-Profile, dunkle Verbände, graue Bunker, orange Antriebe): Turm mit Kreuzverbänden, Laufrost, Geländern und Steigleiter mit Rückenschutz; Silo mit Bändern, Firmenfarbe, Füllstandsmarken, Dach, Staubfilter, Rundumleuchte, Trichter und Schieber; Zuführrohr aus dem Lager unter der Decke abgehängt; Portal über beiden Stellplätzen mit Laufsteg; je Stellplatz Förderschnecke, Bunker, Schieber, Faltenbalg-Rüssel, Statuslampe, Strahler; Steuerkabine | `GarageTemplate.tower` | TESTING_REQUIRED |
| Rüssel weiter vorne über der Ladefläche (Stellplatzmitte + 4 statt Heck), LoadPoint entsprechend; Rüssel fährt bis 15 Studs aus | `GarageTemplate`, `LoadingService` (unverändert) | TESTING_REQUIRED |

Selbsttest 13b-8 (2026-10-13): Überschneidungsprüfung (nur Zuführrohr ins Silodach, gewollt); Sichtprüfung; Garage im HallLayout ersetzt (Felix' Drehung bleibt, keine eigenen Änderungen in der Garage); Play: LoadPoint bei (28, −56), Rüssel fährt bis auf Zielhöhe aus, keine Fehler. Beladen mit echtem Fahrzeug von Felix zu testen.

| 13b-9 Einzelgruppierung (Version 0.28.0) | Dateien | Status |
|---|---|---|
| Fahrer aus allen Staplern entfernt; großer Stapler steht still (fährt ohne Fahrer nicht); alter Stapler im Außenbereich durch das realistische Modell ersetzt | `ForkliftBuilder`, `HallTemplates`, `PlotExterior` | TESTING_REQUIRED |
| Alles einzeln verschiebbar: HallLayout und Gebäude im Layout sind Folder (ein Klick wählt das Objekt, nicht die Halle); Sammlungen (Regale, Fahrwege, Maschinen, Zäune, Poller, Schränke, Leitungen, Werkstatt, Lüfter …) sind Folder, jedes Objekt ein Model (jedes Hochregal, jedes Wandstück, jede Hallenlampe, jeder Stellplatz, Fahrzeugring, Tor, Hütte/Schreibtisch/Stuhl/Bett/Regal, Paletten/Fässer/Regale der Garagen-Deko, Zaunabschnitte, Kisten, Beete, Container, Pförtnerhaus …); Elevator bleibt ein Ganzes; im Spiel werden die Gebäude wieder zu Models | `HallLayout.luau`, `HallTemplates`, `SmelterTemplate`, `GarageTemplate`, `BuildTemplates`, `PlotExterior`, Plugin | TESTING_REQUIRED |

Selbsttest 13b-9 (2026-10-15): Felix' Layout geprüft (keine eigenen Verschiebungen) und in seiner Drehung/Lage neu erzeugt; Prüfliste: alle Sammlungen enthalten nur Einzelobjekte; Außen-Stapler ohne Überschneidung; Play: Gebäude als Models, Hütte an (127, 92), 8 Kisten, Ofen-Anzeige, Spawn vorhanden, keine Fehler. Rojo war nicht verbunden – Skripte direkt in Studio übertragen (identisch mit den Dateien).

| 13b-10 Ofen-Bedienpult | Dateien | Status |
|---|---|---|
| Bedienpult vor der Schmelze nach Felix' Vorlage (mobiles Steuerpult), schwarz mit gelben Elementen: Fuß mit Lenkrollen, großen Hinterrädern, gelber Kante und Schriftzug, geneigter Korpus mit eingelassener Frontplatte und gelben Kanten, schräges Bedienfeld mit 4 Joysticks (gelbe Knäufe), Not-Aus, Leuchttastern, Mini-Display und LED, gelbe Vorderkante, Armauflage, Seitengriff, Monitor am Mast mit Ofen-Oberfläche (Temperatur, Durchsatz), Kabel; Prompt und schwebende Anzeige unverändert | `SmelterTemplate` (Terminal) | TESTING_REQUIRED |

Selbsttest 13b-10 (2026-10-15): Sichtprüfung vorn/seitlich; keine Überschneidung; im HallLayout nur das Terminal an Felix' Stelle getauscht; Play: Prompt vorhanden, Anzeige läuft, keine Fehler.

| 13b-11 Gabelhubwagen | Dateien | Status |
|---|---|---|
| Hubwagen nach Felix' Vorlage: gelbes Gestell mit hohem Rahmen und dreieckigen Seitenblechen, Gabeln mit schrägen Spitzen, Rollenfenstern, Tandem-Lastrollen und Schubstangen, großes Lenkrad mit Gabel, Hydraulikpumpe mit Feder, schwarze Deichsel mit Tropfengriff und Hebel; beide Hubwagen (Packplatz, Werkstatt) im HallLayout an ihrer Stelle getauscht | `AmbientProps.palletTruck` | TESTING_REQUIRED |

| 13b-12 Barrenstrecke | Dateien | Status |
|---|---|---|
| Kühlstation direkt hinter der Ofenspitze (Einlaufrutsche mit Glut, Kühlband im Gehäuse mit Sichtfenstern, Barren von glühend nach stahlgrau, 2 Lüfter mit Rotor und Dampf, Sprühleitungen, Wassertank, Schaltkasten, Schrift „Cooling“), Rollenförderband bis hinter das Ausgangslager, Verteilband entlang der Regalrückseiten mit Abschiebern und Rutschen in jedes Regal; ersetzt Schnecke und Trichter im Code; im HallLayout passend zu Felix' Regalpositionen eingesetzt | `SmelterTemplate.buildBarLine` | TESTING_REQUIRED |

| 13b-13 Erzstrecke (Ofen-Eingang) | Dateien | Status |
|---|---|---|
| Verteilband vom Lager-Förderband-Anschluss vor den Eingangsregalen mit Abschiebern und Rutschen, Becherwerk (Einlauftrichter, Revisionsklappen, Steigleiter mit Rückenschutz, Kopf mit Antrieb, Strebe zum Gerüst), Förderschnecke zum Aufgabebehälter mit Fallrohr; altes Zuführband entfernt; gemeinsamer Förderband-Baustein `conveyorLine` für Ein- und Ausgang | `SmelterTemplate.buildOreLine` | TESTING_REQUIRED |

| 13b-14 Verladeturm: Teleskop-Rüssel (Version 0.29.0) | Dateien | Status |
|---|---|---|
| Rüssel aus 3 Teleskoprohren fährt bis 0,6 über die Ladung bzw. die leere Ladefläche aus, wächst mit der Ladung mit und fährt danach ein; Beladen erst, wenn die Ladefläche mittig unter dem Rüssel steht (sonst Anzeige „Move forward/back“, „Center in the bay“, gelbe Lampe); Van und Box Truck mit offener Dachluke | `LoadingService`, `GarageTemplate.chuteGoals`, `VehicleModelBuilder` | TESTING_REQUIRED |

Selbsttest 13b-14 (2026-10-16): alle 5 Fahrzeuge auf beiden Stellplätzen geprüft – Ladefläche max. 1 Stud vom Rüssel (seitlich 0), Rüssel leer 0,6 / voll 0,6 über der Ladung, kein Clipping (auch Dach von Van/Box Truck); Play ohne Fehler.

Felix 2026-10-16: „Halle erst mal abschließen … ist schon ganz gut, machen wir erst mal weiter“ → Phase 13b vorläufig freigegeben, Feinschliff später.

Selbsttest Beladen im Play (2026-10-16, Felix' Pickup): alter, zu weit vorne geparkter Pickup → Anzeige „Move back“, kein Beladen; frisch ausgeparkt steht die Ladefläche 0,2 vom Rüssel → Beladen startet, Teleskop fährt in ~0,6 s aus, Düse 2,2 über der Ladefläche (0,6 über der sichtbaren Ladung), Anzeige zählt 50er-Schritte, bei 1.000/1.000 „Full“, Lampe blau, Rüssel fährt ein. Dev-Werkzeug `UnloadVehicle` (Ladung zurück ins Lager) ergänzt.

| Offline-Lohn (D-040) | Dateien | Status |
|---|---|---|
| Während der Offline-Zeit wird kein Lohn abgezogen, alle Worker arbeiten weiter; online unverändert | `OfflineSimulation` | TESTING_REQUIRED |

Sicherung Studio-only-Inhalte (2026-10-17): `Workspace.HallLayout` und `ServerStorage.Vendor.AChassis` (Kit + 5 Tunes) als `assets/HallLayout.rbxm` / `assets/AChassis.rbxm` im Repo, erzeugt mit `tools/ExportRbxmx.luau`; Rücktest in Studio 0 Abweichungen. Ohne die 8 Unions von Bürostuhl und Bett (Details `assets/README.md`).

### 13c – Mine-Shaft (Version 0.30.0)

| System | Dateien | Status |
|---|---|---|
| Schwebende Schrift statt Schildern: Shaft-Nummer über dem Förderkorb („MINE 01 · COAL“, Name `ShaftSign`/`Label` bleibt), „Mining Slot 1/2“ über den Stützrahmen; gelbe Kappe am Slot-Pfosten | `MineShaftBuilder` | TESTING_REQUIRED |
| Podest: gelb-schwarze Warnstreifen an der Vorderkante, gelbe Stufenkanten, 2 Strahler (SpotLight) auf den vorderen Geländerpfosten | `MineShaftBuilder.buildElevator` | TESTING_REQUIRED |
| Atmosphäre: 2 Deckenbalken mit je 2 Hängelampen, Felsnasen an der Decke, 45 Kiesel und dunklere Erdflecken am Boden (Mittelgang, Förderkorb, Slots, Kisten frei), schwebender Staub | `MineShaftBuilder.buildAtmosphere` | TESTING_REQUIRED |

Selbsttest 13c (2026-10-17): Vorschau abseits gebaut, Überlappungsprüfung – nur gewollte Verbindungen (Strahlerpfosten auf Geländer, Balkenenden im Wandfels, Felsen untereinander); Ansicht verglichen; Play: alle 6 Räume gebaut, Schild „MINE 01 · COAL“, keine Fehler. Keine Erzhaufen (Felix 2026-10-04).

### 13d – Licht, Atmosphäre, Effekte, Sound (Version 0.31.0)

| System | Dateien | Status |
|---|---|---|
| Zentrale Audio-/Licht-Werte (IDs, Lautstärken als TODO_BALANCE, Farbkorrektur, Hall) | `shared/Config/AmbienceConfig.luau` | TESTING_REQUIRED |
| Musik (ruhige Akustik-Playlist, APM Music; unter Tage halb so laut), Grundgeräusch Vögel/Wind oben und Höhle unten mit Überblendung | `SoundController` | TESTING_REQUIRED |
| Räumliche Maschinenklänge nur im Betrieb: Schmelze (Brenner), Förderbänder | `SoundController` | TESTING_REQUIRED |
| Ereignis-Sounds: Spitzhacke auf Fels (räumlich, leicht variierte Tonhöhe), Förderkorb-Motor bei der Fahrt, Button-Klick überall, Level-Up, Verkauf (Kasse), Kauf/Einstellen (Münzen), Warnung (tiefer Klick) | `SoundController`, `MiningController`, `ElevatorController`, `HudController`, `NotificationController` | TESTING_REQUIRED |
| Unter Tage: Hall „StoneRoom“ und warme Farbkorrektur; oben leicht wärmere, kräftigere Farben | `SoundController` (ColorCorrection „AmbienceGrade“) | TESTING_REQUIRED |
| Staubwolke beim Mining-Treffer zusätzlich zu den Steinbrocken | `MiningController` | TESTING_REQUIRED |

Selbsttest 13d (2026-10-17, Play): alle 15 Sound-IDs laden; oben Musik 0,12 + Vögel 0,22, Schmelzen-Klang am Ofen; Fahrt in Mine 01 → Motorgeräusch, Höhle 0,30, Vögel 0, Musik 0,06, Hall StoneRoom, warme Tönung; Spitzhacken-Treffer → Staub + Schlaggeräusch am Treffpunkt; keine Fehler im Output.
Nicht enthalten: Rare-Drop-Effekt (Rare Drops gibt es noch nicht, D-006), Bohrer-Geräusche.

### 13e – UI-Feinschliff (Version 0.32.0)

| System | Dateien | Status |
|---|---|---|
| Einheitliches Button-Feedback in allen eigenen Menüs: Hover (leicht heller), Klick (drückt kurz ein), Klick-Sound (13d); Buttons mit eigenem Hover bzw. AutoButtonColor ausgenommen | `UIPolishController`, `UI/Create` (Attribut „GameUI“), `UI/Components/Button` | TESTING_REQUIRED |
| Menüs öffnen mit kurzer, ruhiger Skalier-Animation (HUD, Meldungen, Überblendung ausgenommen) | `UIPolishController` | TESTING_REQUIRED |
| Responsive: alle Fenster skalieren nach Bildschirmhöhe (Bezug 1000 px, 0,8–1,15), jeweils um ihren Ankerpunkt – rechts/unten verankerte Anzeigen bleiben an ihrem Platz; vollflächige Ebenen werden nicht skaliert | `UIPolishController`, `UITheme.Scale` | TESTING_REQUIRED |
| Zentrale Werte für Animation/Feedback | `UITheme.Motion` | TESTING_REQUIRED |

Selbsttest 13e (2026-10-17, Play, Fenster 1748×615): 21 eigene ScreenGuis erkannt, 245 Buttons versehen, Faktor 0,8; Geldanzeige und Rucksack bleiben rechts bündig (20 px Rand), XP-Leiste mittig; Laptop und Equipment-Shop per Bildschirmfoto geprüft; Öffnungsanimation läuft; keine Fehler.
Offen: Icons für Erze/Items (docs/09 §61–62) und finale UI-Referenzbilder (docs/09 §72) – folgen mit Felix' Vorgaben.

## Phase 14 – Balance – Details

### 14a – Simulation (2026-10-17)

| System | Dateien | Status |
|---|---|---|
| Balance-Simulator mit echten Spieldaten (Amortisations-Strategie, Manuell + Automation, Zeiten bis Level, Kaufprotokoll) | `tools/BalanceSim.luau` | IMPLEMENTED |
| Bericht mit Befunden | `BALANCE/14a_SIMULATION.md` | IMPLEMENTED |

Ergebnis: Level 100 nach ~6,5 h aktivem Spiel; Transport begrenzt Automation auf 5 Erz/s je Mine (Drill Mk4–Mk6 nutzlos); feste Preise spät zu billig; späte Level schneller als mittlere. Keine Spielwerte geändert – Entscheidungen Q-029 bis Q-032.

### 14b – Umsetzung von Felix' Antworten (Version 0.33.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| Erz geht direkt in den Elevator (Worker und Drills), keine Transport-Worker mehr; Einstellen von Transport-Workern gesperrt (D-041) | `ProductionService`, `OfflineSimulation`, `WorkerService`, `WorkerRoles` | TESTING_REQUIRED |
| Migration v9 → v10: vorhandene Transport-Worker entlassen, Einstellungskosten voll erstattet | `DataSchema` | TESTING_REQUIRED |
| Abschnittsweise XP-Kurve nach Zielzeiten (Exponenten 1,5 / 4,6 / 5,3 / 0 / 2 bis L10 / L25 / L50 / L100 / danach); Erz-XP an feste Bezugskurve gekoppelt und dadurch unverändert (D-042) | `BalanceConfig.Leveling`, `Leveling`, `ContentCurve` | TESTING_REQUIRED |
| ~~Drill-Upgrade auf die nächste MK-Stufe~~ → ersetzt durch Drill-Level 1–10 (14d) | `DrillService`, `Drills`, `LaptopController`, `Remotes`, `BalanceConfig.Drills` | TESTING_REQUIRED |
| Simulator: ohne Transport, Drill-Upgrade-Kosten, Elevator+Fahrzeug als Paket, XP-Kurven zum Ausprobieren | `tools/BalanceSim.luau` | IMPLEMENTED |

Simulation mit den neuen Werten (aktives Dauerspiel): L10 1 h 08 min · L25 4 h 50 min · L50 18 h 00 min · L100 52 h 36 min (Ziel 1 / 5 / 20 / 50 h).
Selbsttest (Play, Felix' Profil): Migration v9 → v10, 6 Transport-Worker entlassen, +$9.000 erstattet; XP-Bedarf L17 = 36.313; UpgradeDrill ohne Laptop-Nähe → TOO_FAR; Transport-Worker einstellen → NOT_AVAILABLE; keine Fehler. Direkt-Fluss nicht sichtbar prüfbar, weil Felix' Lager voll ist (Elevator 350/350 Kupfer wartet auf eine freie Kupfer-Kiste).

### 14c – Mehr Drill-Stufen (Version 0.34.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| 12 Drill-Stufen statt 6: neu bei Level 18, 35, 58, 80, 90, 100 (Preis ≈ 25.000 × Erzwert, Puffer 5 min), Anzeige MK1–MK12 nach Reihenfolge, IDs stabil; neue MK-Stufe nur per Kauf (D-044) | `shared/Definitions/Drills.luau` | TESTING_REQUIRED |

Selbsttest (Play): 12 Stufen in richtiger Reihenfolge geladen, Machine-Shop zeigt die neuen Drills (MK4 „Requires Mining Level 18“), keine Fehler.

### 14d – Drill-Level 1–10 am Laptop (Version 0.35.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| Jeder Drill hat ein Level 1–10 (im DrillRecord), am Laptop Stufe für Stufe kaufbar: Button „LV n → n+1 $X“ / „MAX LEVEL“; +10 % Produktion je Level (kürzerer Zyklus), Puffer wächst mit; Kosten Preis × 0,05 × 1,35^(n−1) (Felix: 5 %) (D-043, TODO_BALANCE) | `BalanceConfig.Drills`, `Drills`, `DrillService`, `ProductionService`, `OfflineSimulation`, `TradeService`, `LaptopController`, `DrillSlotController`, `Types` | TESTING_REQUIRED |
| MK-Stufen-Upgrade aus 14b entfernt (neue MK-Stufe nur per Kauf) | `Drills`, `DrillService`, `tools/BalanceSim.luau` | TESTING_REQUIRED |

Selbsttest (Play, Felix' Profil): am Laptop Drill d7 (MK1, Mine 01) Level 1 → 2 für $1.600, Typ bleibt drill_mk1; Laptop Employees zeigt „Drill MK1 · Lv 2 · 66 ore / min“ und Button „LV 2 → 3 $2.16K“ (Bildschirmfoto); keine Fehler.

## Phase 15 – Rare Drops & Mining Luck – Details

### 15a (Version 0.36.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| Server würfelt bei jedem erfolgreichen manuellen Hit: LUCKY DROP ×2–×10 der Hit-Menge oder RARE DROP 1 Erz aus den nächsten 1–4 Stufen (weiter = seltener); nie bei Worker/Drill/Offline; Kapazität darf einmalig überschritten werden (D-006) | `MiningService`, `shared/Util/RareDropLogic.luau`, `BalanceConfig.RareDrops` | TESTING_REQUIRED |
| Mining Luck 1–10 am Laptop (App LUCK: Stufe, aktuelle und nächste Chance, Level-Anforderung, Kauf-Button; Felix 2026-10-18, vorher Equipment-Shop), Remote `BuyLuck` nur in Laptop-Nähe | `ShopService`, `LaptopController`, `BalanceConfig.Luck`, `Remotes` | TESTING_REQUIRED |
| Feedback nur nach Server-Bestätigung: großer Hinweis „RARE DROP! +1 TIN“ / „LUCKY DROP! x6 COAL“, Glanz und Funken an der Erzwand, eigener Sound | `MiningController`, `HudController.ShowRareDrop`, `AmbienceConfig.Sounds` | TESTING_REQUIRED |
| Datenschema v11: `Equipment.LuckLevel` | `DataSchema`, `Types`, `DataService` (Snapshot) | TESTING_REQUIRED |

Selbsttest (2026-10-18): Statistik 200.000 Würfe → 1,00 % Rare, davon 15 % Rare Ore, Multiplikator ×2 häufig bis ×10 selten, Erzstufen 1>2>3>4; Play mit kurz erhöhter Testchance (50 %, danach auf 1 % zurückgesetzt): 8 Hits → LUCKY DROP x6/x1 COAL, RARE DROP +1 TIN, Rucksack entsprechend gefüllt; Hinweis per Bildschirmfoto geprüft; BuyLuck am Equipment-Shop: Luck 0 → 1, −$5.000 (Geld danach per DevTools zurückgesetzt), Reiter LUCK per Bildschirmfoto geprüft; keine Fehler. Felix' Profil hat dadurch Mining Luck 1 und ein paar Erze mehr im Rucksack.
Nach Verschiebung in den Laptop (0.36.1): App LUCK per Bildschirmfoto geprüft (Level 1/10, 1,15 % → 1,30 %, Requires Mining Level 10, BUY $15K); BuyLuck weit weg → TOO_FAR, am Laptop → NOT_ENOUGH_MONEY (Nähe-Prüfung ok); Equipment-Shop ohne LUCK-Reiter.

## Phase 16 – Verkauf & Spätspiel-Geld – Details

### 16a (Version 0.37.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| Verladeturm nie Engpass: jedes Fahrzeug in höchstens 4 s voll (Rate = Kapazität / 4 s, mind. 100/s) | `LoadingService`, `BalanceConfig.Loading.FullLoadSeconds` | TESTING_REQUIRED |
| Spätspiel-Preise: alles mit Mindest-Level > 40 × 1,15 je Level darüber (Minen, Spitzhacken, Rucksäcke, Drills, Fahrzeuge, Elevator-Stufen) | `ContentCurve.latePrice`, `BalanceConfig.ContentCurve`, `Pickaxes`, `Backpacks`, `Drills`, `Vehicles`, `Upgrades`, `Mines` | TESTING_REQUIRED |
| XP-Kurve neu eingestellt (Abschnitt bis L50 Exponent 6,9), weil die Automation durch schnelles Laden mehr verkauft | `BalanceConfig.Leveling` | TESTING_REQUIRED |
| Keine neuen Fahrzeuge (Felix sucht Modelle aus) | – | – |

Simulation (aktives Dauerspiel): L10 1 h 08 · L25 4 h 47 · L50 15 h 15 · L100 50 h 46 (Ziel 1 / 5 / 20 / 50 h; L50 liegt 5 h früher – ein späteres L50 verlängert bei dieser Kurvenform auch L100 deutlich). Felix: L100 wichtiger → so belassen. Geld bleibt spät knapp: bei L100 erst Mine 75 und Spitzhacke Diamond, Rest ≈ 107 min Einkommen. Automation verdient jetzt mehr als manuelles Abbauen (2,6 Bio. zu 1,5 Bio.).
Beispiel-Preise: Titanium-Spitzhacke $7M (L35, unverändert) · Carbide $320M (L50) · Star Metal $62T (L90) · Mine 50 $720M · Mine 100 $790T · Drill MK12 $3.5Qa. Play-Test ohne Fehler, Zahlenformat bis „Qa/Qi“ ok.

## Phase 17 – Icons – Details

### 17a – Erz- und Barren-Icons (Version 0.38.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| 3D-Icon je Material im ViewportFrame, ohne Bild-Assets (docs/09 §62): Stufe 1–12 Gestein mit matten Erzklumpen, 13–30 metallisch glänzend, ab 31 Kristallgruppe (ab 45 leuchtend), Barren als Barren; feste Form je Stufe | `src/client/UI/Components/OreIcon.luau` | TESTING_REQUIRED |
| Icons statt Farbpunkten in Verkaufsfenster, Firmenlager, Handel (Angebot und Lagerliste) und Laptop STORAGE | `SellController`, `StorageController`, `TradeController`, `LaptopController` | TESTING_REQUIRED |

Selbsttest (Play): Vorschau aller Stufenarten (Coal, Copper, Tin, Iron, Silver, Cobalt, Titanium, Iridium, Emerald, Jade, Luminous Crystal, Aetherium, Galaxium, Diamond, 3 Barren) per Bildschirmfoto geprüft und nachgebessert (Erz zur Kamera hin, größer); Verkaufsfenster und Firmenlager mit Icons per Bildschirmfoto geprüft; keine Fehler im Log.

### 17b – Kategorie-Icons (Version 0.39.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| 3D-Kategorie-Icons im selben Stil wie die Erze: Money, Level, XP, Pickaxe, Backpack, Worker, Storage, Elevator, Drill, Conveyor, Smelter, Vehicle, Ore, Settings, Luck, Company, Prestige, Dashboard; gemeinsamer Baustein für Licht/Kamera | `UI/Components/CategoryIcon.luau`, `UI/Components/ModelIcon.luau` (OreIcon nutzt ihn mit) | TESTING_REQUIRED |
| Eingebaut: Laptop-Navigation (alle 8 Apps), Geld-Anzeige oben rechts, Mining-Level-Leiste, Rucksack-Karte, Shop-Reiter (Pickaxes, Backpacks, Drills, Conveyors, Vehicles) | `LaptopController`, `HudController`, `BackpackHudController`, `ShopController` | TESTING_REQUIRED |

Selbsttest (Play): Vorschau aller 18 Icons per Bildschirmfoto geprüft und nachgebessert (XP, Spitzhacke, Drill nicht mehr abgeschnitten); Laptop, HUD und Machine-Shop mit Icons per Bildschirmfoto geprüft; keine Fehler im Log.

## Phase 18 – Fahrzeuge aus Felix' Modellen – Details

### 18a (Version 0.40.0, 2026-10-18)

| System | Dateien | Status |
|---|---|---|
| Karosserie-Vorlagen in der Place (`ServerStorage.Vendor.VehicleBodies.<VehicleId>`): Pivot am Boden, Rad-Optik dreht mit den A-Chassis-Rädern, CargoFill (Ladefläche bzw. Dach), SeatMarker | `VehicleModelBuilder` (bodyTemplate, buildFromTemplate), `tools/PrepareVehicleBodies.luau` | TESTING_REQUIRED |
| Pickup, Cargo Van (Work Van), High-Roof Van (Sprinter), Box Truck (DAF) ersetzen die alten Modelle; DAF-Logo, Nummernschild-Bilder und Sprinter-Logo entfernt | Place: `VehicleBodies`, `Vehicles.luau` | TESTING_REQUIRED |
| Geschlossene Aufbauten: Ladung unsichtbar, Rüssel stoppt über dem Dach | `LoadingService`, `VehicleModelBuilder.setCargoVisual` | TESTING_REQUIRED |
| Autohaus zeigt nur Pickup, Cargo Van, High-Roof Van; Lastzüge im Katalog „Coming soon“ (auch serverseitig gesperrt) | `VehicleShopBuilder`, `ShopService`, `ShopController`, `Vehicles` (Showroom, Available) | TESTING_REQUIRED |
| Dev-Werkzeuge GiveVehicle/TakeVehicle | `DevService` | IMPLEMENTED |

Selbsttest (Play): Pickup ausgeparkt, Fahrer in der Kabine, 207 Studs gefahren, aufrecht, keine losen Teile, Ladung sichtbar; Box Truck (DAF) passt in Stellplatz 2 unter den Turm, Ladefläche 1,3 Studs vom Rüssel, Beladen startet (danach per UnloadVehicle zurück ins Lager); Autohaus baut Pickup, Cargo Van, High-Roof Van. Test-Fahrzeuge wieder entfernt.
Offen: Place speichern (Vorlagen liegen nur in der Place); Lastzüge (PLANS/ROAD_TRAINS.md).

### 18b (Version 0.41.0, 2026-10-19) – Durchfahr-Verladestraße (D-052)

| System | Dateien | Status |
|---|---|---|
| Öffnung in der linken Hallenwand (35 breit, 26 hoch) mit gelben Leibungen und Schild „Loading Lane“; Stütze und Lüfter versetzt | `HallTemplates.buildWalls`, Place: `HallLayout.HallWalls` | TESTING_REQUIRED |
| Verladestraße in der Garage: Spur geradeaus, Rechtskurve zum Rolltor, Markierungen, Pfeile, Ladefeld | `GarageTemplate` (lane), `LayoutConfig.Garage.Lane` | TESTING_REQUIRED |
| Verladeturm neu: Turm hinter der Spur, Portal über die Spur, nur noch ein Rüssel (höher für Lastzüge), Anzeige zum ankommenden Fahrer | `GarageTemplate` (tower), `LoadingService` (ChuteCount) | TESTING_REQUIRED |
| Zwei Stellplätze zum Ausparken vor dem Rüssel (Front in Fahrtrichtung), Auswahlring und Deko hinter der Spur | `GarageTemplate`, `LayoutConfig.Garage` | TESTING_REQUIRED |
| Zauntor links, Asphaltspur mit Rampe zur Hallenöffnung; Regal, Reifen, Felsen aus der Spur geräumt | `PlotExterior`, Place: `HallLayout.Exterior` | TESTING_REQUIRED |
| Neue Straße neben jedem Grundstück: Abzweig von der Zufahrt, zwei weite Kurven (Radius 46), Einfahrt zum Zauntor; Gehweg-Lücke am Abzweig; keine Bäume auf der Strecke | `PlotBuilder.buildSideRoad`, `EnvironmentBuilder`, `LayoutConfig.SideRoad` | TESTING_REQUIRED |
| Alter Turm (Felix' Kopie) aufbewahrt | Place: `ServerStorage.Archive.OldLoadingTower` | IMPLEMENTED |

Selbsttest (Play): Box Truck über die Seitenstraße durch die Wandöffnung bis in die Halle gefahren (ohne Anstoßen); unter dem Rüssel erkannt („Loading · Box Truck“), Rüssel fährt bis über das Dach aus, Beladen läuft; Kollisionsprüfung des Box Trucks entlang der ganzen Spur inkl. Kurve und Tor: nur das (automatisch öffnende) Rolltor. Stellplätze, Ring, Seitenstraße und Bäume per Draufsicht geprüft.
Offen: Lastzüge (Anhänger-Physik, T1) – Kurvenradius in der Garage (32) für Lastzüge erst mit echten Anhängern prüfbar.

### 18c (Version 0.42.0, 2026-10-19) – Lastzug mit echten Anhängern (D-053)

| System | Dateien | Status |
|---|---|---|
| Scania-Lastzug aus Felix' Modell: Zugmaschine als A-Chassis-Fahrzeug, Auflieger + Dolly + zweiter Auflieger als eigene Physik-Modelle (freie Räder, Kugelgelenk-Kupplungen mit Knick- und Kippgrenze), Netzwerkbesitz beim Fahrer | `World/TrailerBuilder.luau`, `VehicleService`, `tools/PrepareTrailers.luau`, Place: `VehicleBodies.vehicle_roadtrain(_Trailers)` | TESTING_REQUIRED |
| Logo (Schriftzug) und Nummernschilder entfernt (D-026) | `tools/PrepareVehicleBodies.luau` (RemoveMeshes), Place | IMPLEMENTED |
| Lastzug steht auf der Zufahrt neben dem Grundstück (eigener Platz, max. ein Lastzug), Reset dorthin | `VehicleService` (ROAD_TRAIN_SLOT) | TESTING_REQUIRED |
| Beladen Anhänger für Anhänger: vorderer zuerst bis zu seinem Anteil, dann „Trailer full · move forward“; Ladung je Anhänger sichtbar | `LoadingService`, `VehicleService.GetCargoFills` | TESTING_REQUIRED |
| A-Chassis-Abstimmung `vehicle_roadtrain` (14 t, Tempolimit 60 km/h – TODO_BALANCE) | Place: `AChassis.Tunes` | TESTING_REQUIRED |
| Zauntor vorne breiter (Anhänger ziehen in der Kurve nach innen), Regal aus dem Kurvenbereich | `LayoutConfig.Garage.Gate`, `PlotExterior`, Place | TESTING_REQUIRED |
| DevTool PlaceVehicle (Fahrzeug an Grundstücks-Koordinaten aufstellen) | `DevService`, `VehicleService.SpawnAt` | IMPLEMENTED |

Selbsttest (Play): Lastzug erscheint aufrecht und ruhig; fährt geradeaus, Anhänger folgen; Kurve vor dem Tor, Einfahrt durch Zaun und Wandöffnung (Anhänger ohne Hängenbleiben); Beladen: Auflieger 1 bis 25.000, dann Hinweis vorziehen, Auflieger 2 bis voll; Ausfahrtskurve durchs Rolltor mit allen Anhängern. Test-Lastzug danach entfernt, Test-Erz wieder aus dem Lager genommen.
Offen: Im Autohaus noch „Coming soon“ bis Felix' Fahrtest; FH 540 (Tipper Road Train) folgt; Tempo/Beschleunigung TODO_BALANCE.

### 18d (Version 0.42.1, 2026-10-20) – Nachbesserungen nach Felix' Test

| System | Dateien | Status |
|---|---|---|
| Fahrzeuge leise: kein Standgas, nur leichtes Motorgeräusch beim Fahren (A-Chassis-Sound ENG_Idle: Base 0, Throttle 0,06, Redline 0,04) | Place: `AChassis` (Kit + alle Tunes) | TESTING_REQUIRED |
| Glas-Rolltor in der Seiteneinfahrt, öffnet bei gefahrenen Fahrzeugen und Spielern, bleibt offen, solange ein Anhänger des Lastzugs im Torbereich ist | `HallTemplates` (SideDoor, Attribut RollerDoor), `VehicleService` (mehrere Tore, Anhänger), Place | TESTING_REQUIRED |
| Bodenmarkierung (Ladefeld, Pfeile), Turmfundament und Anzeige an Felix' verschobenen Turm (x 111,9) angepasst | `LayoutConfig.Garage` (Tower/Chute), `GarageTemplate`, Place | TESTING_REQUIRED |
| Einsteigen nur mit F (Hinweis „Drive“ am Fahrersitz, nur Besitzer); Berühren des Sitzes setzt niemanden mehr hinein; Ausparken setzt weiterhin direkt ans Steuer | `VehicleService` (addEnterPrompt) | TESTING_REQUIRED |

| FH 540 als zweiter Lastzug (Tipper Road Train): Zugmaschine 8x8 aus Felix' Modell, Kipp-Auflieger mit Plane + Dolly + zweiter Kipp-Auflieger (Anhänger vor dem Vorbereiten gerade ausgerichtet), Logos/Schriftzüge/Nummernschilder entfernt; Ladung unter der Plane (Rüssel stoppt auf der Plane); Tune 14 t, 60 km/h | Place: `VehicleBodies.vehicle_hauler(_Trailers)`, `AChassis.Tunes.vehicle_hauler`, `VehicleService` (CargoHidden je Anhänger), `Vehicles` | TESTING_REQUIRED |
| Frisch ausgeparkte Fahrzeuge: Fahrer wird erst eingesetzt, wenn A-Chassis bereit und das Fahrzeug beim Spieler geladen ist (vorher fuhr ein frisch ausgeparkter Lastzug nicht) | `VehicleService` (waitReady) | TESTING_REQUIRED |
Selbsttest (Play): FH 540 ausgeparkt, Fahrer hat Steuerung, fährt mit allen Anhängern durch die Kurve vor dem Tor; unter dem Rüssel Auflieger 1 bis 12.500, dann „Trailer full · move forward“; Test-Erz wieder aus dem Lager genommen. Seitentor öffnet, wenn ein gefahrenes Fahrzeug davor steht (26 → 0,8 hoch), und schließt wieder; neben dem Pickup F gedrückt → sitzt am Steuer, Leertaste → ausgestiegen, Hinweis wieder da, auf den Sitz fallen → kein Einsteigen; Ladefeld liegt unter dem Rüssel; Stand-Lautstärke des Motors 0,017.

### 18e (Version 0.44.4, 2026-10-21) – Fahrverhalten der Lastzüge (BUG-009 bis BUG-013)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Lastzüge mit A-Chassis ohne Federung, Allrad, 55 % vorne; mittlere Räder drehen/lenken mit (WheelExtra); größerer Lenkeinschlag (50/45°, Abbau erst ab hohem Tempo, min. 70 %); stärkere Bremsen; Anhängerräder bremsen mit (beim Bremsen und ohne Fahrer) | Place: `AChassis.Tunes.vehicle_hauler`/`vehicle_roadtrain` (Backup `assets/AChassis.rbxm`), `VehicleModelBuilder` (ExtraWheels), `TrailerBuilder.setBrake`, `VehicleService` | USER_APPROVED (Felix 2026-10-21: „läuft top, das lassen wir so“) |

Selbsttest (Play): FH 540 bremst von 37 Studs/s in ~0,7 s auf 0, danach normal rückwärts; Wendekreis bei langsamer Fahrt ~30–40 Studs. Offen: Freischalten beider Lastzüge im Autohaus nach Felix' Freigabe.

### 18f (Version 0.45.0, 2026-10-21) – Rostiges Startauto, dunkle Scheiben (D-054)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Pickup kostet 500 $ (Startauto, Level 7) | `Definitions/Vehicles.luau` | TESTING_REQUIRED |
| Pickup-Optik: verblasster Lack mit abgeplatzten Stellen und Rost, rostige Stoßstangen/Felgen/Anbauteile | Place: `VehicleBodies.vehicle_pickup`; `src/materials/RustyPickupPaint.model.json` (MaterialService), `tools/gen_rusty_paint.py`, `assets/textures/rusty_pickup_paint.png` | TESTING_REQUIRED |
| Verdunkelte, undurchsichtige Scheiben bei allen sechs Fahrzeugen (Scania: Frontscheibe ergänzt) | Place: `VehicleBodies.*` (Attribut `Window`) | TESTING_REQUIRED |

Selbsttest (Play): Pickup (v4) steht rostig in der Garage, Lack-Material und dunkle Scheiben kommen im Spiel an; alle Fahrzeugvorlagen in der Vorschau ohne Blick ins Innere.

### 18g (Version 0.46.0, 2026-10-21) – Grüner Verkaufskreis (D-056)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Verkaufsgebäude, Tresen und Verkaufsfenster entfernt; Brunnen, Beete/Bäume, Bänke, Laternen in der Platzmitte entfernt, Insel flach | `World/SellingBuilder.luau`, `World/EnvironmentBuilder.luau`, `Controllers/SellController.luau`, `Remotes` (SellAll/OpenSellMenu → Sold) | TESTING_REQUIRED |
| Grüner Verkaufskreis (Radius 36, leuchtender Rand, „SELL“, Schild): Durchfahren verkauft die Fahrzeugladung, Hineinlaufen den Rucksack, ohne Fenster | `Services/SellingService.luau`, `LayoutConfig.SellCircle` | TESTING_REQUIRED |
| Dev-Kommandos `GiveAllVehicles`, `FillVehicle` | `DevService` | TESTING_REQUIRED |

Selbsttest (Play): zu Fuß mit 200 Erz im Rucksack in den Kreis → 1.523 $ + XP, Einblendung; Cargo Van mit 300 Kohle mit ~47 Studs/s durch den Kreis → sofort verkauft (300 $), Ladung 0, keine Fehler.

### 18h (Version 0.47.0, 2026-10-22) – Neue Map-Mitte (D-057)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Mitte neu: Wiese, Zaun, Promenade um den Kreisverkehr, Gehwege mit Laternen und Baumalleen, Park mit Teich, Garten mit Pavillon, Bäume/Büsche/Blumen/Felsen | `World/CenterBuilder.luau`, `LayoutConfig.Center`, `PlotService` | TESTING_REQUIRED |
| Großer Parkplatz (3 Doppelreihen) und Parkplätze vor den drei Shops | `CenterBuilder` | TESTING_REQUIRED |
| Shops mittig zwischen den Straßen, parallel zum Sektor, mit Vorplatz | `LayoutConfig` (Offsets, SectorAngle), `*ShopBuilder` | TESTING_REQUIRED |

Selbsttest (Play): Mitte von oben und aus der Perspektive geprüft, keine Teile auf Straßen/Kreisverkehr, Verkaufskreis weiter in der Map-Mitte, keine Fehler in der Konsole.

### 18i (Version 0.48.0, 2026-10-22) – LKW-Laden (D-058)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Shop „TRUCKS“: Halle 112 × 132, 5 Stellplätze (Box Truck, Tipper Road Train, Grain Road Train, 2 × „Coming soon“), Tresen E; LKW nur noch dort, Autohaus nur Pickup/Cargo Van/High-Roof Van | `World/TruckShopBuilder.luau`, `ShopService`, `ShopController`, `Vehicles` | TESTING_REQUIRED |

### 18j (Version 0.49.0, 2026-10-25) – Größerer Kreisel, LKW-Laden an der Mitte (D-059)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Kreisel-Fahrbahn 40–86 (46 breit), Promenade 86–104, Shops und Deko nach außen | `LayoutConfig`, `EnvironmentBuilder`, `CenterBuilder` | TESTING_REQUIRED |
| LKW-Laden im Sektor zwischen Plot 4 und 5 so weit innen wie möglich, großer Parkplatz zwischen Plot 5 und 6, Garten hinter dem Teich | `LayoutConfig.TruckShop`, `TruckShopBuilder`, `CenterBuilder` | TESTING_REQUIRED |

### 18k (Version 0.50.0, 2026-10-25) – Pickaxe- und Drill-Shop größer (D-060)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Equipment-Shop 64 × 22 × 44, Machine-Shop 72 × 24 × 54 mit Markisen, Dachschildern, Fahnen, Pflanzen, Podesten | `EquipmentShopBuilder`, `MachineShopBuilder`, `World/ShopDecor.luau` | TESTING_REQUIRED |

### 18l (Version 0.50.1, 2026-10-25) – Lastzüge fahren frei durch den Kreisel (D-061)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Promenade: Sitzecke je Sektor in der Mitte (Bänke, Laternen, Beete) statt Deko an den Einmündungen; Gehweg-Laternen ab r = 149, Alleebäume ab r = 124 | `CenterBuilder`, `LayoutConfig.Center` | TESTING_REQUIRED |
| Zufahrt LKW-Laden bis an den Kreisverkehr, Korridor frei von Deko | `TruckShopBuilder.drivewayLength`, `CenterBuilder` | TESTING_REQUIRED |
| Dritte Holzhütte von der Straße zu Plot 2 weg | `LayoutConfig.Environment.Cabins` | TESTING_REQUIRED |
| Prüfwerkzeuge: Draufsicht ohne Studio (`tools/topdown`), Schleppkurven-Simulation (`tools/roundabout_sweep.py`) | `tools/` | IMPLEMENTED |

Selbsttest (ohne Studio): Draufsicht aus dem echten Code gerendert; Simulation mit allen kollidierenden Teilen, 2 Lastzüge × 6 Einfahrten × rechts/geradeaus/links × 3 Fahrlinien: keine Berührung, knappster Abstand 1,5 Studs (Laternenfuß), innerste Anhängerkante r ≈ 45 (Fahrbahn ab 40). Luau-Syntax geprüft. Play-Test in Studio steht noch aus.

### 18m (Version 0.50.2, 2026-10-26) – Pickaxe-, Drill-Shop und Autohaus größer (D-062)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Equipment-Shop 80 × 24 × 55, Machine-Shop 90 × 26 × 68, Autohaus 112 × 24 × 85; Front bleibt, Halle wächst nach hinten; Drehteller skalieren mit | `LayoutConfig`, `VehicleShopBuilder` | TESTING_REQUIRED |

Selbsttest (ohne Studio): Draufsicht mit und ohne Dach geprüft, keine Überschneidung mit Straßen, Laternen, Parkplätzen, Hütten, Wasserturm oder Windrad; Luau-Syntax geprüft.

### 18n (Version 0.51.0, 2026-10-26) – Läden innen wie echte Geschäfte (D-063)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Einrichtungs-Baukasten | `World/ShopInterior.luau` | TESTING_REQUIRED |
| Pickaxe-Shop innen (Kassen, Gangregale, Rucksack-Abteilung, Spitzhacken-Wand, Probier-Fels …) | `EquipmentShopBuilder` | TESTING_REQUIRED |
| Drill-Shop innen (Podeste, Verkauf, Wartebereich, Ersatzteile, Service) | `MachineShopBuilder` | TESTING_REQUIRED |
| Autohaus innen (Empfang, Verkauf, Übergabe, Lounge, Kinderecke) | `VehicleShopBuilder` | TESTING_REQUIRED |
| LKW-Laden innen (Verkauf, Lounge, Ersatzteile, Reifen) | `TruckShopBuilder` | TESTING_REQUIRED |

Selbsttest: alle vier Läden im Bearbeitungsmodus von oben und innen angeschaut; im Play bauen sich alle ohne Fehler auf, alle vier Tresen-Prompts vorhanden, Pickaxe-Kasse öffnet das Shop-Fenster.

0.51.1 – Überschneidungsprüfung aller Teile (tools/topdown): fünf Stellen behoben. Rucksack-Tisch ragte in die Spitzhacken-Wand, Wandregal in die Pflanze (Pickaxe-Shop); Pflanze stand in der Ölwanne, Kaffeetheke in der Eingangspflanze (Drill-Shop); LKW-Tresen stand auf der Infotafel von Stellplatz 5, jetzt an der Seitenwand. Danach keine ungewollten Überschneidungen mehr.

### 18o (Version 0.51.2 / 0.51.3, 2026-10-27) – Shop-Parkplätze an die Straße (D-064, D-065)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Shop-Parkplätze von Gehweg zu Gehweg, exakt an der Gehwegkante (Dreiecke statt schräger Streifen), je Seite eine Einfahrt über den Gehweg zur Straße, Vorfeld bis zur Promenade; keine Deko auf der Fläche | `CenterBuilder` (`sidewalkSpan`, `flatTriangle`, `shopLot`) | TESTING_REQUIRED |
| Lücken 13 × 29 Studs (größtes Auto High-Roof Van 9,7 × 26,4); 5–6 Lücken je Shop, an den Enden Platz zum Einbiegen | `LayoutConfig.Center` | TESTING_REQUIRED |
| Großer Parkplatz: 2 Module (Fahrgasse mit Lückenreihe links und rechts), Ecken mind. 6 Studs im Zaun, Hütten bleiben frei | `CenterBuilder` (`parkingLot`), `LayoutConfig.Center.BigLotModules` | TESTING_REQUIRED |
| Pylon (Autohaus) und Schau-Drill (Drill-Shop) auf den Vorplatz versetzt | `VehicleShopBuilder`, `MachineShopBuilder` | TESTING_REQUIRED |
| 0.51.4: Großer Parkplatz an beide Straßen angebunden – 4 Zufahrten entlang der Fahrgassen mit Mittellinie und Einfahrt über den Gehweg; keine Laterne auf Einfahrten (D-067) | `CenterBuilder` (`bigLotLayout`) | TESTING_REQUIRED |
| 0.51.6: Vorfeld der Shop-Parkplätze liegt unter dem Promenadenpflaster, die runde Kante verdeckt die Stufen der Asphaltstreifen (Nachtrag zu BUG-015) | `CenterBuilder` (`shopLot`) | TESTING_REQUIRED |

Selbsttest (ohne Studio, tools/topdown): Draufsicht aller Parkplätze; Überschneidungsprüfung Asphalt gegen alle Teile: nichts steht mehr auf den Parkplätzen (vorher: Asphalt unter Shop-Fronten, Fahnen, Pylon, Schau-Drill, einer Gehweg-Laterne, einem Baum; großer Parkplatz auf Hütte 2 und Zaun). Lastzug-Simulation am Kreisel erneut gerechnet.

### 19a (Version 0.61.0, 2026-10-30) – Büro-Upgrade: Premium-Firmenbüro (D-082)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Kaufknopf „UPGRADE PREMIUM OFFICE“ neben der Hütte, $35.000 ab Level 15, serverseitige Prüfung, Besitz gespeichert | `OfficeUpgrades.luau` (neu), `BuildingService.luau`, `LayoutConfig.luau` | TESTING_REQUIRED |
| Umbau Hütte → Premium-Büro (und zurück nach Prestige) | `BuildingService.luau`, `BuildTemplates.luau` (`buildOfficeUpgrade`) | TESTING_REQUIRED |
| Vorlage Premium-Büro: Farben, Texturen, 13 Lichter, Kollision, Monitor als Firmen-Computer, Spawn vor dem Sofa | Place-Datei: `ServerStorage.Vendor.PremiumOffice` – **Place speichern!** Sicherung `assets/PremiumOffice.rbxm` (Rücktest 512 Objekte, 0 Abweichungen) | TESTING_REQUIRED |
| Glastüren öffnen automatisch nach außen | `AutoDoorController.luau` (Drehtüren) | TESTING_REQUIRED |
| 0.61.1: Firmenname auf Logowand und Fußmatte statt „YOUR COMPANY“ (D-083); Rücktest Vorlage 517 Objekte, 0 Abweichungen | `BuildingService.luau`, Vorlage `PremiumOffice` | TESTING_REQUIRED |

Selbsttest (Play): Knopf erscheint mit „$35,000“. Büro per DevTools gesetzt: Premium-Büro steht in der Hallenecke, Hütte und Knopf weg. Türen öffnen sich beim Herangehen und schließen wieder. Die Figur läuft hinein und um Schreibtisch und Sofa; der Computer-Prompt ist in Reichweite, der Spawn-Punkt liegt vor dem Sofa. Danach zurückgesetzt: Hütte und Knopf wieder da. Keine Skriptfehler. Echter Kauf nicht getestet (Felix' Spielstand hat $10K). Innen- und Außenansicht geprüft.

### 18z (Version 0.60.0, 2026-10-30) – Neue Starter-Blechhütte (D-081)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Hütte 27 × 22 aus Felix' Paket statt der alten Part-Hütte, ohne Türblatt, Farben aus der GLB, unsichtbare Kollisionsboxen (Boden, Stufen, Wände, Fenster, Dach) | Place-Datei: `Workspace.HallLayout.Office.StarterHut` – **Place speichern!** Sicherung `assets/HallLayout.rbxm` (Rücktest 6.355 Objekte, 0 Abweichungen; wie bisher ohne die 8 Unions von Stuhl und Bett) | TESTING_REQUIRED |
| Schreibtisch mit Laptop, Stuhl, Bett 0,48 höher; Schrank an die Rückwand (passt an der Seitenwand nicht unters Dach) | `Office/Desk`, `Chair`, `Bed`, `Wardrobe` | TESTING_REQUIRED |
| Deko: Tischlampe, Holzkiste am Bett, Metallregal am Bett, Deckenlampe; beide Lampen mit echtem SpotLight | `Office/DeskLamp`, `BedsideCrate`, `BedShelf`, `CeilingLamp` | TESTING_REQUIRED |

Selbsttest: Play ohne Fehler; Figur läuft über die Stufen durch den Eingang auf den Boden und wieder hinaus; keine Überschneidungen der Möbel (Lampe steht auf dem Tisch); Spawn-Anker auf dem Bett mit angehoben; Innen- und Außenansicht geprüft.

### 18y (Version 0.59.2, 2026-10-29) – Drill-Shop-Verkaufstresen (D-080)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Tresen aus Felix' Paket mit Verkäufer dahinter, BUY-Bildschirm zum Kunden | Place-Datei: `ServerStorage.Vendor.DrillCounter` – **Place speichern!** Sicherung `assets/DrillCounter.rbxm` (Rücktest 28 Objekte, 0 Abweichungen, Bildschirm-Texturen inklusive); `MachineShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest: Play ohne Fehler; Kasse auf der Kundenseite, BUY-Bildschirm zum Kunden, Verkäufer dahinter mit Blick zum Kunden, keine Überschneidungen; Bild geprüft; Podium-Ansicht öffnet wie bisher.

### 18x (Version 0.59.0, 2026-10-29) – Laptop „Mine OS“ V4 (D-079)

| System | Dateien | Status |
|---|---|---|
| V4-Oberfläche (Desktop, Taskleiste, 9 maximierte Apps, Prestige-Dialog) | `src/client/UI/MineOS_Laptop.rbxmx` (neu, aus Felix' Paket) | TESTING_REQUIRED |
| Navigation: nur Taskleiste, eine App maximiert, Minimieren/Schließen → Desktop, Taskleisten-X schließt den Laptop, Escape schließt | `LaptopController.luau` (neu geschrieben) | TESTING_REQUIRED |
| Alle Apps mit echten Werten und Aktionen (Worker, Kisten, Elevator-Upgrade, Drills, Luck, Prestige, Handelsanfragen); Beispiel-Upgrades ohne Spielsystem ersetzt oder ausgeblendet | `LaptopController.luau` | TESTING_REQUIRED |
| Hotbar ausgeblendet, solange der Laptop offen ist | `LaptopController.luau` | TESTING_REQUIRED |
| 0.59.1: Laptop-Schließen oben rechts neben dem Laptop statt in der Taskleiste; Escape schließt (getestet: Klick bei offener App und Escape schließen, Hotbar/Kamera zurück) | `LaptopController.luau` | TESTING_REQUIRED |
| Kleine Bildschirme: Texte skalieren, volle Höhe unter 500 px | `LaptopController.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (echte Mausklicks auf die Taskleiste): alle 9 Apps öffnen einzeln, maximiert, mit Markierung in der Taskleiste und echten Werten (Felix' Spielstand: Level 17, $10.15K, Lager 8.000/8.000, 1 Worker wartend, Drill MK1 Lv 2, Elevator 350); Minimieren → Desktop, App-X → Desktop, Taskleisten-X → Laptop zu, Hotbar und Kamera zurück. Größentest 640×360, 812×375, 1024×768, 1366×768, 1920×1080, 2560×1440 über alle Apps: kein Textüberlauf; kleinste Schrift 7 px (Handy), sonst ≥ 9 px. Nicht getestet: Prestige-Bestätigung (braucht Level 100) und Kaufaktionen (hätten Felix' Spielstand verändert) – die Remotes sind dieselben wie vorher. Bild nicht geprüft (Studio-Ansicht schwarz).

### 18w (Version 0.58.5, 2026-10-29) – Autohaus-Eingang mit Schiebetüren (D-078)

| System | Dateien | Status |
|---|---|---|
| Eingang 16 breit, keine Pfosten in der Öffnung, Oberlicht aus Glas | `VehicleShopBuilder.luau` | TESTING_REQUIRED |
| Automatische Glas-Schiebetüren (öffnen ab 12 Studs Abstand, für alle Spieler) | `AutoDoorController.luau` (neu), `VehicleShopBuilder.luau` | TESTING_REQUIRED |
| 0.58.6: BUG-018 – kein Spalt mehr über Glas und Türen, Flügel schließen ganz, Auslösebereich nur direkt vor/hinter der Tür | `VehicleShopBuilder.luau`, `AutoDoorController.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP: Play ohne Fehler; keine Pfosten/Sockel mehr in der Türöffnung; Spieler 40 Studs entfernt → Tür zu, 6 Studs vor der Tür → beide Flügel ganz offen (7,7 Studs).

### 18v (Version 0.58.3, 2026-10-29) – Felix' Änderungen an den Läden (D-077)

| System | Dateien | Status |
|---|---|---|
| Drill-Shop aufgeräumt (Fahne, Ständer, Verkaufsplätze, Theke, Reifen, Schriftzug weg; Wartebereich neu), Pickaxe-Shop ohne Fahnen, LKW-Laden mit einem Tor in der Mitte und Lounge weiter vorne | `MachineShopBuilder.luau`, `EquipmentShopBuilder.luau`, `TruckShopBuilder.luau` | TESTING_REQUIRED |
| 0.58.4: Drill-Shop zwei Schauflächen rechts (MK8, MK11) vor Spind und Ölfässern, orange Fahne mit „DRILLS“ senkrecht | `MachineShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest: Vergleich der bearbeiteten Vorschau mit einem frischen Bau (Teil für Teil bzw. Modell für Modell); nach der Übernahme entspricht die neu gebaute Vorschau Felix' Stand; Play ohne Fehler.

### 18u (Version 0.58.0, 2026-10-28) – Drill-Pack (D-075) und Rucksack-Leuchten (D-076)

| System | Dateien / Instanzen | Status |
|---|---|---|
| 3D-Vorlagen L01–L30 mit Rotor/Rollern und Drehpunkten aus Drill_Config | Place-Datei: `ServerStorage.Vendor.Drills` – **Place speichern!** Sicherung `assets/Drills.rbxm` (Rücktest 408 Objekte, 0 Abweichungen); `Definitions/DrillModels.luau` (neu) | TESTING_REQUIRED |
| MK1–MK12 mit neuen Modellen, MK13–MK30 neu (Werte TODO_BALANCE) | `Drills.luau` | TESTING_REQUIRED |
| Drill im Mining-Slot nach echter Länge, Statuslampe, Staub an der Spitze | `DrillModelBuilder.luau` | TESTING_REQUIRED |
| Bohrkopf dreht um die Bohrachse, ab MK20 Schneidrollen gegenläufig | `DrillAnimController.luau` | TESTING_REQUIRED |
| Drill-Shop: Drehteller mit Podium-Ansicht (Drills + Förderbänder), Kamera passt sich der Drill-Größe an; nur 4 Deko-Drills | `MachineShopBuilder.luau`, `ShowcaseItems.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Rucksack-Leuchten nach Stufe (schwach bis 13, dann stärker, Ende überbelichtet) | `BackpackModels.luau` | TESTING_REQUIRED |
| 0.58.1: Drills größer (MK1 6,6 → MK20 19,6 → MK30 30 Studs), Slot-Versatz für große Köpfe, Drill-Shop angepasst (0.58.2: Drehteller Radius 16, MK30 passt ganz drauf, Schwenkbereich frei); alle 30 in beiden Slots kollisionsfrei geprüft | `DrillModels.luau`, `DrillModelBuilder.luau`, `MachineShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP: Play ohne Fehler; Test-Drill MK25 auf „Running“: Rotor dreht um die Bohrachse ohne zu wandern, Rollen drehen mit; Drill-Shop-Kasse öffnet die Podium-Ansicht (Drill MK1, Kamera 9 Studs statt 24), nichts ragt in den Drehteller, Deko-Drills stoßen an nichts. Bilder konnten nicht geprüft werden (Studio-Ansicht schwarz, Fenster vermutlich minimiert); ein Drill im Mining-Slot wurde nicht im Spiel platziert.

### 18t (Version 0.57.0, 2026-10-28) – 22 Rucksäcke aus dem Rucksack-Pack (D-074)

| System | Dateien / Instanzen | Status |
|---|---|---|
| 22 Stufen (9 ohne, 13 mit Leuchten), alte Werte als Anker, Zwischenstufen TODO_BALANCE | `Backpacks.luau` (`LegacyIds`, `Glow`) | TESTING_REQUIRED |
| Spielstand v13: alte Rucksack-IDs → neue Stufe mit denselben Werten | `DataSchema.luau` | TESTING_REQUIRED |
| 3D-Vorlagen der 22 Rucksäcke | Place-Datei: `ServerStorage.Vendor.Backpacks` – **Place speichern!** Sicherung `assets/Backpacks.rbxm` (Rücktest 115 Objekte, 0 Abweichungen) | TESTING_REQUIRED |
| Rucksack sichtbar auf dem Rücken, wechselt beim Ausrüsten | `BackpackVisualService.luau` (neu), `BackpackModels.luau` (neu), `ShopService.luau` | TESTING_REQUIRED |
| Glow (Neon + Licht, Bloom nur falls keiner da) | `BackpackModels.applyGlow` | TESTING_REQUIRED |
| Rucksack-Kasse links vom Eingang, öffnet Podium im Reiter Backpacks; rechte Kasse öffnet Pickaxes | `EquipmentShopBuilder.luau`, `ShopService.luau`, `ShopController.luau` | TESTING_REQUIRED |
| Podium, Rucksack-Tisch (alle 22) und Puppen mit echten Modellen | `ShowcaseItems.luau`, `EquipmentShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP: Play ohne Fehler (25 Services); Felix' Spielstand auf v13 umgestellt (Reinforced → Copper Prospector, 1.000); Rucksack am Rücken sichtbar; Rucksack-Kasse mit Verkäuferin links vom Eingang; Podium öffnet im Reiter Backpacks (Bronze Drill Pack, 4 / 22, 1.000 → 1.750); Tisch mit 22 Modellen, Puppen mit leuchtenden Rucksäcken.

### 18s (Version 0.56.0, 2026-10-28) – Großer Parkplatz als eine Fläche (D-073)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Eine Asphaltfläche parallel zu den Gehwegen, dem Zaunbogen folgend, Hütte ausgespart; 4 Lückenreihen, 2 verbundene Fahrgassen | `CenterBuilder.luau` (`bigLotPlan`) | TESTING_REQUIRED |
| Zwei große Einfahrten (24 Studs) zu beiden Straßen; alte Module, Grüninseln und 4 Zufahrten entfernt | `CenterBuilder.luau`, `LayoutConfig.Center` | TESTING_REQUIRED |
| 0.56.1: dünner Asphaltstreifen hinter der Hütte (lief bis zur linken Straße) entfernt | `CenterBuilder.luau` (`bigLotPlan`) | TESTING_REQUIRED |

Selbsttest in der Studio-Vorschau: Draufsicht – eine durchgehende Fläche, linke Kante parallel zur Straße, Bäume nicht auf dem Asphalt, Hütte frei; rechte Einfahrt aus der Nähe geprüft (Gehweg unterbrochen, Laterne daneben). Danach trennte Studio die Verbindung, Play-Test steht aus. Hinweis: Weil die alten Inselbäume wegfallen, sind die zufällig verteilten Bäume der Mitte etwas anders verteilt.

### 18r (Version 0.55.0, 2026-10-28) – Autohaus: Tresen vorne, Drehteller-Kaufansicht (D-072)

| System | Dateien / Instanzen | Status |
|---|---|---|
| Verkaufstresen vorne mittig mit Verkäufer, Prompt auf der Kundenseite; alter Tresen hinten rechts und Empfang entfernt | `VehicleShopBuilder.luau` | TESTING_REQUIRED |
| Großer Drehteller hinter dem Tresen mit `ShowcaseSpot`/`ShowcaseCamera`; Kasse öffnet die Podium-Ansicht | `VehicleShopBuilder.luau`, `ShopController.luau` (unverändert, nutzt D-070) | TESTING_REQUIRED |
| Fahrzeugmodelle für die Ansicht (alle Autohaus-Fahrzeuge, ohne LKW) | `ShowcaseItems.luau` (`ShowcaseModels.vehicle`) | TESTING_REQUIRED |
| Ausstellungsfahrzeuge links/rechts vorne und rechts hinten | `VehicleShopBuilder.luau` | TESTING_REQUIRED |
| 0.55.1: Felix' Änderungen übernommen (Schreibtische und Übergabezone weg, Pflanzen an die Seiten, Bildschirm/Schlüsselablage gedreht); großer Teller hinten mittig, seit 0.55.2 leer (Inhalt folgt später) | `VehicleShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP: Play ohne Fehler, 3 Fahrzeugmodelle in `ShowcaseModels.vehicle`; Kasse öffnet die Ansicht (Pickup, 1 / 3, OWNED), Kamera und Auto an der richtigen Stelle. Bild konnte nicht geprüft werden (Studio-Ansicht schwarz, Fenster vermutlich minimiert); stattdessen geprüft: nichts ragt in den Drehteller, Ausstellungsfahrzeuge stoßen an nichts, Sicht von der Kamera auf das Auto an 11 Punkten frei.

### 18q (Version 0.54.0, 2026-10-27) – 25 Spitzhacken aus dem Pickaxe-Pack (D-071)

| System | Dateien / Instanzen | Status |
|---|---|---|
| 25 Stufen mit neuen IDs und englischen Namen, alte Werte als Anker, Zwischenstufen TODO_BALANCE | `Pickaxes.luau` (`LegacyIds`, Feld `Model`) | TESTING_REQUIRED |
| Spielstand v12: alte Spitzhacken-IDs → neue Stufe mit denselben Werten | `DataSchema.luau` | TESTING_REQUIRED |
| 3D-Vorlagen der 25 Hacken | Place-Datei: `ServerStorage.Vendor.Pickaxes` – **Place speichern!** Sicherung `assets/Pickaxes.rbxm` (Rücktest 195 Objekte, 0 Abweichungen) | TESTING_REQUIRED |
| Werkzeug in der Hand aus der Vorlage (unsichtbarer Griff bei 22 % der Höhe); 0.54.1: Stiel aufrecht, Kopf oben (BUG-017) | `PickaxeModels.luau` (neu), `ToolBuilder.luau` | TESTING_REQUIRED |
| Podium-Ansicht zeigt die Vorlagen (Breitseite zur Kamera) | `ShowcaseItems.luau` | TESTING_REQUIRED |
| Spitzhacken-Wand: alle 25 in zwei Reihen (13 + 12), Stufe 1 oben links, Namensschild je Hacke | `EquipmentShopBuilder.luau` | TESTING_REQUIRED |
| 0.55.3: Felix' Änderungen übernommen – Riesen-Spitzhacke auf dem Dach, blaue Fahne und Spitzhacke im Fels entfernt | `EquipmentShopBuilder.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP: Play ohne Fehler; Felix' Spielstand auf v12 umgestellt (ausgerüstet Iron Pickaxe); Hacke in der Hand aus dem Mesh-Modell; Wand mit 25 Hacken in richtiger Reihenfolge; Podium zeigt Gold Pickaxe (nächste Stufe) mit Power 2 → 3.

## Phase 12 – Content Expansion – Details

Schritte: 12a alle Minen/Erze/Barren über zentrale Kurven · 12b weitere Spitzhacken, Rucksäcke, Drills, Fahrzeuge, Ausbaustufen (offen).

### 12a – Minen 09–100, Erze, Barren (Version 0.19.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Zentrale Wachstumskurven (Q-026, `TODO_BALANCE`): Erzwert ab Lead × 1,6 bis Platinum, danach × 1,35, auf 2 Stellen gerundet; Erz-XP folgt der Level-Kurve; Barren = 2 Erz × 1,4 (XP × 1,25); Minen-Level linear Mine 08 (L16) → Mine 100 (L100); Minenpreis ab Mine 09 = Erzwert × 4.500 (zweite Mine × 1,25). Bestätigte Einzelwerte (D-017/D-019/D-028) haben Vorrang. | `src/shared/Definitions/ContentCurve.luau`, `BalanceConfig.ContentCurve`, `Ores.luau`, `Mines.luau`, `Recipes.luau` | TESTING_REQUIRED |
| Folge: alle 100 Minen haben Level und Preis (kein „Coming soon“ mehr), alle 50 Erze und 22 Barren sind verkaufbar, alle Metall-Rezepte aktiv | – | TESTING_REQUIRED |

### 12c – Fahrzeuge & Fahrzeughaus (Version 0.21.0) – TESTING_REQUIRED

| System | Dateien / Instanzen | Status |
|---|---|---|
| Tipper Truck (Level 25, 12.000) und Mining Hauler (Level 45, 25.000) – Werte Q-028, Modelle vorläufig (Kipper-Mulde bzw. Muldenkipper mit Fahrerhaus links, große Räder) | `Vehicles.luau`, `VehicleModelBuilder.luau` (Bauformen Truck/Hauler) | TESTING_REQUIRED |
| A-Chassis-Abstimmung je neuem Fahrzeug (aus Box Truck abgeleitet: Gewicht 7.000 / 9.500 kg, Drehmoment 700 / 950) | Place-Datei: `ServerStorage.Vendor.AChassis.Tunes.vehicle_truck` / `vehicle_hauler` – **Place speichern!** | TESTING_REQUIRED |
| Fahrzeughaus größer (90 × 68 statt 72 × 56), zwei Reihen à drei Drehteller, max. 6 Fahrzeuge (D-036), Fahrzeuge quer, Infotafel vor jedem Drehteller; frei vom Machine-Shop | `VehicleShopBuilder.luau`, `LayoutConfig.VehicleShop` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-10):
- Play ohne Fehler; Fahrzeughaus zeigt 5 Fahrzeuge; keine Überschneidung zwischen Fahrzeugen, Möbeln und dem Machine-Shop.
- Tipper Truck und Mining Hauler mit A-Chassis gebaut (Sitz, Ladung vorhanden), Hauler gefahren: fährt geradeaus an, bleibt aufrecht.
- 12a/12b im Spiel: 100 Minen (Mine 09 Level 17 / $36K, Mine 100 Level 100 / $180B), 22 Rezepte aktiv; Rucksacktisch: alle 7 Rucksäcke liegen auf dem Tisch.

### 12b – Ausrüstung, Drills, Upgrades (Version 0.20.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| 6 weitere Spitzhacken (Reinforced, Industrial, Titanium, Tungsten Carbide, Diamond-Tipped, Star Metal) mit eigener Kopffarbe (Q-027) | `Pickaxes.luau` | TESTING_REQUIRED |
| 4 weitere Rucksäcke (Expedition, Heavy Duty, Titan, Colossus), max. 15.000 (Q-027) | `Backpacks.luau` | TESTING_REQUIRED |
| Drills MK4–MK6 (1.200 / 3.000 / 7.500 Erz/Min, Puffer 5 Minuten), Modell ab MK4 so groß wie MK3 (passt in jeden Slot), eigene Farben (Q-027) | `Drills.luau` (`Drills.Scale`), `DrillModelBuilder.luau` | TESTING_REQUIRED |
| Lager-Upgrades bis 500.000, Elevator-Upgrades bis 10.000 je Fahrt (Q-027) | `BalanceConfig.Storage/Elevator.Upgrades` | TESTING_REQUIRED |
| Equipment-Shop: Rucksacktisch auf 22 Studs verlängert, Rucksäcke nach Breite verteilt (alle 7 passen); Spitzhacken-Wand zeigt alle 9. Machine-Shop zeigt weiter MK1–MK3 (drei Plätze), MK4–MK6 im Shop-Fenster | `EquipmentShopBuilder.luau`, `MachineShopBuilder.luau` | TESTING_REQUIRED |

## Phase 11 – Prestige (Version 0.18.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Prestige-Werte zentral: ab Level 100, Bonus je Prestige +10 % Verkaufsgeld, +5 % Mining Speed (max. +50 %) – additiv, kein x2/x4 (bestätigt, D-034) | `BalanceConfig.Prestige`, `src/shared/Util/PrestigeLogic.luau` | TESTING_REQUIRED |
| Reset als reine Funktion (D-033): Vorlage + Erhaltenes (Zähler +1, Firma, Spitzhacken, Rucksäcke, Fahrzeuge ohne Ladung/Stellplatz, Robux-Käufe, Einstellungen, Statistik, ID-Zähler); neuer Offline-Zeitstempel | `src/server/Util/PrestigeReset.luau` | TESTING_REQUIRED |
| Remote `Prestige`: nur ab Level 100, am eigenen Laptop, nicht im Handel, nicht im Fahrzeug, kein Doppelauslösen; Reset atomar in einem Mutate, sofort Save; danach Fahrzeuge weg, Gebäude neu (Startzustand), Worker-Figuren weg, Spieler respawnt, Meldung „PRESTIGE n!“ | `src/server/Services/PrestigeService.luau`, `TradeService.IsTrading`, `VehicleService.ClearAll` | TESTING_REQUIRED |
| Boni wirken: Verkaufsgeld × Faktor (XP unverändert), Mining-Cooldown Server und Client mit Speed-Faktor, Verkaufsfenster zeigt „(+n% Prestige)“ | `SellingService.luau`, `MiningService.luau`, `MiningController.luau`, `SellController.luau` | TESTING_REQUIRED |
| Laptop-App PRESTIGE: Zähler, aktueller Bonus, Voraussetzung mit Balken, Bonus nach dem nächsten Prestige, Listen RESETS / YOU KEEP; Bestätigung in 2 Schritten (PRESTIGE… → PRESTIGE? mit 3 s Wartezeit, CANCEL) | `LaptopController.luau`, `Strings.Laptop` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-10):
- Reset mit Testprofil (ohne Felix' Spielstand): Zähler 2 → 3, Geld $800, Level 1, Gebäude/Lager/Worker/Drills/Schmelzer/Puffer/Minen/Rucksack leer, Elevator 100; Firma, Spitzhacke, Fahrzeug (ohne Ladung, ohne Stellplatz), Robux-Käufe, ID-Zähler erhalten; neuer Offline-Zeitstempel.
- Play: 24 Services / 20 Controller ohne Fehler; Remote `Prestige` bei Level 8 → `LEVEL_TOO_LOW` (Spielstand unverändert).
- Laptop-App PRESTIGE zeigt Zähler, Voraussetzung (Level 8 / 100), Bonus, beide Listen und den gesperrten Knopf.
- Echtes Prestige nicht ausgeführt (würde Felix' Spielstand zurücksetzen) → Test 11.2–11.8.

## Phase 10 – Offline-Produktion (Version 0.17.0) – TESTING_REQUIRED

| System | Dateien | Status |
|---|---|---|
| Offline-Zeit nur aus der Serverzeit: `LastValidTime` (bei jedem Save gesetzt) bis Login, gekappt auf 3600 s; neues Profil = 0 | `DataService.luau` (`GetOfflineSeconds`), `GameConfig.Offline` | TESTING_REQUIRED |
| Offline-Simulation (D-032): Abschnitte zu 10 s (eine Elevator-Fahrt), max. 360; je Abschnitt Lohn (jede Minute, Einstellungsreihenfolge, unbezahlte pausieren) → Mining-Worker/Drills in den Slot-Puffer → Transport → Elevator → Lager → Förderband → Schmelzer → Förderband → Lager; jeder Schritt nur bis zur Kapazität des nächsten; kein Geld aus Produktion, Fahrzeuge unberührt | `src/server/Util/OfflineSimulation.luau` | TESTING_REQUIRED |
| OfflineService: rechnet beim Login nach, schickt ab 60 s Abwesenheit die Zusammenfassung (nur Serverwerte) | `src/server/Services/OfflineService.luau`, Remote `OfflineSummary` | TESTING_REQUIRED |
| Fenster „WHILE YOU WERE AWAY – n MIN“: abgebautes Erz je Sorte, geschmolzene Barren, gezahlter Lohn, Lagerfüllung mit Balken, Hinweise (Lager voll nach n min, Worker unbezahlt, 1-Stunden-Grenze), CONTINUE | `src/client/Controllers/OfflineController.luau`, `Strings.Offline` | TESTING_REQUIRED |
| DevTool `SimulateOffline(player, seconds)` – gleicher Weg wie beim Login | `DevService.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-10):
- Rechnung mit Testprofilen (ohne Felix' Spielstand):
  - 1 Mining- + 1 Transport-Worker, Lager 1.000, 60 min → Lager nach 33 min voll (2.000 s), danach Elevator (100) und Slot-Puffer (200) voll, abgebaut 1.300, Lohn 540.
  - Großes Lager, 10 min → 300 Erz (30/min), Lohn 90.
  - Kein Geld → keine Produktion; Geld für 3 Minuten → 90 Erz, danach pausiert.
  - Drill MK3 ohne Transport → Puffer 2.500 voll, dann Stopp.
  - Ohne Lager → nichts.
  - Schmelzer mit beiden Bändern, 10 min → 200 Kupferbarren (1 je 3 s) zurück im Lager, Kohle bleibt liegen; nur Band zum Schmelzer → Ablage nach 100 Barren voll; Trichter mit 50 Erz → 25 Barren.
- Echter Login mit Felix' Profil: 335 s offline → 1.815 Erz (5 Drills MK1 + 1 Miner = 330/min), Lohn 174 (29/min), Fenster „WHILE YOU WERE AWAY – 6 MIN“ erschien.
- `SimulateOffline` mit 0 s → „nichts zu tun“, mit 99.999 s → auf 3.600 s gekappt, Hinweis „limited to 1 hour“. Felix' Geld danach auf den Stand vor diesem Test zurückgesetzt ($3.627).
- Stop → Play nach 3 s: kein Fenster (unter 60 s), Geld blieb erhalten.

## Nachbesserungen nach Felix' Test vom 2026-10-10 (Version 0.16.1) – TESTING_REQUIRED

Testergebnis Felix: 0 ok · 1 Drills ok (Shop-Optik verbessern) · 2 ok bis auf Bohrkopf und Namensschild · 3 Garage ok bis auf die Ecke und den Motorsound/Tacho · 4 Minenkauf ok, Schmelzer/Förderbänder im nächsten Test · 5 Handel ganz am Ende.

| Änderung | Dateien / Instanzen | Status |
|---|---|---|
| BUG-002: Bohrkopf drehte sich um die falsche Achse (Pivot war der gedrehte Zylinder) → Pivot ist jetzt die Bohrachse | `DrillModelBuilder.luau` | TESTING_REQUIRED |
| BUG-003: Namensschild ragte in die Lüftungsgitter → Lüftung nur noch rechts, eigene Namensschilder links/rechts, Tank nach außen | `DrillModelBuilder.luau` | TESTING_REQUIRED |
| BUG-004: Werkbank im Machine-Shop ragte in eine Stütze → Werkstatt neu zwischen den Stützen | `MachineShopBuilder.luau` | TESTING_REQUIRED |
| Machine-Shop: Kasse direkt rechts am Eingang mit Schild „$ CASHIER“ und Monitor, alle 3 Drills (MK1–MK3) auf breiter Plattform mit Infotafeln, größere Werkstatt (Lochwand mit Werkzeug, Regalbrett, Unterschränke, Schraubstock, Schleifbock, Ständerbohrmaschine, Leuchte, Werkzeugwagen, Gasflaschen), Deko (2 Teileregale, Spinde, Ölfässer, Ersatzbohrköpfe, Laufkran, Sicherheitsschilder, Feuerlöscher, Eingangsmatte) | `MachineShopBuilder.luau` | TESTING_REQUIRED |
| Garage-Ecke rechts neben dem Ring: alte 3 Gegenstände entfernt; nach Felix' Rückmeldung keine Werkstatt, nur Deko: 2 Hochregale (Vorder- und Seitenwand) mit Kartonpaletten, Ölfässer auf Auffangwanne und auf Palette, Kartonpaletten und Stapel leerer Paletten am Boden, Feuerlöscher | `GarageTemplate.luau` | TESTING_REQUIRED |
| Fahrzeuge: Tacho (A-Chassis-Plugin „Gauges“) entfernt; nur noch ein leiser Motorton (Leerlauf-Loop, Tonhöhe steigt sanft mit der Drehzahl, Reichweite 80 Studs), alle anderen Sounds (Auspuff, Getriebe, Turbo, Lader, BOV, Zündung) entfernt | Place-Datei: `ServerStorage.Vendor.AChassis` (Kit + 3 Tunes) – **Place speichern!** | TESTING_REQUIRED |
| Balancewerte bestätigt (D-031): Drill MK3 500 Erz/Min, Puffer 2.500 (wie MK1/MK2 für 5 Minuten); Förderband MK1 $15.000 ab Level 12, MK2/MK3 entfernt bis Schmelzer-Upgrades; `TODO_BALANCE` für Q-020/021/024 entfernt | `Drills.luau`, `Conveyors.luau`, `Vehicles.luau`, `BuildSteps.luau` | TESTING_REQUIRED |

Selbsttest per Studio-MCP (2026-10-10):
- Überschneidungsprüfung Machine-Shop (alle Teile gegeneinander): keine Überschneidung zwischen Einrichtung, Wänden/Stützen und den 3 Drills; nur gewollte Verbindungen innerhalb eines Objekts.
- Überschneidungsprüfung Garage-Ecke gegen Garage und Hallenwände/-stützen: nur der Feuerlöscher-Halter sitzt (gewollt) an der Stütze.
- Bohrkopf aller 3 Drills: Pivot liegt auf der Bohrachse, Drehung um 73° → kein Teil ändert seinen Abstand zur Achse.
- Testfahrzeug (Pickup): nur ein Motorton (Lautstärke ~0,3), kein Tacho im A-Chassis-Interface, keine Fehler im Output.

## Werkzeuge

| Werkzeug | Dateien | Status |
|---|---|---|
| Studio-Plugin „Idle Miner Preview“: Toolbar-Knopf baut die Welt im Bearbeitungsmodus auf/ab (dieselben World-Builder wie der Server, frische Module bei jedem Aufbau, `Workspace.EditPreview` mit Archivable = false) – D-023 | `plugin/EditPreview.server.luau`, `plugin.project.json` | USER_APPROVED |

Selbsttest per Studio-MCP (2026-10-04): Aufbau im Edit-Modus mit 3.465 Teilen (6 Plots, Plot 1 voll ausgebaut, Stadtmitte, 6 Minenräume); `ReplicatedStorage.Shared` danach unverändert; beim Play nicht mitkopiert (Server-Workspace: nur Plots, MineShafts, Center); Plugin nach `%LOCALAPPDATA%\Roblox\Plugins\IdleMinerPreview.rbxm` gebaut. Freigabe Felix 2026-10-04 („passt“).

---

# Documentation Audit

Stand: 2026-10-04

## Documents Read

Alle 21 Dateien vollständig gelesen: `docs/00_READ_ME_FIRST.md` bis `docs/20_MASTER_INSTRUCTIONS_FOR_CLAUDE.md`.

Hinweis: Mehrere Dokumente verweisen auf Dateinamen, die es nicht gibt (z. B. `08_PLAYER_EQUIPMENT.md`, `16_TECHNICAL_ARCHITECTURE.md`, `17_SECURITY_AND_ANTI_EXPLOIT.md`, `18_PERFORMANCE.md`, `VISUAL_REFERENCES/01_MAP_TOPDOWN.png`). Das sind Überbleibsel einer älteren Gliederung. Inhaltlich entsprechen sie `10`, `15`, `15`/`18`, `15`/`18` und den PNGs in `docs/references/`.

## Visual References Inspected

| Datei | Inhalt | Wichtigste Erkenntnisse |
|---|---|---|
| `MAP_MASTERPLAN_TOPDOWN.png` | 4-Panel: Map, Plot-Grundriss, Stadtmitte, Mine Shaft | 6 Plots ringförmig um die Mitte, jeder mit eigener Straße; Seen/Teiche zwischen den Plots; Berge rundum. Mine-Panel ist eine **ältere Fassung mit Förderband** (verworfen laut `00` §13). |
| `FACTORY_MASTERPLAN_TOPDOWN.png` | Hallen-Grundriss | Büro oben links (in der Halle), Elevator oben links-mittig, Lager oben mittig, Schmelze rechts, Garage unten mittig, großes Glas-Rolltor unten mittig zur Straße. Kein Ladebereich markiert. Regale statt Silo im Lager, zwei Silos außen rechts. |
| `CENTRAL_AREA_REFERENCE.png` | Stadtmitte | Equipment (blau, links), Machine (orange, hinten), Vehicle (rot, rechts), Verkauf (grün, vorne direkt an der Straße mit Fahrzeug-Parkzone). Brunnenplatz in der Mitte, Wasserturm, Windrad, 2–3 Dekohäuser. |
| `MINE_SHAFT_REFERENCE.png` | Mine Shaft | Ein Raum, eine Ebene. Elevator-Käfig mittig auf Podest mit Treppe. Zwei Erzhaufen an gegenüberliegenden Wänden („Mining Platz 1/2“). Holzverbau, Lampen, Kisten, Fässer. Keine Schienen, kein Förderband. |

## Confirmed Core Rules

- 6 Plots pro Server, gleiche Größe, festes Layout, kein freies Bauen.
- Blechhütte $0, bleibt dauerhaft als Büro **innerhalb** der Halle, enthält Laptop und Bett (Spawn).
- Firmenname (Textfilter), Logo (Auswahl), Farbe (nur Akzent) bei der Ersteinrichtung.
- Tycoon: immer nur der nächste Haupt-Kaufbutton, Bauteil erscheint sofort, Kette datengetrieben.
- Reihenfolge: Büro → Elevator/frühe Infrastruktur → Lager → Garage → Schmelzer → weitere Automatisierung.
- 100 Minen, 50 Erze, je 2 Minen pro Erz, Coal (01–02) bis Diamond (99–100). Coal = Coal überall.
- Mine Shaft: ein kompakter Raum, Elevator mittig, 2 Mining-Slots, keine Schienen/Loren/Förderbänder.
- Erzadern unendlich, Wand wird nie zerstört.
- Pro Mining-Slot Worker ODER Drill. Plus 2 Transport-Slots, max. 4 Worker pro Mine.
- Worker früh, HireCost + Gehalt pro Minute, unbezahlt → pausiert.
- Drills nur an festen Slots, Inventar zuerst, keine Rare Drops.
- Rare Drops nur manuell, entweder Mengenmultiplikator (1–10×) oder 1 Erz aus bis zu 4 Stufen höher, nie beides. Rare Ore schaltet nichts frei.
- XP nur beim Verkauf, SellValue und MiningXP getrennt. Kein XP durch Trade.
- Ein Lager, 1.000 Startkapazität über alle Materialien, Upgrade im Laptop.
- Elevator hat begrenzte, upgradebare Materialkapazität. Elevator darf technisch teleportieren.
- Erstes Fahrzeug 1.000 Kapazität, Spieler fährt immer selbst, kein Auto-Verkauf, keine Kollision zwischen Spielerfahrzeugen.
- Conveyors ca. ab Level 35, nur feste Slots.
- Schmelzer wählt Rezept automatisch, Output wertvoller als Input, Rohverkauf bleibt sinnvoll.
- Drei getrennte Shops, kein Upgrade-Shop. Level schaltet frei, Geld kauft.
- Mining Level unten mittig, Level 100 = Prestige, Architektur bis 1000+.
- Offline max. 1 h, nur Material, respektiert alle Kapazitäten, Serverzeit maßgeblich.
- Serverautorität für alles Wirtschaftliche; Session Lock, DataVersion, Migration, Autosave.
- Keine Pets, keine Zusatzwährungen, keine Lootboxen, kein dynamischer Markt in V1.

## Contradictions Resolved by 00_READ_ME_FIRST

| Widerspruch | Ältere Quelle | Auflösung (Quelle) |
|---|---|---|
| Welt als „kleine Bergbaustadt“ mit Dekohäusern | `01` §10–11, `08` | Kompakte Service-Mitte, keine Stadt, nur wenige Dekogebäude (`00` §6, §11) |
| Shop-Name „Drill/Conveyor Shop“ | `01`, `08` | Heißt **Machine Shop** (`00` §11) |
| Erzwert verdoppelt sich je Stufe | `01` §16, `03` §12 | Kein `2^n`, kontrolliertes Wachstum (`00` §22, `11` §3) |
| Rare Drop „zusätzlich 1–10×“ | `03` §7 | Ergebnis ist **entweder** Menge 1–10× **oder** Rare Ore (`00` §21, `11` §18) |
| Mine-Panel in `MAP_MASTERPLAN` mit Förderband | Bild | Verworfen, `MINE_SHAFT_REFERENCE.png` gilt (`00` §13) |
| „Mining Platz 2 (z. B. Eisen)“ im Mine-Bild | Bild | Beschriftung ist nur Beispiel. Eine Mine = ein Erz (`03` §2, `00` §22) |
| Garage im Bild mit 4 geparkten Fahrzeugen | Bild | Keine festen Parkplätze, nur das aktive Fahrzeug spawnt (`01` §29, `07` §4) |
| Garagentor „leicht rechts“ | `04` §21, `19` §9 | Bild zeigt Tor unten mittig; räumliche Komposition folgt dem Bild (`00` §5) |
| Vertical Slice inkl. Worker/Storage | `12` §75 | Erster Slice ist kleiner (`00` §32, `16` Phase 2) |
| Laptop-Bereiche „Overview/Upgrades/Vehicles/Prestige“ | `01` §32 | Dashboard/Employees/Storage/Elevator/Production/Company (`09` §23, `20`) |
| Dateiverweise auf nicht vorhandene Dokumente | `01` §57, `06`, `08`, `09`, `10` | Siehe Hinweis unter „Documents Read“ |

## Remaining Open Blocking Questions

Keine. Phase 1 kann ohne Antworten starten.

## Remaining Open Non-Blocking Questions

Details mit Defaults in `QUESTIONS/OPEN_QUESTIONS.md`:

Beantwortet am 2026-10-04: Q-001 → D-002, Q-002 → D-003 (Startgeld $800, Elevator $200), Q-003 → D-004.

Beantwortet am 2026-10-04: Q-004 bis Q-012 → D-005 bis D-013.

Noch offen:

Beantwortet am 2026-10-04: Q-013 → D-016, Q-014 → D-015. Keine offenen Fragen.

## Proposed Technical Decisions (Veto möglich)

Diese Punkte sind reine Technik, keine Designregeln. Ich setze sie so um, außer Felix widerspricht:

1. **Mine-Instanzierung:** Nicht 100 Minen × 6 Spieler im Workspace. Jeder Plot bekommt einen eigenen, unsichtbar getrennten Mine-Shaft-Bereich unter der Map. Beim Elevator-Wechsel wird dieser Raum auf die gewählte Mine umkonfiguriert (Erzart, Felsfarbe, Slots, Worker/Drills). Produktion aller Minen läuft rein serverseitig als Daten weiter, auch wenn niemand im Raum ist.
2. **Speichern:** ProfileStore (loleris, MIT) für Session Lock, Autosave und Shutdown-Save. Wird als einzelne Datei ins Repo übernommen (`src/server/Packages`), keine zusätzliche Paketverwaltung nötig.
3. **Kartenmaßstab:** Plot-, Hallen- und Straßenmaße werden in Phase 1 als zentrale Layout-Config aus den Masterplänen abgeleitet (Straßen breit genug für spätere LKW). Werte sind als `TODO_LAYOUT` markiert und änderbar.
4. **UI:** Eigene schlanke Komponenten-Module in Luau (Button, Card, ProgressBar, Notification, Modal) ohne externes UI-Framework, zentrale `UITheme`-Config.
5. **Remotes:** Eine zentrale Registry (`Shared/Remotes`) erzeugt alle RemoteEvents/Functions serverseitig; Server prüft Typen, Besitz und Rate-Limit pro Remote.
6. **StreamingEnabled:** ab Phase 1 aktiv, damit Streaming-Probleme früh auffallen.

## Proposed First Build Phase

**Phase 1 – Project Skeleton** (`16` §4), ohne Gameplay-Content:

- Ordnerstruktur nach `15` §5
- Service-Bootstrap (Server) und Controller-Bootstrap (Client) mit definierter Startreihenfolge
- Zentrale Remote-Registry mit Validierungs-Helfern
- Data Schema v1 + DataService (Laden, Speichern, Session Lock, DataVersion, Default-Profil)
- Zentrale Configs und erste Definitionen mit `TODO_BALANCE`: alle 50 Erze mit stabilen IDs, Mine 01–100 abgeleitet, Starter Pickaxe, Starter Backpack, Baukette-Grundgerüst
- Hilfsmodule: Result-Codes, Number-Formatting
- Plot Ownership: 6 Plots, Zuweisung beim Join, Freigabe beim Leave, Besitzprüfung

Testbar in Studio danach: Join mit 1–2 Testspielern → jeder bekommt einen Plot, Daten werden geladen/gespeichert, Rejoin behält einen Testwert, kein Fehler im Output.

## Planned Files / Systems

```text
src/shared/
├── Config/         GameConfig, BalanceConfig (TODO_BALANCE), LayoutConfig (TODO_LAYOUT), UITheme
├── Definitions/    Ores, Mines, Pickaxes, Backpacks, BuildSteps, Logos
├── Types/          gemeinsame Luau-Typen (PlayerData, Results, Definitions)
├── Util/           NumberFormat, Result, Signal
└── Remotes         zentrale Remote-Namen und -Signaturen

src/server/
├── Bootstrap.server.luau
├── Packages/       ProfileStore
└── Services/
    ├── DataService       (Phase 1)
    ├── PlotService       (Phase 1)
    ├── RemoteService     (Phase 1)
    ├── EconomyService    (Phase 2)
    ├── BuildingService   (Phase 2)
    ├── CompanyService    (Phase 2: Name/Logo/Farbe, Textfilter)
    ├── ElevatorService   (Phase 2)
    ├── MiningService     (Phase 2)
    ├── InventoryService  (Phase 2)
    ├── SellingService    (Phase 2)
    ├── WorkerService, ProductionService, StorageService (Phase 3–4)
    └── VehicleService, TradingService, PrestigeService, OfflineService (später)

src/client/
├── Bootstrap.client.luau
├── Controllers/    HUD, Mining, Elevator, Tycoon, Company, Selling, Notification
└── UI/Components/  Button, Card, ProgressBar, Notification, Modal

assets/             Platzhalter-Modelle (Plot, Hütte, Elevator, Mine Shaft, Stadt)
ASSETS/ASSET_REGISTRY.md  (ab Phase 2, `19` §19)
```

## Feature-Matrix

| System | Quelle | Phase | Status |
|---|---|---|---|
| Plot-Zuweisung / Ownership | 04, 15 | 1 | TESTING_REQUIRED |
| Datenspeicherung / Session Lock | 14 | 1 | TESTING_REQUIRED |
| Tycoon-Baukette | 04 | 2 | USER_APPROVED |
| Blechhütte + Firmenidentität | 04, 09 | 2 | USER_APPROVED |
| Elevator + Mine-Auswahl | 04, 09, 12 | 2 | USER_APPROVED |
| Mine Shaft 01 | 00 §13, 03 | 2 | USER_APPROVED |
| Manuelles Mining | 03, 10 | 2 | USER_APPROVED |
| Backpack | 10 | 2 | USER_APPROVED |
| Verkauf am Tresen | 07 | 2 | USER_APPROVED |
| Cash, XP, Mining Level, HUD | 09, 11 | 2 | USER_APPROVED |
| Equipment-Shop | 10 | 3 | USER_APPROVED |
| Worker (Mining/Transport) + Laptop Employees | 05, 09 | 4 | USER_APPROVED |
| Storage + Laptop Storage | 06 | 4 | TESTING_REQUIRED (Lager ohne Laptop) |
| Elevator-Kapazität + Laptop Elevator | 05, 06 | 4 | NOT_STARTED |
| Machine-Shop + Drills | 05, 10 | 5 | NOT_STARTED |
| Garage, Vehicle-Shop, Fahrzeuge, Laden, Verkauf aus Fahrzeug | 07 | 6 | NOT_STARTED |
| Conveyors | 06, 10 | 7 | NOT_STARTED |
| Smelter | 06 | 8 | NOT_STARTED |
| Trading | 13 | 9 | NOT_STARTED |
| Offline-Produktion | 14 | 10 | NOT_STARTED |
| Prestige | 12 | 11 | NOT_STARTED |
| Rare Drops / Mining Luck | 03, 11 | nach Slice A (Q-005) | NOT_STARTED |
