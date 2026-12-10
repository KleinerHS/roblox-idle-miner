# Decision Log

## D-169 – Lastzüge: einfache Physik, Anhänger folgen rechnerisch (D-168 Schritt b)

**Source:** Felix, 2026-12-10 („fühlt sich schon viel besser an … beim Road Train sind die Anhänger leicht versetzt, außerdem rutscht der LKW gerne weg und bricht aus, wenn man zu schnell in eine Kurve fährt; er soll mehr am Boden kleben“)
**Ursachen:**
- Versatz: Die Königszapfen in den Anhänger-Vorlagen sitzen bis 0,75 Studs neben der Mitte, und die Kugelgelenke hatten Spiel.
- Ausbrechen: Die Zugmaschine fuhr noch mit A-Chassis (echte Reifenhaftung) und wurde von den schweren Anhängern geschoben.
**Decision:**
- Die Zugmaschine fährt mit der einfachen Physik; es gibt kein seitliches Rutschen.
- Anhänger sind Blöcke ohne Kollision. Der Client des Fahrers setzt sie jeden Schritt: Zapfen genau auf die Kupplung (auf der Mittellinie), Achse nachgezogen wie bei einem echten Anhänger, Höhe über einen Bodenfühler. Der Knickwinkel ist höchstens 75°.
- Geparkt ist alles verankert.
- Rückfall: `DrivingConfig.SimpleDrive = false`.
**Status:** TESTING_REQUIRED

## D-168 – Einfache eigene Fahrphysik statt A-Chassis (Schritt a: Autos und LKW)

**Source:** Felix, 2026-12-10 („Fahrphysik viel zu unclean und kompliziert … die Autos brauchen keine besonderen Kleinheiten, sie müssen nur gut funktionieren“; danach „eigenes, ok, ohne Tacho“)
**Decision:**
- Fertige Alternativen wurden geprüft und verworfen: StarryDrive kostet Geld und deckt keine Anhänger ab, MotorVehicle ist wieder echte Rad-Physik.
- Eigenes Skript: Jedes Fahrzeug ist ein unsichtbarer Kollisionsblock. 4 Bodenfühler halten die Höhe und neigen ihn mit der Fahrbahn. Gas, Bremse und Lenkung setzen direkt Geschwindigkeit und Richtung, gerechnet auf dem Client des Fahrers.
- Räder sind nur Optik. Keine Federung, keine Gänge, kein Tacho.
- Geparkt ist das Fahrzeug verankert; beim Aussteigen bleibt es sofort stehen.
- Umschalter `DrivingConfig.SimpleDrive` (false = A-Chassis wie bis 0.86.6).
- Lastzüge folgen in Schritt b. A-Chassis-Reste werden erst nach erfolgreichem Test entfernt (Schritt c).
- Fahrwerte (Accel 24, Brake 80, Coast 10, Lenkung 38°→13°) sind TODO_BALANCE.
**Status:** TESTING_REQUIRED

## D-167 – Lastzüge im LKW-Laden kaufbar

**Source:** Felix, 2026-12-10 („warum kann man die zwei anderen LKW im LKW-Shop nicht kaufen, wenn sie funktionieren; mach sie bitte rein“)
**Decision:** Tipper Road Train und Grain Road Train sind im LKW-Laden kaufbar (`Available = true`). Level und Preis bleiben wie bisher: 65 / $20 Mio. und 80 / $190 Mio. Damit ist die offene Freigabe aus PLANS/ROAD_TRAINS.md erledigt.
**Status:** TESTING_REQUIRED

## D-166 – Fahrer im Auto unsichtbar

**Source:** Felix, 2026-12-10 (Screenshot, Avatar ragt aus dem Hypercar: „das ist bei vielen Autos; am besten sieht man den Spieler einfach gar nicht, da man ja eh in alle Autos nicht reinschauen kann“)
**Decision:** Wer in einem Fahrzeug sitzt (Modell mit VehicleId: Autos, LKW, Lastzüge), ist für alle Spieler unsichtbar, samt Accessoires und Gesicht. Beim Aussteigen ist er sofort wieder sichtbar. Der offene Gabelstapler ist ausgenommen. Rein optisch auf jedem Client, keine Änderung am Charakter auf dem Server.
**Status:** TESTING_REQUIRED

## D-165 – Fix: Kopf der Bestenbüste über die Map gezogen

**Source:** Felix, 2026-12-10 (Screenshot: „der Kopf ist über die ganze Map gezogen“)
**Ursache:** Beim Bauen der Büste (D-153) wurden alle Teile sofort verankert. Das frisch erzeugte Avatar-Modell hat außerhalb des Workspace aber noch keine aufgelösten Gelenkpositionen. In Felix' Play-Sitzung stand der Kopf deshalb bei ca. (-3603, 71, -5338) statt über der Mitte. Seine Gesichtsoberfläche hängt am Hals des Oberkörpers und zog sich als langer Strich dorthin.
**Decision:** Verankert ist nur noch der Oberkörper. Kopf, Oberarme und Accessoires hängen an ihren Gelenken (Neck, Shoulder, AccessoryWeld) und sitzen dadurch automatisch richtig, auch beim Drehen.
**Status:** TESTING_REQUIRED

## D-164 – Gabelstapler etwas schneller

**Source:** Felix, 2026-12-10 („mach den Gabelstapler minimal schneller“)
**Decision:** Vorwärts 19 statt 16 Studs/s (+ ca. 20 %), rückwärts 10 statt 8. Beschleunigung und Lenkung unverändert.
**Status:** TESTING_REQUIRED

## D-163 – Gabelstapler: Hecklenkung, drehende Räder, Lenkrad

**Source:** Felix, 2026-12-10 („mach bitte, dass das hintere Rad einlenkt beim Lenken, und die Räder sollen sich auch drehen; außerdem steht das Lenkrad in einer komischen Position“)
**Decision:**
- Die Hinterräder lenken wie bei einem echten Stapler ein, bis 35°, gegenläufig zur Fahrtrichtung der Kurve (Hecklenkung). Beim Fahrer reagieren sie direkt auf die Lenkeingabe, auch im Stand.
- Alle vier Räder drehen sich passend zur Geschwindigkeit, auch rückwärts. Das Lenkrad dreht beim Lenken mit (bis ca. 220°).
- Das Lenkrad war nach vorne gekippt (Fläche zeigte weg vom Fahrer). Jetzt sitzt es senkrecht oben auf der Lenksäule und zeigt zum Fahrer.
- Technik: Die Räder und das Lenkrad hängen an Motor6D-Gelenken. Die Bewegung ist nur Anzeige auf jedem Client, die Fahrphysik bleibt unverändert.
**Status:** TESTING_REQUIRED

## D-162 – Fix: Gabelstapler nicht fahrbar, nur einer

**Source:** Felix, 2026-12-10 („es soll nur den einen Gabelstapler in der Halle geben, und wenn ich zum Gabelstapler laufe, wird nichts angezeigt, und F drücken bringt auch nichts“)
**Ursache:** D-161 hat nur Stapler erkannt, die der ForkliftBuilder beim Bauen markiert (Tag). Die Lagerhalle kommt aber aus dem von Hand angepassten Studio-Layout (ServerStorage.HallLayout). Dessen Stapler sind Kopien ohne Markierung und wurden nie fahrbar gemacht.
**Decision:** Fahrbar ist nur noch der eine Gabelstapler im Lagergebäude (BuildStepId build_storage), erkannt über den Namen „Forklift…“ und den Sitz, egal ob aus dem Layout oder dem Code-Bau. Der Deko-Stapler vor der Halle bleibt reine Deko (Felix 2026-12-10: „bleibt als Deko“, „der kann bleiben“). Der ForkliftBuilder markiert nichts mehr.
**Status:** TESTING_REQUIRED

## D-161 – Gabelstapler fahrbar

**Source:** Felix, 2026-12-09 („man soll den Gabelstapler fahren können, er soll nichts machen müssen, aber man soll ihn fahren können“)
**Decision:**
- Jeder Gabelstapler auf einem Plot (zwei in der Halle, der Deko-Stapler vor der Halle) ist fahrbar. Einsteigen mit F über „Drive · Forklift“ am Sitz, wie bei den Autos. Nur der Besitzer des Plots kann einsteigen.
- Fahren mit WASD bzw. Pfeiltasten: vorwärts bis 16 Studs/s, rückwärts 8. Gelenkt wird nur in Fahrt. Ohne Fahrer bremst er von selbst und bleibt stehen.
- Keine Spielfunktion (Gabeln heben nicht, kein Transport). Technik: einfache Physik mit unsichtbarer, reibungsfreier Bodenplatte und Constraints, kein A-Chassis. Er bleibt immer aufrecht. Die Bodenplatte stößt an Wände; die Aufbauten gehen durch.
**Status:** TESTING_REQUIRED

## D-160 – Lagerliste scrollbar

**Source:** Felix, 2026-12-09 („mach das Inventar vom Lager zum Runterscrollen, momentan zoomt man nur den Charakter raus“)
**Decision:** Die Materialliste im Lagerfenster ist eine Scroll-Liste. Sie wächst bis 330 Pixel Höhe, danach erscheint ein Scrollbalken. Mausrad bzw. Wischen über der Liste scrollt sie, statt die Kamera zu zoomen. Kapazitätsbalken und „Deposit“-Knopf bleiben immer sichtbar.
**Status:** TESTING_REQUIRED

## D-159 – Seen entfernt

**Source:** Felix, 2026-12-09 („See auf der Map entfernen“)
**Decision:** Die drei Seen in den Lücken zwischen den Plots (Winkel 0°, 120°, 240°) sind entfernt (`Environment.LakeAngles` leer). Die Flächen bleiben Wiese, Bäume dürfen dort wachsen. Der kleine Teich im Park in der Mitte bleibt.
**Status:** TESTING_REQUIRED

## D-158 – Stärkere Bremsen

**Source:** Felix, 2026-12-09 („alle Bremsen stärker machen“)
**Decision:** Alle Fahrzeuge bremsen doppelt so stark. Die BrakeForce jeder A-Chassis-Abstimmung ist verdoppelt (Autos 4.000–5.400, Lastzüge 24.000 kgf). Die Bremse baut sich schneller auf (BrakeAccel 0,1 → 0,3; Lastzüge bleiben bei 0,4). Die Anhängerräder der Lastzüge bremsen ebenfalls doppelt so stark. Handbremse und Motorbremse sind unverändert.
**Status:** TESTING_REQUIRED

## D-157 – Beladen auch während der Fahrt

**Source:** Felix, 2026-12-09 (zu D-156: „nein, er soll auch bei der Fahrt beladen, man soll nicht stehen bleiben müssen“)
**Decision:** Der Verladeturm lädt ohne Stillstand, sobald die Ladefläche im Feld unter dem Rüssel ist (Toleranz aus D-149). Die Geschwindigkeitsprüfung entfällt ganz; D-156 ist damit zurückgenommen. Die Anzeige vor dem Rüssel lautet „Drive under the chute“. Weiterhin gilt: nur mit Fahrer am Steuer.
**Status:** TESTING_REQUIRED

## D-156 – Fix: Verladeturm lädt beim Fahren

**Source:** Felix, 2026-12-09 („Beladeturm lädt auch, wenn man sich bewegt“)
**Ursache:** Mit D-149 galt ein Fahrzeug schon unter 4 Studs/s als stehend, bei einer Prüfung alle 0,2 s. Langsames Rollen durch das (größere) Ladefeld zählte damit als Stehen.
**Decision:** Stehend = unter 2 Studs/s (wie vor D-149), und das 0,3 s ohne Unterbrechung. Bewegt sich das Fahrzeug wieder, stoppt das Laden beim nächsten Takt (0,2 s). Größeres Ladefeld und schneller Rüssel aus D-149 bleiben.
**Status:** Ersetzt durch D-157 (Missverständnis: Felix wollte Laden während der Fahrt)

## D-155 – Elevator: viele kleine, bezahlbare Stufen

**Source:** Felix, 2026-12-09 („Fahrstuhl billiger machen, 130 Mio ist zu viel, und die Kapazität passt nicht zu dem Ertrag; lös es bitte mit mehr kleinen Upgrades, die man sich aber gut leisten kann“)
**Decision:**
- 29 statt 10 Kapazitätsstufen, ungefähr eine alle 3 Level (Orientierung, keine Level-Sperre seit D-111).
- Kapazität folgt der bisherigen Kurve, aber in kleinen Schritten (+8 bis +17 % je Stufe). Die letzte Stufe hat 2.400 statt 2.200 Erz pro Fahrt, damit auch die letzten Stufen spürbar mehr bringen.
- Preis je Stufe: ca. 0,3 Minuten Bruttoeinkommen am Anfang bis 3 Minuten am Ende, gemessen am Einkommen auf dem jeweiligen Level (Rechenmodell tools/balancing_20261109). Ergebnis: $90 → $32 Mio. statt $200 → $130 Mio.; alle Stufen zusammen ca. $105 Mio. statt ca. $163 Mio.
- Gekaufte Kapazität bleibt erhalten; als nächste Stufe gilt die erste mit mehr Kapazität.
**Status:** TESTING_REQUIRED (Werte TODO_BALANCE)

## D-154 – Nach „Spawn“ im Laden direkt im Auto

**Source:** Felix, 2026-12-06 („wenn man im Shop ein Auto spawnt, soll man direkt drinnen sitzen“)
**Decision:** Nach „Spawn“ im Autohaus oder LKW-Laden sitzt der Spieler direkt am Steuer, wie beim Ausparken in der Garage (erst nachdem das Fahrzeug beim Spieler geladen ist). Das Ladenfenster schließt sich dabei.
**Status:** TESTING_REQUIRED

## D-153 – „Best company in town“ über der Mitte

**Source:** Felix, 2026-12-06 („in der Mitte muss auch in der Luft der Kopf und die Schultern des besten Spielers fliegen, darunter steht dann der Name der Company … best company in town“)
**Decision:**
- Über der Map-Mitte schwebt eine große Büste (Kopf, Oberkörper, Oberarme, passende Accessoires) des besten Spielers auf diesem Server. Sie ist 9-fach groß, 72 Studs hoch, dreht sich langsam und wippt leicht. Darunter (50 Studs hoch) stehen der Firmenname und in Gold „Best company in town“.
- „Bester“ (Annahme, von Felix nicht festgelegt): höchste Prestige-Zahl, dann höchstes Mining-Level, dann meistes Geld. Es zählen nur Spieler mit eingerichteter Firma. Geprüft wird alle 10 s und beim Verlassen des Besten.
- Die Büste kommt vom aktuellen Avatar im Spiel. Ohne Spieler mit Firma bleibt der Platz leer.
**Status:** TESTING_REQUIRED

## D-152 – „SELL“ über der Mitte

**Source:** Felix, 2026-12-06 („außerdem muss über der Mitte auch noch mal zusätzlich ‚sell‘ stehen, damit man es vom Plot aus sieht; wenn man näher in die Mitte kommt, soll es verschwinden“)
**Decision:** Großes grünes „SELL ▼“ 110 Studs über der Map-Mitte (Verkaufskreis), gleiche Machart wie „YOUR PLOT“: lokal, durch Wände sichtbar, Mindestgröße aus der Ferne. Es erscheint erst nach dem Claim, ist in der Mine aus und verschwindet, sobald man waagerecht näher als 320 Studs an der Mitte ist (der Platz hat 280 Studs Radius).
**Status:** TESTING_REQUIRED

## D-151 – „YOUR PLOT“ über dem eigenen Plot

**Source:** Felix, 2026-12-06 („über seinem eigenen Plot muss auch ganz groß ‚your plot‘ stehen, damit man es immer wieder findet“)
**Decision:** Nach dem Claim schwebt 34 Studs über den Hallenwänden ein großes goldenes „YOUR PLOT“ mit Pfeil ▼. Nur der Besitzer sieht es (clientseitig), auch durch Wände und aus jeder Entfernung; aus der Ferne bleibt es durch eine Mindestgröße lesbar. In der Mine ist es ausgeblendet.
**Status:** TESTING_REQUIRED

## D-150 – Schmelzer später in den Aufgaben

**Source:** Felix, 2026-12-06 („der Smelter soll erst etwas später in den Aufgaben kommen“)
**Decision:** Zwischen „erster Drill“ und „Schmelzer“ kommen fünf Aufgaben: Mine 04 freischalten → Copper Prospector (Rucksack) → Gold-Spitzhacke → 8 Miner → Bronze Drill Pack (Rucksack). Danach kommt der Schmelzer (Level 10), dann wie bisher die nächste Mine. Belohnungen (Vorschlag, TODO_BALANCE): $150 / $200 / $400 / $400 / $500. Wer etwas davon schon besitzt, bekommt die Aufgabe sofort als erledigt.
**Status:** TESTING_REQUIRED

## D-149 – Größerer Ladebereich, schnellerer Rüssel

**Source:** Felix, 2026-12-06 („mach den Bereich, in dem automatisch beladen wird, auch größer, und der Rüssel soll schneller reagieren, wenn man drunter fährt“)
**Decision:**
- Ladeflächenmitte darf längs ±6 und quer ±5 Studs vom Rüssel abweichen (vorher 2,5 / 2). Das leuchtende Ladefeld ist entsprechend 24 × 18 Studs groß (vorher 14 × 14).
- Beladung prüft alle 0,2 s (vorher 0,5 s). Ein Fahrzeug gilt unter 4 Studs/s als stehend (vorher 2). Der Rüssel fährt in 0,35 s aus und ein (vorher 0,8 s). Die Laderate pro Sekunde bleibt gleich.
**Status:** TESTING_REQUIRED

## D-148 – Verladestelle deutlicher

**Source:** Felix, 2026-12-06 („wir müssen es deutlicher machen, wo man das Auto beladen kann“)
**Decision:**
- Das Ladefeld unter dem Rüssel hat einen breiten, leuchtenden Rahmen und eine leicht leuchtende Bodenfläche. Gelb = frei; sonst die Zustandsfarbe der Statuslampe (gelb ausrichten, grün lädt, blau voll, orange Lager leer). Bodenschrift „LOAD HERE“.
- Über der Seitenöffnung der Halle (Einfahrt der Verladestraße) schwebt „Vehicle loading · Drive in here ▼“, sichtbar bis 260 Studs.
- Die Anzeige vor dem Rüssel sagt ohne Fahrzeug „Drive under the chute & stop“.
- Wer im eigenen Fahrzeug mit freier Ladefläche sitzt (oben, Garage gebaut), bekommt statt des Aufgabenziels die Punktspur und den Pfeil: von außen erst zur Einfahrt, in der Halle zum Ladefeld. Volle Fahrzeuge und Aussteigen → wieder das normale Aufgabenziel.
**Status:** TESTING_REQUIRED

## D-147 – Aufgabenbalken, Lager früher, Miner früh

**Source:** Felix, 2026-12-05 („wir müssen den Spielern einen Aufgabenbalken geben, damit sie erst mal verstehen, was sie brauchen und wie viel Geld sie farmen müssen … oben in die Mitte … von Anfang an erklären, wo man hin muss und was als Nächstes kommt, z. B. farme … Geld um … upzugraden; außerdem muss man sehr früh Miner kaufen können“; auf Rückfrage: „1. ja 2. ja, ein wenig Geld 3. ja“)
**Decision:**
- Balken oben in der Mitte mit genau einer Aufgabe, Fortschritt und Belohnung. Feste Reihenfolge (`Definitions/Quests`): Grundstück → Büro → Firma → Elevator → in die Mine → 20 Erz → verkaufen → Lager → 1. Miner → Copper-Hacke → 2. Miner → Leather Satchel → Wände → 4 Miner → Dach → Mine 03 → Iron-Hacke → 6 Miner → Garage → erster Drill → Schmelzer; danach immer die nächste Mine.
- Fehlt Geld oder Level: „Farm $X for the …“ bzw. „Reach Mining Level X for the …“ mit Fortschritt; das Ziel ist dann die Mine bzw. bei vollem Rucksack (ab 80 %) der Verkaufskreis. Sind alle Miner-Plätze belegt, führt die Miner-Aufgabe zur nächsten Mine.
- Wegweiser: leuchtende Punktspur am Boden vom Spieler zum Ziel und ein wippender Pfeil über dem Ziel. In der Mine führt er erst zum Aufzug, wenn das Ziel oben liegt.
- Belohnung je Aufgabe einmal (kleine Beträge, Vorschlag TODO_BALANCE in `BalanceConfig.Quests.Rewards`), Meldung „Task complete! +$X“. Bestehende Profile: was beim ersten Laden schon erfüllt ist, gilt ohne Auszahlung als belohnt.
- Lager direkt nach dem Elevator: $150 ab Level 1 (vorher $250, Level 3, nach dem Dach). Reihenfolge: Büro → Elevator → Lager → Wände → Dach → Garage → Schmelzer. Miner (brauchen das Lager) sind damit nach rund $410 Gesamtausgaben möglich.
- Minen-Anzeige und Meldungen rücken unter den Balken.
- Nachtrag (Felix 2026-12-05: „jo passt“): Belohnungsbeträge bestätigt, Balken ohne Einklappen.
**Affected systems:** Quests (neu), QuestService (neu), QuestController (neu), BuildSteps, SellingService (`Sold`), BalanceConfig, Types, Strings, ElevatorController, NotificationController

## D-146 – Keine „Slow down“-Meldung beim schnellen Klicken

**Source:** Felix, 2026-12-03 („man soll einfach 1000-mal drücken können, ich finde das sehr unclean, oder man muss es auf jeden Fall so einstellen, dass man es nur durch einen Hack auslösen kann“)
**Decision:** Jede Remote-Grenze erlaubt mindestens 20 Aufrufe pro Sekunde und Spieler (mehr schafft kein Mensch dauerhaft); strengere Werte in `Remotes` werden zentral im RemoteService angehoben. Wird die Grenze doch erreicht (Skript), wird der Aufruf still verworfen: `RATE_LIMITED` hat keinen Text mehr, Meldungen ohne Text zeigt der NotificationController nicht. Spielsperren (Teleporter 3 s, laufende Aufzugfahrt) bleiben und sind ebenfalls stumm.
**Affected systems:** RemoteService, NotificationController, Strings, Remotes (Kommentar)

## D-145 – Alle eigenen Hacken im Inventar zum Wechseln

**Source:** Felix, 2026-12-03 („man muss, wenn man die Pickaxes gekauft hat, einmal die Standard-Hacke und alle Hacken, die man mit Robux gekauft hat, im Inventar haben, damit man wechseln kann, wann man will“)
**Decision:**
- In der Werkzeugleiste liegen die normale Spitzhacke („Pickaxe“: die ausgerüstete normale, sonst die beste gekaufte) und jede besessene Robux-Hacke als eigenes Werkzeug, benannt wie der Gegenstand („Huckleberry's Pickaxe“, „Drill Pickaxe“).
- Nimmt der Spieler eine Hacke in die Hand, rüstet der Server sie aus (nur eigene Hacken); Schlagkraft, Tempo und Glück gelten sofort.
- Spitzhacken werden am Attribut `PickaxeId` erkannt, nicht mehr am Namen. Auto Clicker nimmt die ausgerüstete Hacke.
**Affected systems:** MiningService, ToolBuilder, MiningController

## D-144 – Belohnungsbalken zählt echte Robux-Käufe

**Source:** Felix, 2026-12-03 („jo weiter“ nach D-143; Schritt „Robux-Ausgaben für den Balken zählen“)
**Decision:**
- Gezählt wird serverseitig in `Stats.RobuxSpent` (bleibt bei Prestige): Geldpakete mit dem tatsächlich bezahlten Betrag (`CurrencySpent`) beim Gutschreiben, Gamepässe einmal mit ihrem Preis aus `RobuxProducts`, sobald Roblox den Besitz bestätigt (auch Pässe, die schon vorher gekauft wurden). TestRobux zählt nie; in Studio zählt nur mit UseMockData.
- Erreichte Stufen werden automatisch vergeben (kein Abholknopf), mit Meldung „Reward unlocked: …“. Jede Stufe genau einmal (`Stats.SpendClaimed`).
- Geschenkter Drill MK14 trägt `Gift = true` und kommt nach Prestige wieder (KeepOnPrestige).
- Der Balken zeigt den echten Stand, „COMING SOON“ entfällt.
- Geldpakete bleiben bei Roblox aus dem Verkauf, bis Felix ausdrücklich zustimmt.
- Nachtrag (Felix 2026-12-03: „Geldpakete in den Verkauf schalten“): alle fünf Developer Products über Open Cloud in den Verkauf geschaltet (50/100/450/600/890 Robux).
**Affected systems:** RobuxSpendService (neu), RobuxService, DataService (`IsMock`), PrestigeService, Types, RobuxShopController, RobuxShopView, Strings

## D-143 – Geldpakete (Developer Products) kaufbar; Anhänger-Teile ersetzt

**Source:** Felix, 2026-12-03 („mach die sachen: Träger ersetzen, Flaggen löschen; Geldpakete: Kaufabwicklung bauen“)
**Decision:**
- Die fünf Geldpakete aus D-140/D-141 sind im Robux-Stand kaufbar, beliebig oft. Der Kauf läuft über ProcessReceipt im RobuxService: Geld und Kauf-ID werden zusammen ins Profil geschrieben (`Stats.Receipts`, die letzten 100, bleiben bei Prestige). Erst wenn der gespeicherte Stand die Kauf-ID enthält, meldet der Server Roblox „PurchaseGranted“. Jede Kauf-ID zählt nur einmal. Spieler nicht da oder Spielstand nicht geladen: Roblox versucht es später erneut.
- Meldung nach dem Kauf: „+$Betrag – thank you!“.
- Verkauf der Developer Products bei Roblox bleibt aus, bis Felix getestet hat.
- Studio: An den Anhängern von Roadtrain und Hauler wurden 7 schwarze Träger mit nicht mehr verfügbarer 3D-Form durch einfache schwarze Balken gleicher Größe ersetzt („FrameRail“), die 2 unsichtbaren roten Flaggen entfernt. Sicherung in `assets/VehicleBodies.rbxm`.
**Affected systems:** RobuxService, DataService (`SaveAndWait`), RobuxProducts, Types, RobuxShopView, Strings, VehicleBodies (Studio)

## D-142 – Wirkung der Robux-Gegenstände

**Source:** Felix, 2026-12-03 („Hypercar muss das schnellste Auto im Spiel sein, einfach und schnell fahren; Huckleberry's Hacke sehr hoher Glückswert und so gut wie die beste, die man kaufen kann; Drill-Hacke deutlich mehr abbauen als die beste; Black Hole Backpack unendlich Lagerplatz, mit Unendlichkeitszeichen; Futonen Drill deutlich mehr abbauen als die, die man kaufen kann“)
**Decision:**
- Gamepass-IDs eingetragen. Wer den Pass besitzt, bekommt den Gegenstand automatisch (neuer Kauf, Beitritt, nach Prestige wieder; RobuxItemService). Hacken und Rucksack werden beim ersten Mal ausgerüstet und erscheinen danach im Ausrüstungsladen zum Wechseln, nie für Spielgeld.
- Huckleberry's Pickaxe: Kraft und Tempo wie die beste kaufbare Hacke, alle Rare-Drop- und Sonderfund-Chancen ×5 (zusätzlich zu Mining Luck). Vorschlag, TODO_BALANCE.
- Drill Pickaxe: doppelte Kraft der besten kaufbaren Hacke, gleiches Tempo (= doppelte Menge). Vorschlag, TODO_BALANCE.
- Black Hole Backpack: Kapazität 10^15 (wird praktisch nie voll), Anzeige „∞“ im Rucksack-Feld und im Laden.
- Futonen Drill: doppelte Produktion und doppelter Puffer des besten kaufbaren Drills (MK30), eigenes Modell, genau einer, nach Prestige wieder. Vorschlag, TODO_BALANCE.
- Hypercar: Abstimmung in Studio (Tunes/vehicle_hypercar) auf höchste Drehzahl, mehr Leistung, längere Übersetzung, leichter; Traktionskontrolle bleibt an. Anzeige 95.
- Verkauf der fünf Pässe bei Roblox bleibt aus, bis Felix getestet hat.
- Nachtrag (Felix 2026-12-03: „ja bitte“): alle fünf Pässe über Open Cloud in den Verkauf geschaltet (Preise wie D-141). Alle acht Gamepässe sind jetzt im Verkauf.
**Affected systems:** RobuxItemService (neu), RobuxProducts, Pickaxes, Backpacks, Drills, Vehicles, RareDropLogic, MiningService, ShopService, PrestigeService, ShopController, BackpackHudController, DrillSlotController, DrillModelBuilder, A-Chassis-Tune (Studio)

## D-141 – Gamepässe und Developer Products bei Roblox angelegt

**Source:** Felix, 2026-12-02 („kannst du mir die erstellen“; Upload-Ordner `assets/store_icons` freigegeben)
**Decision:** Über Open Cloud im Spiel 10769351377 angelegt, mit einfachen Namens-Icons aus `assets/store_icons`. Im Verkauf nur die drei fertigen Pässe: Auto Sell 2107577331 (150), Auto Clicker 2105465759 (50), Teleporter 2107679336 (100). Nicht im Verkauf, bis die Wirkung gebaut ist: Hypercar 2105957730 (180), Huckleberry's Pickaxe 2104421784 (140), Drill Pickaxe 2108561154 (500), Black Hole Backpack 2107487322 (500), Futonen Drill 2108861049 (600); Developer Products $10.000 3738694273 (50), $100.000 3738694350 (100), $1.000.000 3738694365 (450), $10.000.000 3738694375 (600), $100.000.000 3738694392 (890).
**Affected systems:** RobuxProducts

## D-140 – Preise im Robux-Shop

**Source:** Felix, 2026-12-01
**Decision:** Hypercar 180, Huckleberry's Pickaxe 140, Drill Pickaxe 500, Black Hole Backpack 500 Robux. Geld: $10.000 = 50, $100.000 = 100, $1.000.000 = 450, neu $100.000.000 = 890 Robux. Nachtrag Felix, 2026-12-01: $10.000.000 = 600, Futonen Drill = 600; $100.000.000 bleibt als Extra-Paket, Preisabstand ist so gewollt. Nur Anzeige, noch keine Käufe.
**Affected systems:** RobuxProducts, RobuxShopView, RobuxIcon

## D-139 – Teleporter für 100 Robux

**Source:** Felix, 2026-12-01 („Teleporter soll 100 RB kosten und gibt dem Spieler ein Teleport-Item ins Inventar, das er dauerhaft behält; das Item öffnet ein kleines Menü, mit dem man sich zu allen Läden und wieder in die Base teleportieren kann“)
**Decision:** Gamepass wie D-137/D-138, `GamePassId` 0 bis zur Anlage durch Felix. Wer ihn besitzt, hat immer das Werkzeug „Teleporter“ (Handgerät mit Portalring, nicht ablegbar, kommt nach Respawn wieder). Klick damit öffnet das Menü: MY BASE, Pickaxes & Backpacks, Drills & Machines, Cars, Trucks, Robux Shop. Ankunft vor der Ladenfront bzw. am Spawnpunkt des eigenen Grundstücks. Geht auch aus der Mine heraus, nicht im Fahrzeug, nicht während eines Handels, nicht während der Aufzugfahrt, alle 3 Sekunden. Der Server prüft alles.
**Affected systems:** TeleporterService, TeleporterController, TeleporterTool, TeleportTargets (neu), ElevatorService (`TeleportToSurface`), RobuxService (`PassOwned`), MiningController, Remotes, Result, Strings

## D-138 – Auto Clicker für 50 Robux

**Source:** Felix, 2026-12-01 („Auto Clicker kostet 50 RB und soll automatisch in der Mine an den Mining-Slots abbauen, bis man wieder weggeht“)
**Decision:** Gamepass wie Auto Sell (D-137), `GamePassId` 0 bis zur Anlage durch Felix. Steht der Spieler still an einem eigenen Mining-Slot, nimmt er die Spitzhacke in die Hand und schlägt von selbst weiter, bis er weggeht. Tempo, Menge, Rare Drops und Serverprüfung wie beim Klicken. Bei vollem Rucksack pausiert er still. ON/OFF im Robux-Menü (gespeichert, ohne neue DataVersion).
**Affected systems:** MiningController, RobuxService, RobuxShopController, RobuxProducts, Remotes (`RobuxToggle` ersetzt `RobuxSetAutoSell`), Types

## D-137 – Auto Sell für 150 Robux

**Source:** Felix, 2026-12-01 („Auto Sell soll 150 RB kosten, und richte auch alles ein, dass die Erze aus dem Inventar direkt verkauft werden“)
**Decision:**
- Gamepass (einmal kaufen, für immer, bleibt bei Prestige). Besitz prüft nur Roblox/der Server, nichts davon liegt im Spielstand. `GamePassId` ist 0, bis Felix den Pass im Creator Dashboard angelegt hat; so lange ist der Kauf gesperrt.
- Wirkung: jede Sekunde wird der ganze Rucksack verkauft, überall auf der Map, mit denselben Werten, XP und Prestige-Bonus wie im Verkaufskreis. Bruchteile von Dollars gehen nicht verloren. Verkaufsmeldung gebündelt alle 5 Sekunden. Fahrzeugladung und Lager sind nicht betroffen.
- Nach dem Kauf schaltet der Knopf ON/OFF (gespeichert, ohne neue DataVersion). Während eines Handels pausiert Auto Sell.
- Folge: Bei ON wird auch verkauft, was man aus dem Lager in den Rucksack nimmt, ebenso Sonderfunde.
**Affected systems:** RobuxService (neu), SellingService, RobuxProducts, RobuxShopView, RobuxShopController, Remotes, Strings, Types

## D-136 – Belohnungsbalken im Robux-Menü (nur Oberfläche)

**Source:** Felix, 2026-12-01 („ich würde oben einen Balken machen, der sich auflädt, umso mehr man ausgibt, und voll aufgeladen kriegt man ein gratis Geschenk, schau bitte vorher nach, ob man das darf“ – „also für das erste Geschenk muss man 20 RB ausgeben und das Geschenk sind 80000 Geld“)
**Regelprüfung (2026-12-01):** In den Community Standards, den Monetization- und den Paid-Random-Items-Richtlinien kein Verbot und keine ausdrückliche Erlaubnis gefunden. Terms of Use waren nicht lesbar, Commerce-/Werberegeln und Verbraucherrecht nicht geprüft.
**Decision:** Balken oben im Menü. Erste Stufe: 20 Robux → $80,000, weitere Stufen folgen (`RobuxProducts.SpendRewards`). Auflagen: kein Zufall, Belohnung vorher sichtbar, nicht „free“, kein Countdown oder Druck, Stand läuft nie ab, nur Käufe in diesem Spiel zählen und nur serverseitig. Bis es Käufe gibt: Stand 0, „COMING SOON“.
**Nachtrag (Felix 2026-12-01: „das zweite sind 120 RB für ein Bohrer Lvl 14“, Version 0.76.1):** Zweite Stufe 120 Robux → Drill MK14 (`drill_mk14`, 1 Stück). Alle Stufen stehen als Geschenke auf dem Balken. Annahme: insgesamt ausgegebene Robux (nach den ersten 20 also noch 100).
**Nachtrag (Felix 2026-12-01: „ja bleibt erhalten“, Version 0.76.2):** Der geschenkte Drill MK14 bleibt beim Prestige erhalten, anders als normale Drills. In den Daten markiert (`KeepOnPrestige`), die Umsetzung folgt mit der Vergabe.
**Nachtrag (Felix 2026-12-01: „3. 280 RB für 500000“, Version 0.76.3):** Dritte Stufe 280 Robux → $500,000 Spielgeld.
**Affected systems:** RobuxProducts, RobuxShopView, RobuxIcon, Strings

## D-135 – Modernere Symbole für Auto Sell, Auto Clicker und Teleporter

**Source:** Felix, 2026-12-01 („wir brauchen bessere und modernere Icons für Auto Sell, Auto Clicker, Teleporter“)
**Decision:** Neue Symbole aus Bauteilen, frontal gezeigt: Auto Sell = Münze mit Dollarzeichen und zwei grünen Kreispfeilen; Auto Clicker = Mauszeiger auf Klickring mit zwei blauen Kreispfeilen; Teleporter = leuchtendes Portal mit Wirbel. Der Teleporter ist auch das Symbol des Sprungknopfs HELPERS.
**Affected systems:** RobuxIcon

## D-134 – Black Hole Backpack mit Felix' Modell

**Source:** Felix, 2026-12-01 (BlackHoleBackpack.rbxm, auf die Frage nach einem Modell für den Black Hole Backpack)
**Decision:** Das Modell liegt unter `assets/` und kommt per Rojo nach `ReplicatedStorage`. Die GEAR-Karte zeigt es mit drehender Scheibe, der Rucksack kann am Rücken getragen werden (`BackpackVisualService.Attach`). Das Modell enthält zwei Skripte (Orbit, OrbitClient), die nur die Scheibe drehen. Weiter „COMING SOON“.
**Affected systems:** assets, default.project.json, RobuxProducts, RobuxIcon, BackpackVisualService

## D-133 – Felix' Modelle im Robux-Menü, Drill Pickaxe neu

**Source:** Felix, 2026-12-01 („hier sind ein paar Sachen, die wir so in den Robux-Shop packen, Drill Pickaxe ist neu und machen wir auch so rein“, mit DrillPickaxe.rbxm, HuckelberrysPickaxe.rbxm, FutonenDrill.rbxm)
**Decision:** Die drei Modelle liegen unter `assets/` und werden per Rojo nach `ReplicatedStorage` übertragen. Die GEAR-Karten „Huckelberrys Pickaxe“, „Drill Pickaxe“ (neu, `robux_pickaxe_drill`) und „Futonen Drill“ zeigen sie als 3D-Bild; der Werkzeugbau kann beide Hacken aus derselben Vorlage bauen. Weiter „COMING SOON“, keine Käufe.
**Nachtrag (Felix 2026-12-01: „1. englisch, 2. ja ganz am Ende“, Version 0.75.1):** Im Shop steht die englische Schreibweise „Huckleberry's Pickaxe“ (IDs und Dateinamen bleiben). Preise und Werte aller Robux-Angebote werden ganz am Ende festgelegt.
**Affected systems:** assets, default.project.json, RobuxProducts, RobuxIcon, PickaxeModels

## D-132 – Hypercar nur noch für Robux, Auto Clicker im Angebot

**Source:** Felix, 2026-11-30 („als erstes Spezialauto nehmen wir das Hypercar, das gibt es dann nur noch für Robux; außerdem würde ich einen Autoclicker in den Shop einfügen“; zur Gestaltung D-131: „das sieht schon viel besser aus“)
**Decision:**
- `vehicle_hypercar` ist `RobuxOnly`: nicht mehr im Autohaus-Katalog, nicht mehr ausgestellt, der Server lehnt den Kauf für Spielgeld ab. Wer es schon besitzt, behält es und sieht die Karte weiter für SPAWN.
- Robux-Menü: „Hypercar“ ersetzt „Special Car 1“ (echtes Modell als Bild), „Auto Clicker“ neu unter HELPERS. Weiterhin ohne Preis und Kauf.
- Nachtrag (Felix 2026-12-01: „beim Hypercar mach im Shop bitte auch noch ein echtes Bild vom Auto rein“, Version 0.75.3): echtes Modell auch in der Studio-Vorschau, schräg von vorne und formatfüllend.
**Affected systems:** Vehicles, ShopService, ShopController, RobuxProducts, RobuxIcon

## D-131 – Robux-Menü bunt und verspielt

**Source:** Felix, 2026-11-30 (Beispielbild eines bunten Spiel-Shops: „das sieht sehr schlicht und trocken aus, hier ist ein Beispielbild, es soll nicht genau so sein, aber so ähnlich“)
**Decision:** Eigene Gestaltung in dieser Art, nichts aus dem Beispiel übernommen: Türkisfarbenes Fenster mit dicken Umrissen, überstehender Titel mit Münzsymbol, überstehendes rotes X, Sprungknöpfe links, gestreifte Tafel je Kategorie, große Karten mit Verlauf, Schein, wippenden 3D-Symbolen, Schildchen und goldenem Band „COMING SOON“. Weiter eine Seite zum Scrollen, keine Käufe.
**Affected systems:** RobuxShopView, RobuxProducts

## D-130 – UI-Vorschau in Studio (Robux-Menü)

**Source:** Felix, 2026-11-30 („wo kann ich mir denn die UIs direkt anschauen, ohne einen Spieltest zu starten“ – „nur Robux-Shop“)
**Decision:** Plugin-Knopf „Robux UI“ in der Leiste „Idle Miner“ blendet das Robux-Menü im Bearbeitungsmodus ein und aus (CoreGui, wird nicht gespeichert). Das Aussehen liegt dafür in `UI/RobuxShopView`, Spiel und Plugin nutzen dieselbe Datei.
**Affected systems:** plugin/EditPreview, RobuxShopView (neu), RobuxShopController

## D-129 – Robux-Menü (nur Oberfläche)

**Source:** Felix, 2026-11-30 („ins Angebot nehmen wir erst mal auf: 1. Auto Sell, 2. Teleporter, 3. 3 Stk. Spezialautos, 4. Huckelberrys Hacke, 5. Blackhole Backpack, 6. Geld von 10.000–10.000.000, 7. Futonen Drill … mach schon mal das Menü dafür fertig, Funktionen und Preise machen wir dann, das Menü soll sehr kinderfreundlich und clean aussehen“)
**Decision:** Menü am Robux-Stand (Prompt „Shop“) mit vier Reitern HELPERS, CARS, GEAR, MONEY und Karten mit 3D-Symbol. Alles „COMING SOON“, keine Preise, keine Käufe. Daten in `Definitions/RobuxProducts`.
**Nachtrag (Felix 2026-11-30: „der Shop soll eine Seite sein, in der man einfach runterscrollen kann“, Version 0.72.1):** Reiter entfernt, eine scrollbare Seite mit farbiger Überschrift je Kategorie.
**Annahmen (offen):** „Futonen Drill“ = Photon Drill; Autos vorerst „Special Car 1–3“; Geldstufen $10,000 / $100,000 / $1,000,000 / $10,000,000 (Zwischenstufen TODO_BALANCE).
**Affected systems:** RobuxProducts, RobuxShopController, RobuxIcon (neu), RobuxStandBuilder, Strings, Bootstrap (Client)

## D-128 – Robux-Stand (erster Wurf, nur Optik)

**Source:** Felix, 2026-11-30 (Screenshot mit blau markiertem Feld: „ich will so einen kleinen Straßenstand in dem blau markierten Feld … kein geschlossenes Haus … bau das erst mal, dann verbessern wir es“)
**Decision:** Offener Marktstand am großen Parkplatz anstelle von Holzhütte 2: Plattform, vier Pfosten, gestreiftes Stoffdach, Tresen mit Auslage, offenes Regal, Verkäufer, Schild „ROBUX SHOP“. Kein Robux-Logo, eigener Edelstein (D-026). Noch keine Produkte, Käufe oder Prompt; die Produkte sind nicht festgelegt (docs/10 §51).
**Nachtrag (Felix 2026-11-30: „Angebot kommt später, mach am Shop bitte die ganzen grünen Gems weg, da soll nix ausstehen zum Verkauf“, Version 0.71.1):** Alle Edelsteine (auch der auf dem Schild), die Auslage-Kisten und die Schachteln im Regal sind entfernt. Kasse und leeres Regal bleiben.
**Affected systems:** RobuxStandBuilder (neu), CenterBuilder, EnvironmentBuilder, LayoutConfig

## D-127 – Windrad neben dem Autohaus entfernt

**Source:** Felix, 2026-11-30 (Screenshot: „lösch das Windrad neben dem Autohaus“)
**Decision:** Das Windrad (18 Teile) wird nicht mehr gebaut. Seine Freifläche in LayoutConfig bleibt belegt, damit sich Bäume, Felsen und Zaun nicht verschieben.
**Nachtrag (Felix 2026-11-30: „ja“, Version 0.70.7):** Die Zaunlücke am früheren Windrad ist geschlossen (2 Pfosten, 4 Latten). Nur der Zaun ignoriert die Freifläche, Deko bleibt draußen.
**Affected systems:** EnvironmentBuilder, CenterBuilder, LayoutConfig (nur Kommentar)

## D-126 – Drills auf den Showroom-Drehtellern um 180° gedreht

**Source:** Felix, 2026-11-29 (Screenshot Drill-Shop: „die zwei Drehteller müssen um 180 Grad gedreht werden“)
**Decision:** Die beiden Deko-Drills auf den runden Podesten vorne im Drill-Shop (MK5 und MK12) stehen jetzt um 180° gedreht. Podeste und Namensschilder bleiben, wo sie sind.
**Korrektur (Felix 2026-11-30: „du hast nur die Drills gedreht, nicht die Drehteller“, Version 0.70.5):** Der ganze Drehteller samt Drill und Namensschild ist um 180° gegenüber dem Ursprung gedreht; die Schilder zeigen in den Laden.
**Affected systems:** MachineShopBuilder

## D-125 – Runde Kaufknöpfe am Boden

**Source:** Felix, 2026-11-29 („die Kaufknöpfe auf dem Boden auf der ganzen Welt sollen rund sein“)
**Decision:** Alle Bodenknöpfe (Claim-Knopf am Grundstück, Bau-, Upgrade- und Deko-Knöpfe in der Halle) sind jetzt runde Scheiben (Zylinder, Durchmesser = bisherige Kantenlänge 10 bzw. 7 Studs). Farben, Schild und Funktion unverändert.
**Affected systems:** PlotService, BuildingService

## D-124 – Drill-Manager als richtiges Terminal

**Source:** Felix, 2026-11-29 (Screenshot Mine Shaft: „der Drill-Manager soll auch schöner werden und es soll deutlich sein, dass man damit die Drills managt“)
**Decision:** Der schwarze Pfosten mit gelber Kappe an jedem Mining-Slot ist ersetzt durch ein Bedienpult: Fuß mit gelber Kante, dunkle Säule mit gelbem Band, schräges Pult mit drei Leuchtknöpfen, Bildschirm „DRILL MANAGER“ (Zahnrad, „Place · Upgrade / Remove drills“, „MINING SLOT n“), grüne Statuslampe, darüber schwebende Schrift „Drill Manager“. Prompt jetzt „Manage Drills“ / „Drill Manager · Slot n“. Steht an der Stelle des alten Pfostens und schaut zur Raummitte. Funktion unverändert.
**Affected systems:** MineShaftBuilder

## D-123 – Laptop „Employees“: neuer Minen-Wähler

**Source:** Felix, 2026-11-29 („am Laptop kann man bei den Workern nur bis zur 12. Mine auswählen, der Rest hackt ab; denk dir etwas Modernes, Einfaches und Cleanes aus“)
**Decision:** Statt einer festen Reiter-Reihe (lief ab Mine 12 aus dem Fenster) gibt es oben eine Wähler-Leiste: ‹ / › zum Blättern, Erz-Icon, „MINE 20“, Erzname und „20 / 40“. Darunter eine waagerecht scrollbare Leiste mit runden Nummern-Chips für alle erreichbaren Minen; die gewählte Mine ist blau und wird automatisch in die Mitte gescrollt.
**Affected systems:** LaptopController (Employees)

## D-122 – Handel Rucksack ↔ Rucksack, kinderfreundliches Handelsfenster

**Source:** Felix, 2026-11-29 („beim Traden soll man Items aus dem Backpack in das Backpack vom anderen transferieren können, nicht vom Lager ins Lager; man kann nur so viel traden, wie ins andere Backpack passt; außerdem finde ich das Menü etwas schlecht, mach es mehr kinderfreundlich“)
**Decision:**
- Gehandelt werden Erze/Barren aus dem **Rucksack**, sie landen im Rucksack des anderen. Das Firmenlager ist nicht mehr beteiligt. Drills sind nicht mehr handelbar (sie liegen nicht im Rucksack).
- Obergrenze: freier Platz im Rucksack des Empfängers plus das, was er selbst abgibt. Geprüft beim Hinzufügen (Client und Server) und noch einmal direkt vor dem Tausch. Meldung „That doesn't fit in the other backpack!“.
- Neues Fenster: orange Kopfzeile „TRADE WITH NAME“ mit rotem X, Sprechblase mit dem nächsten Schritt, große Karten „YOU GIVE“ (blau) und „YOU GET“ (grün) mit Erz-Kacheln und READY-Abzeichen, Zeile „Fits in their backpack: N more“, eigener Rucksack als Kachel-Raster mit +1 / +10 / ALL; Antippen einer eigenen Kachel nimmt sie heraus. Knöpfe „I'M READY“ und „TRADE!“ (mit Countdown). Anfrage-Fenster mit „YES!“ / „NO“. Runde Schrift (FredokaOne), helle Farben.
- Ablauf und Sicherheit unverändert: jede Änderung setzt READY zurück, kurze Wartezeit nach beidseitigem READY, Tausch atomar, kein XP.
**Affected systems:** TradeService, TradeController, Strings, Result (`TRADE_NO_ROOM`), Remotes (Limit TradeSetOffer 15 → 30 / 10 s)

## D-121 – Starter-Büro: Türrahmen entfernt

**Source:** Felix, 2026-11-29 (Screenshot Starter-Büro: „mach bitte den Türrahmen größer“ – „nur leicht“ – „und lösch den Türrahmen“)
**Decision:** Der Türrahmen (Gruppe `DoorFrame` mit Rahmen, Zarge und Türblatt-Einsatz) am Wellblech-Büro `HallLayout.Office.StarterHut` ist gelöscht. Dadurch ist der Durchgang so breit wie die Wandöffnung (ca. 3,6 × 9 Studs). Die Öffnung selbst ist fest im Wand-Mesh; eine echte Vergrößerung bräuchte ein neues Modell (Rückfrage an Felix offen).
**Affected systems:** HallLayout (Studio), Sicherung `assets/HallLayout.rbxm`

## D-120 – Spitzhacken-Wand: höhere Stufen leuchten, etwas größer

**Source:** Felix, 2026-11-29 („die Spitzhacken auf den höheren Levels sollen auch leuchten, und du kannst sie noch minimal größer machen“)
**Decision:**
- An der Spitzhacken-Wand im Ausrüstungsladen bekommt jede Hacke mit Leucht-Element (ab Nature, Stufe 7) ein Licht in dessen Farbe am Kopf; je höher die Stufe, desto heller und weiter (Helligkeit 0,6–2,6, Reichweite 5–9).
- Hacken an der Wand 4,1 → 4,4 Studs hoch, beide Reihen 0,2 tiefer, damit nichts an Kopfleiste oder Schilder stößt.
- Nachtrag (Felix: „ja, in der Hand auch“, Version 0.69.5): gleiches Leuchten auch an der Hacke in der Hand; Hand-Größe 1,04 → 1,12 der Vorlage. Die Leucht-Funktion liegt jetzt gemeinsam in `PickaxeModels.addGlow`.
**Affected systems:** EquipmentShopBuilder, PickaxeModels, ToolBuilder

## D-119 – Schönere Schaufensterpuppen, Regalware nicht mehr in der Wand

**Source:** Felix, 2026-11-29 (Screenshot Ausrüstungsladen: „diese Rüstungsständer müssen noch schöner werden, clean, etwas besser als das, aber nicht komplett realistisch“; „beim Regal im Hintergrund ist eine Box in der Wand vom Regal“)
**Decision:**
- Puppen (Rucksack-Abteilung) stilisiert-clean: runder Fuß mit Chromdeckel, runde Stange mit Manschette, Hose mit Gürtel, Taille, Brust mit runden Schultern und kurzen Armansätzen, Reißverschluss, Kragen, Hals, Kopf; Grubenhelm mit Krempe und kleiner Stirnlampe. Rucksack-Befestigung unverändert.
- Wandregale: Waren werden nur noch gesetzt, wenn sie vor dem Seitenpfosten enden (vorher konnte die letzte Box durch den Pfosten ragen). Gilt für Ausrüstungs- und Maschinenladen.
**Affected systems:** ShopInterior (mannequin, wallShelf)

## D-118 – Schmelzer kostet 35.000

**Source:** Felix, 2026-11-28 („der Smelter in der Firma soll 35k kosten“)
**Decision:** Bauschritt `build_smelter` kostet $35,000 statt $2,800. Level-Voraussetzung (10) bleibt.
**Affected systems:** BuildSteps

## D-117 – SPAWN-Knopf für gekaufte Fahrzeuge

**Source:** Felix, 2026-11-28 („nachdem man ein Auto gekauft hat, soll der Owned-Knopf ein Spawn-Knopf sein; wenn man es spawnt, wird das andere Auto, das ausgeparkt ist, eingeparkt“)
**Decision:**
- Im Autohaus und im LKW-Laden zeigt ein gekauftes Fahrzeug statt „OWNED“ den Knopf „SPAWN“.
- SPAWN parkt alle anderen ausgeparkten Fahrzeuge des Spielers ein (Ladung bleibt gespeichert) und stellt das gewählte vor den Laden: Autos auf den Platz vor dem Autohaus (seitlich der Tür, Front vom Laden weg), LKW auf die Zufahrt vor dem LKW-Laden (wie nach dem Kauf).
- Voraussetzungen wie beim Kauf: an der Kasse stehen, Garage gebaut. Steht ein fremdes Fahrzeug auf dem Spawnplatz → Hinweis „Another vehicle is blocking the spot…“, nichts passiert. Eigene Fahrzeuge auf dem Platz stören nicht, sie werden eingeparkt.
**Affected systems:** ShopService (Remote `SpawnVehicle`), VehicleService (`SpawnFromShop`, `IsAreaFreeFor`), VehicleShopBuilder (`spawnCFrame`, `spawnArea`), ShopController, Remotes, Result, Strings

## D-116 – Drill-Shop-Vorrat mit Countdown

**Source:** Felix, 2026-11-28 („im Drill-Shop steht bei Available, wie viele man hat; da soll es einfach 2 Stück alle 10 min zum Kaufen geben, außerdem soll hinter den Bohrern an der Wand ein Timer in einem Schild sein, wo steht: der Shop wird in *** zurückgesetzt“)
**Decision:**
- Je Drill-Sorte kann jeder Spieler 2 Stück pro 10-Minuten-Fenster kaufen (`BalanceConfig.DrillShop`: StockPerType 2, RestockSeconds 600). Die Fenster sind für alle gleich (ab Unix-Zeit 0), daher zeigen alle Schilder denselben Countdown.
- Der Kaufstand wird im Spielstand gespeichert (`Machines.ShopWindow`, `Machines.ShopBought`, Spielstand v16), damit ein Rejoin nicht auffüllt.
- Kauffenster: „Available x / 2 (new in mm:ss)“ und „Owned n (placed m)“; bei 0 „SOLD OUT“. Förderbänder unverändert.
- Schild „SHOP RESETS IN mm:ss“ an der Rückwand hinter dem Drill-Drehteller, der Server setzt den Text jede Sekunde.
**Affected systems:** ShopService, DataSchema, DataService, ShopController, MachineShopBuilder

## D-115 – Lager-Terminal wieder da

**Source:** Felix, 2026-11-28 („ja, stell das wieder hin, man soll Erz rausholen und einlagern können“)
**Decision:** Das Lager-Terminal (Rucksack abladen / Material entnehmen) fehlte in Felix' Hallen-Anordnung. Es wurde aus der Code-Vorlage an seinem ursprünglichen Platz vorne im Lager wieder eingesetzt (steht auf dem Hallenboden, keine Überschneidung).
**Affected systems:** HallLayout, StorageService (unverändert)

## D-114 – Gemeinsamer Lagerplatz, Kisten nur Optik

**Source:** Felix, 2026-11-28 („der Platz im Lager soll einfach allgemein sein, die Kisten sind nur Optik für die Spieler, die Lagergröße ist für jedes Erz“)
**Decision:**
- Lagerkapazität = gekaufte Kisten × CrateSize (1.000), gemeinsam für alle Materialien. Früher belegte jede Sorte eigene Kisten (ceil(Menge / 1.000)); das entfällt.
- Die Kisten im Regal füllen sich der Reihe nach mit der Gesamtmenge; jede Kiste zeigt die Farbe der Sorte, die am meisten darin liegt. „x of y crates in use“ = Gesamtmenge / 1.000 (aufgerundet).
- Gleiche Regel für die Ofen-Lager (Erz-Eingang, Barren-Ausgang), weil sie dieselbe Kistenlogik nutzen.
- Ersetzt die Kistenregel von Phase 13b-2 (eine Sorte je Kiste). Damit ist auch D-113 (Elevator gibt übrige Sorten ab) praktisch nur noch bei ganz vollem Lager relevant.
**Affected systems:** CrateLogic, CrateRackBuilder, HallTemplates, StorageService/SmelterService/ConveyorService/LoadingService/TradeService (über CrateLogic), LaptopController

## D-113 – Lagerkisten ohne Beschriftung, Elevator gibt übrige Sorten ab

**Source:** Felix, 2026-11-28 („ich will doch nicht, dass auf den Kisten steht, was drinnen ist, es soll nur der Inhalt unterschiedlich sein; außerdem sollen, auch wenn der Fahrstuhl voll mit anderen Sachen ist, trotzdem ins Lager abgeben“)
**Decision:**
- Kisten im Lager tragen keine Inhalts-Schrift mehr; der Inhalt ist nur an der Farbe/Füllhöhe zu erkennen.
- Elevator → Lager: Jede Sorte im Elevator wird einzeln versucht. Passt eine Sorte nicht mehr ins Lager (keine freie Kiste), werden die anderen Sorten trotzdem abgegeben, statt die ganze Fahrt abzubrechen.
- Rückfrage an Felix, ob das gemeint ist (siehe Bericht).
**Affected systems:** WoodCrate, ProductionService

## D-112 – Lager-Schrift auf halber Raumhöhe

**Source:** Felix, 2026-11-28 (Screenshot: „die Schrift vom Lager ist in der Decke, zieh das bitte ungefähr auf die Hälfte der Raumhöhe“)
**Decision:** Die schwebende Lager-Anzeige sitzt auf 17,5 Studs über dem Hallenboden (Decke ab ≈ 34). Geändert in Felix' Hallen-Anordnung und in der Rückfall-Vorlage im Code.
**Affected systems:** HallLayout, HallTemplates

## D-111 – Elevator-Upgrade ohne Level-Sperre

**Source:** Felix, 2026-11-28 („das Elevator-Upgrade stößt zu schnell an seine Grenzen vom Level, man soll es einfach kaufen können ohne Level; das Problem soll gegen Ende nur das Geld sein, am Anfang soll man schnell hochkommen“)
**Decision:** Elevator-Kapazitätsstufen kosten nur noch Geld; die Level-Anforderung entfällt (Server und Laptop-Anzeige). Preise bleiben (200, 540, 1.600, 12.000 … 130 Mio.) – günstig am Anfang, teuer am Ende. Lager-Upgrades behalten ihre Level.
**Affected systems:** UpgradeService, LaptopController

## D-110 – Lagerwert im HUD

**Source:** Felix, 2026-11-28 („oben rechts in der Ecke unter dem Geld noch hinschreiben, wie viel der Lagerwert in Geld momentan ist, such ein passendes Logo dafür raus“)
**Decision:**
- Dritte Zeile oben rechts unter Geld und Rucksack-Wert: Wert aller Materialien im Lager (Menge × Verkaufswert, Prestige-Geldbonus wie beim Verkauf, abgerundet).
- Eigenes Symbol „StorageValue“: blaues Hochregal wie im Lager mit Kisten und einer Goldmünze (das alte Kisten-Symbol sah dem Rucksack zu ähnlich).
- Nur sichtbar, wenn das Lager gebaut ist.
**Affected systems:** HudController, CategoryIcon

## D-109 – Besondere Autos zusätzlich ausstellen

**Source:** Felix, 2026-11-28 („stell noch ein paar besondere aus“; Werte der neuen Autos „jo“ = bleiben)
**Decision:**
- Zwei weitere Drehteller (Durchmesser 20) in der Mitte links und rechts, zwischen den vorderen und hinteren Tellern. Damit sind alle 6 `DisplaySlots` belegt.
- Ausgestellt: Hybrid Hypercar (Teller 5) und Supercar Spyder (Teller 6); das Hypercar bleibt auf dem großen Teller hinten (4).
- Neues optionales Feld `ShowroomSlot` je Fahrzeug: fester Teller; Fahrzeuge ohne festen Platz füllen die übrigen der Reihe nach.
- Die vorgeschlagenen Werte der neuen Autos (D-099–D-108) bleiben so (Felix bestätigt).
**Affected systems:** VehicleShopBuilder, Vehicles

## D-108 – Fünf weitere Autos

**Source:** Felix, 2026-11-20/21 (Links Creator Store 18517158235, 12491949935, 11801816336, 18480786589, 18511078771)
**Decision:**
- `vehicle_hatch` „Hot Hatch“ (Kompaktwagen): Kennzeichen und Schild entfernt.
- `vehicle_compact` „Compact Coupe“: Kennzeichen entfernt (keine Logo-Teile gefunden).
- `vehicle_estate` „Sport Estate“ (Kombi): Front-, Heck-, Felgen- und Tacho-Logos, Kennzeichen entfernt. Sehr detailreich (Motorraum, ~1.450 Teile) – auf schwachen Geräten beobachten.
- `vehicle_grandsuv` „Grand SUV“: nur das Auto übernommen (ohne mitgelieferten Schlüssel); Front-Teil mit Logo-Bild und Heck-Emblem entfernt; viele Teile hießen wie Räder und wurden umbenannt.
- `vehicle_slotsuper` „Supercar Spyder“: Zubehör entfernt (Kissen mit Anime-Motiv, Dachbox, Turbolader, Kamera mit Halterung, Schattenteil).
- Alle: Skripte, Sounds und mitgebrachte Fahrwerke entfernt, Scheiben dunkel, Fahrwerk vom Pickup abgeleitet.
- Nur im Kauf-Fenster. Werte als Vorschlag, TODO_BALANCE: Hot Hatch 45.000 / 7.000 / 62 / 1,2; Compact Coupe 60.000 / 7.500 / 63 / 1,2; Sport Estate 140.000 / 16.000 / 70 / 1,35; Grand SUV 160.000 / 18.000 / 64 / 1,1; Supercar Spyder 235.000 / 8.000 / 75 / 1,55 (Preis / Ladung / Tempo / Beschleunigung). Hypercar rückt auf Tier 20.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-107 – Hybrid Hypercar

**Source:** Felix, 2026-11-20 (Link Creator Store 12168843278)
**Decision:**
- Übernommen als `vehicle_hybridhyper` / „Hybrid Hypercar“. Entfernt: alle Skripte, Sounds und das mitgebrachte Fahrwerk. Das Modell hat keine eigenen Logo-Teile; Schriftzüge können nur in den Texturen stecken (Sichtprüfung offen). Vier Licht-Teile hießen wie Räder (FL/RL) und wurden umbenannt.
- Scheiben dunkel.
- Fahrwerk vom Pickup abgeleitet (Gewicht 1.400, Drehmoment 440, Drehzahl bis 8.300).
- Nur im Kauf-Fenster. Werte als Vorschlag, TODO_BALANCE: Preis 248.000, Ladung 8.000, Tempo 75, Beschleunigung 1,6. Sortierung: … Luxury SUV → Hybrid Hypercar → Hypercar.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-106 – Luxury SUV

**Source:** Felix, 2026-11-20 (Link Creator Store 4997399697)
**Decision:**
- Übernommen als `vehicle_luxurysuv` / „Luxury SUV“. Entfernt: alle Skripte, Sounds und das mitgebrachte Fahrwerk, die Felgen-Logos, der Schriftzug am Heck, das Lenkrad-Logo. Ein Licht-Teil hieß wie ein Rad (RR) und wurde umbenannt. Front-Logo nicht als eigenes Teil gefunden (Sichtprüfung offen).
- Scheiben dunkel (Front/Heck, Seiten); die große Licht-Glasfläche bleibt.
- Fahrwerk vom Pickup abgeleitet, schwerer (2.100), Drehmoment 420, Drehzahl bis 7.000.
- Nur im Kauf-Fenster. Werte als Vorschlag, TODO_BALANCE: Preis 220.000, Ladung 14.000 (mehr Platz als die Sportwagen), Tempo 68, Beschleunigung 1,25.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-105 – Wedge GT

**Source:** Felix, 2026-11-20 (Link Creator Store 9567389725)
**Decision:**
- Übernommen als `vehicle_wedge` / „Wedge GT“. Entfernt: alle Skripte, Sounds und das mitgebrachte Fahrwerk, beide Kennzeichen, das Wappen auf der Haube, das Logo im Tacho. Ein Rücklicht-Teil hieß wie ein Rad (RR) und wurde umbenannt.
- Scheiben dunkel und undurchsichtig. Die große Glasfläche des Modells reicht über die ganze Länge; falls sie auch die Scheinwerfer abdeckt, sind diese jetzt dunkel (Sichtprüfung offen).
- Fahrwerk vom Pickup abgeleitet (Gewicht 1.500, Drehmoment 430, Drehzahl bis 8.200).
- Nur im Kauf-Fenster. Werte als Vorschlag, TODO_BALANCE: Preis 245.000, Ladung 8.000, Tempo 75, Beschleunigung 1,55. Sortierung: … Supercar → Wedge GT → Hypercar.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-104 – Supercar

**Source:** Felix, 2026-11-20 (Link Creator Store 5389371630)
**Decision:**
- Übernommen als `vehicle_supercar` / „Supercar“. Entfernt: alle Skripte und das mitgebrachte Fahrwerk, die Logo-Teile „Badges“ und „InteriorBadges“, die Felgen-Wappen samt Radmuttern („BadgeAndNuts“) und das Logo in der Lenkradmitte. Scheiben (Front, Heck, Türen, kleine Heckscheiben) dunkel; Licht-Abdeckungen und Lüftungsgitter bleiben.
- Fahrwerk vom Pickup abgeleitet (Gewicht 1.350, Drehmoment 410, Drehzahl bis 8.200).
- Nur im Kauf-Fenster. Werte als Vorschlag, TODO_BALANCE: Preis 240.000, Ladung 8.000, Tempo 75, Beschleunigung 1,55. Sortierung: Sport Sedan → Sports Coupe → Track Car → Classic Sports Car → Supercar → Hypercar.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-103 – Classic Sports Car

**Source:** Felix, 2026-11-20 (Link Creator Store 5421203592)
**Decision:**
- Übernommen als `vehicle_classicsport` / „Classic Sports Car“. Entfernt: alle Skripte und das mitgebrachte Fahrwerk, das Wappen-Teil vorne und das Kennzeichen-Bild. Die Karosserie besteht aus wenigen großen Meshes mit aufgemalten Texturen; falls darin noch Logos sichtbar sind, müssen die betroffenen Texturen ersetzt werden (Sichtprüfung offen).
- Scheiben dunkel und undurchsichtig (Glas-Textur entfernt).
- Fahrwerk vom Pickup abgeleitet (Gewicht 1.300, Drehmoment 390, Drehzahl bis 7.800).
- Nur im Kauf-Fenster. Werte als Vorschlag, TODO_BALANCE: Preis 230.000, Ladung 8.000, Tempo 74, Beschleunigung 1,5. Sortierung: Sport Sedan → Sports Coupe → Track Car → Classic Sports Car → Hypercar.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-102 – Track Car

**Source:** Felix, 2026-11-20 (Link Creator Store 10852828237)
**Decision:**
- Übernommen als `vehicle_trackcar` / „Track Car“. Entfernt: alle Skripte, Sounds und das mitgebrachte Fahrwerk, Nummernschild und Halter, alle Teile mit Hersteller-Wappen und Schriftzügen (Chrom-Schriftzüge, Wappen auf Haube, Felgen und Lenkrad). Zwei Rücklicht-Teile hießen wie Räder (RR) und wurden für die Rad-Erkennung umbenannt.
- Die Seitenscheiben waren im Original unsichtbar (offen); sie sind als dunkle Scheiben ergänzt (alle Fahrzeuge mit dunklen, undurchsichtigen Scheiben).
- Fahrwerk vom Pickup abgeleitet (Gewicht 1.450, Drehmoment 400, Drehzahl bis 9.000).
- Nur im Kauf-Fenster. Werte als Vorschlag, TODO_BALANCE: Preis 210.000, Ladung 8.500, Tempo 74, Beschleunigung 1,55. Sortierung: Sport Sedan → Sports Coupe → Track Car → Hypercar.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-101 – Sports Coupe

**Source:** Felix, 2026-11-20 (Link Creator Store 9693496707)
**Decision:**
- Übernommen als `vehicle_sportscoupe` / „Sports Coupe“. Entfernt: alle Skripte, Sounds und das mitgebrachte Fahrwerk, Nummernschilder, Logo-Teile („Badges“, Schriftzüge), Aufkleber auf den Radmuttern, Felgen-Schild mit Herstellername, 47 Fahrwerks-Hilfsteile (bunt, halbdurchsichtig). Scheiben dunkel, Scheinwerfer-Abdeckung bleibt wie im Original.
- Fahrwerk vom Pickup abgeleitet (Gewicht 1.500, Drehmoment 380, Drehzahl bis 7.800).
- Nur im Kauf-Fenster (alle Drehteller belegt). Werte als Vorschlag, TODO_BALANCE: Preis 180.000, Ladung 9.000, Tempo 72, Beschleunigung 1,45. Sortierung: Sport Sedan → Sports Coupe → Hypercar.
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-100 – Sport Sedan

**Source:** Felix, 2026-11-20 (Link Creator Store 138845731794216, „füg alle ins Autohaus ein“)
**Decision:**
- Übernommen als `vehicle_sedan` / „Sport Sedan“. Entfernt: alle Skripte und das mitgebrachte Fahrwerk (wir nutzen unser A-Chassis), Nummernschild, 30 Logo-Teile (Haube, Grill, Heck, Lenkrad, Motor, Nabenkappen). Scheiben dunkel, ohne Spiegelung.
- Fahrwerk vom Pickup abgeleitet (Gewicht 1.600, Drehmoment 360, Drehzahl bis 7.200).
- Alle 4 Drehteller im Autohaus sind belegt: vorerst nur im Kauf-Fenster, bis Felix entscheidet (Q offen: mehr Ausstellungsplätze?).
- Werte als Vorschlag, TODO_BALANCE: Preis 120.000, Ladung 10.000, Tempo 68, Beschleunigung 1,3. Das Hypercar rückt in der Sortierung dahinter (Tier 8).
**Affected systems:** Vehicles, AChassis-Tunes, VehicleBodies

## D-099 – Hypercar im Autohaus

**Source:** Felix, 2026-11-20 („füg bitte auch noch ein paar mehr Autos hinzu … füg alle ins Autohaus ein“, Link Creator Store 11921126659)
**Decision:**
- Das Modell (Sportwagen, Creator Store) wird als `vehicle_hypercar` / „Hypercar“ übernommen. Alle Markenlogos sind entfernt (6 Teile mit Badge-Textur), keine echten Namen (D-026). Scheiben dunkel und undurchsichtig wie bei allen Fahrzeugen.
- Ausgestellt auf dem bisher leeren großen Drehteller hinten mittig im Autohaus.
- Fahrwerk: A-Chassis-Abstimmung vom Pickup abgeleitet, leichter (1.400) und stärker (420 Drehmoment, Drehzahl bis 8.000).
- Werte als Vorschlag, TODO_BALANCE: Preis 250.000, Ladung 8.000, Tempo 75, Beschleunigung 1,6.
- Hinweis: Das Modell ist sehr detailreich (laut Ersteller etwa 250.000 Dreiecke). Auf schwachen Geräten kann es ruckeln, wenn mehrere davon unterwegs sind.
**Affected systems:** Vehicles, VehicleModelBuilder (Vorlage), VehicleShopBuilder (Ausstellung), AChassis-Tunes

## D-098 – Felix' Mine V5 und neuer Förderkorb

**Source:** Felix, 2026-11-20 („hier ist die neue Mine und auch ein neuer Fahrstuhl, füg das bitte alles so ein, und der Fahrstuhl oben soll auch so aussehen“, Datei MineShaft_V5.zip)
**Decision:**
- Die sichtbare Geometrie des Mine-Shaft-Raums und des Förderkorbs kommt aus Felix' OBJ (nur Quader, Zylinder, Kugeln). `tools/obj_to_luau.py` wandelt sie verlustfrei in Roblox-Teile um (`MineShaftLayout.luau`, `CageLayout.luau`); bei einer neuen Version von Felix einfach neu erzeugen.
- Funktionsteile bleiben im Code: Abbauzonen, Slot-Prompts, Beschriftungen, Lichter, Staub, Ankunftspunkt, Elevator-Prompt. Die Abbauplätze liegen unverändert.
- Felix' Programm zeigt OBJ-Dateien seitenverkehrt zu Roblox. Der Korb wird deshalb gespiegelt übernommen, damit er wie auf seinem Bild aussieht (Pult links, „01“ lesbar, Motor links). Der Raum bleibt ungespiegelt, damit die Abbauplätze nicht die Seite tauschen.
- Oben in der Halle steht derselbe Korb (HallLayout.Elevator.Cage ersetzt; Korbboden 0,55 über dem Sockel wie unten auf dem Podest).
**Affected systems:** MineShaftBuilder, ElevatorCageBuilder, BuildTemplates, LayoutConfig, HallLayout

## D-097 – Level-Sperren: Drills ab 10, Fahrzeuge ohne Level; Deko-Mitarbeiter weg

**Source:** Felix, 2026-11-19 („Deko ja weg, Rucksäcke mit Level, Drills sollen auf Level 10 anfangen, danach aber ohne Level kaufbar sein, Fahrzeuge auch ohne Level“)
**Decision:**
- **Drills:** Alle Drills brauchen Mining-Level 10 (`BalanceConfig.DrillShopLevel`), danach zählen nur Geld und der Vorgänger (D-088).
- **Fahrzeuge:** ohne Level-Sperre (Garage und Geld bleiben Voraussetzung).
- **Rucksäcke:** behalten ihre Level je Stufe. Förderbänder unverändert.
- `RequiredLevel` in den Definitionen bleibt bestehen, weil die späte Preiskurve (`ContentCurve.latePrice`) daraus rechnet; Preise ändern sich nicht.
- **Deko-Mitarbeiter** in der Schmelze (StaffKiln, StaffOutput) und in der Garagenwerkstatt (StaffWorkshop) entfernt, auch aus den Vorlagen.
**Affected systems:** ShopService, ShopController, BalanceConfig, HallLayout, SmelterTemplate, GarageTemplate, HallTemplates

## D-096 – Rucksack-Wert im HUD, frühe Minen teurer, Rucksack-Puppen statt Tisch

**Source:** Felix, 2026-11-19 („unter dem Geld soll ein Backpack-Symbol sein, das anzeigt, welchen Wert man in seinem Backpack hat“, „die Minen sollen am Anfang etwas teurer sein als jetzt“, „der Tisch mit den Backpacks ist zu viel, stell da einfach noch mal 3 Schaufensterpuppen hin mit random Rucksäcken, der letzte soll aber den besten Rucksack aufhaben“)
**Decision:**
- **HUD:** Unter dem Geld steht ein Rucksack-Symbol mit dem Verkaufswert des Rucksack-Inhalts (Menge × Verkaufswert × Prestige-Geldbonus, wie beim Verkaufen).
- **Minenpreise:** Minen 3–19 teurer, Aufschlag von ~×2,5 (Mine 3) abnehmend bis ~×1,25 (Mine 19), streng steigend: 150, 160, 180, 190, 220, 230, 280, 300, 330, 360, 390, 420, 440, 480, 520, 560, 600. Ab Mine 20 unverändert.
- **Equipment-Shop:** Rucksack-Tisch entfernt. 6 Schaufensterpuppen in einer Reihe; 1–5 tragen zufällige, verschiedene Rucksäcke (neu gewürfelt bei jedem Serverstart), die letzte immer den besten (`backpack_void_emperor`).
**Affected systems:** HudController, BalanceConfig, EquipmentShopBuilder

## D-095 – Spitzhacken ohne Level-Sperre

**Source:** Felix, 2026-11-19 („die Spitzhacken dürfen nicht Level-geschützt sein“)
**Decision:** Spitzhacken kann man unabhängig vom Mining-Level kaufen. Es zählen nur noch Geld und der Vorgänger (D-088: die vorige Stufe muss man besitzen). Im Shop steht bei Spitzhacken keine Level-Anforderung mehr. Rucksäcke, Drills und Fahrzeuge behalten ihre Level.
**Affected systems:** ShopService, ShopController

## D-094 – Felix' Liste vom 19.11.: Claim-Wegweiser, Garage kaufen, Verkaufen im Auto

**Source:** Felix, 2026-11-19 („wenn man reinkommt und kein Plot hat, muss über allen freien Plots ganz groß CLAIM stehen“, „eine dezente gepunktete Linie mit einer Wellen-Animation, die einen zum Auto und dann zu einem der freien Plots führt“, „das Garagentor und der Verladeturm dürfen nicht direkt da sein, muss alles gekauft werden, außerdem erscheint die Fahrspur beim Verladeturm erst, wenn man den Verladeturm kauft“, „die Spitzhacke glitcht aus dem Auto“, „man muss in der Mitte aussteigen, um sein Inventar zu verkaufen, es soll einfach direkt beides, Auto und Inventar, verkaufen“, „wenn man das Lager kauft, laufen da direkt Arbeiter rum“, „der Gabelstapler neben dem Lager ist halb im Boden“)
**Decision:**
- **CLAIM-Anzeige:** Spieler ohne Grundstück sehen über jedem freien Grundstück groß „CLAIM · FREE PLOT N“, auf jede Entfernung (Bildschirm-Anzeige, weil Roblox Billboards in der Ferne nicht zeigt). Die Positionen kommen vom Server (`ReplicatedStorage.FreePlots`).
- **Wegweiser:** dezente gepunktete Linie mit laufender Welle, erst zum eigenen Pickup, im Auto zum nächsten freien Claim-Knopf. Verschwindet nach dem Claim.
- **Garage wieder kaufen:** Verladeturm, Tor, Stellplätze und Fahrspur kommen erst mit dem Bauschritt Garage ($900, Level 6), nicht mehr mit dem Claim (ersetzt den Garagen-Teil von D-090). Ohne Garage parkt der Pickup auf dem Vorplatz des Grundstücks.
- **Spitzhacke im Auto:** wird beim Einsteigen weggelegt und lässt sich im Auto nicht ausrüsten.
- **Verkaufen im Auto:** Im Verkaufskreis werden Ladung und Rucksack zusammen verkauft, ohne Aussteigen.
- **Lager:** die zwei herumlaufenden Lager-Arbeiter (Deko-Figuren) sind entfernt. Echte, eingestellte Worker sind davon nicht betroffen.
- **Gabelstapler** im Lager steht jetzt auf dem Hallenboden (2,4 Studs angehoben).
**Affected systems:** ClaimGuideController (neu), PlotService, BuildSteps, VehicleService, MiningController, SellingService, LayoutConfig, HallLayout (Storage)

## D-093 – Garagen-Deko nur durch Kauf

**Source:** Felix, 2026-11-13 („wenn man ein Plot claimt, stehen noch Gegenstände von Anfang an da, alles muss gekauft werden“, Bild: Paletten, Regale und Werkstatt in der Garage)
**Decision:** Die Garage kommt weiter mit dem Grundstück, aber nur ihre Technik (Verladeturm, Stellplätze, Leuchtring, Tor, Kabine). Ihre Deko wird wie die Außen-Deko gekauft, eingereiht in die Deko-Pakete:
- Garage Pallets (Paletten, Fässer, Feuerlöscher) $500, nach „Front Pines“
- Garage Racks (Hochregale) $1.100, nach „Yard Storage“
- Garage Workshop (Werkbank, Teileregal, Ölfässer, Pylonen, Hubwagen, Ware) $1.600, nach „Side Storage“
Damit 13 Pakete von $150 bis $5.400, gleicher Kaufknopf, ab Hallenwänden.
**Affected systems:** Decor, PlotDecor, BuildingService

## D-092 – Blechhütte höher

**Source:** Felix, 2026-11-13 („mach die Hütte etwas höher, damit der Schrank nicht in die Deckenstreben geht“, mit Bild)
**Decision:** Die Starter-Blechhütte ist 25 % höher: Wände, Rahmen, Fenster, Tür, Dach und Kollision sind ab der Bodenoberkante nach oben gestreckt, Fundament und Stufen bleiben. Die unterste Deckenstrebe liegt jetzt über dem Schrank (10,05 statt 8,2 über dem Boden, Schrank 9,74). Die Deckenlampe hängt weiter direkt unter dem First. Hütte jetzt etwa 15,2 statt 12,3 hoch.
**Affected systems:** Place-Datei (`Workspace.HallLayout.Office`), `assets/HallLayout.rbxm`

## D-091 – Deko rund um die Halle nur durch Kauf

**Source:** Felix, 2026-11-12 („die Deko um die Halle herum soll nur durch Kaufen erhältlich sein, man kann sie kaufen ab dem Zeitpunkt, wo die Hallenwände stehen; pass die Preise steigend, aber moderat an“), Vorschlag mit 10 Paketen von Felix mit „passt“ bestätigt.
**Decision:** Zäune, Vorplatz, Wege, Schotter und Seitenzufahrt gehören immer zum Grundstück. Die übrige Außen-Deko kommt in 10 Paketen, die der Reihe nach über einen Kaufknopf links auf dem Vorplatz gekauft werden („DECOR: …“), sobald die Hallenwände stehen: Blumenbeete $150, Laternen $250, Tannen vorne $400, Tannenreihe $600, Hof-Lager $900, Seiten-Lager $1.300, Felsen $1.900, Pförtnerhäuschen $2.700, Gabelstapler $3.800, Container und Klimageräte $5.400. Besitz wie ein Gebäude (`Buildings.decor_*`), Prestige setzt ihn zurück. Nicht gekaufte Deko liegt in `ServerStorage.DecorStash` und ist für Spieler unsichtbar.
**Affected systems:** Decor (neu), PlotDecor (neu), BuildingService, LayoutConfig (BuildButtons.decor)

## D-090 – Plot-Claim an der Straße, kostenloses Starterauto, Start vor dem Autohaus

**Source:** Felix, 2026-11-12 („der Spawn soll in der Mitte vor dem Autohaus sein, wo man automatisch vor dem Starterauto spawnt; die Garage hat man auch von Anfang an, wenn man den Hallenboden kauft“; Antworten: Starterauto kostenlos; vor dem Hallenboden direkt an der Straße ein Claim-Knopf, mit dem man das Grundstück auf sich zuweist; Spawn vor dem Autohaus nur beim ersten Mal, nach dem Claim in der Blechhütte vor dem Bett)
**Decision:**
- **Claim:** Jedes freie Grundstück hat vor dem Firmenschild an der Straße einen grünen Bodenknopf „CLAIM PLOT · Plot N · FREE“. Betreten weist das Grundstück zu (Server prüft: Profil geladen, noch kein Plot, Plot frei). Verlässt der Spieler den Server, wird der Plot frei und der Knopf erscheint wieder.
- **Wiederkehrende Spieler:** Wer schon einmal geclaimt hat (`Stats.PlotClaimed`), bekommt beim Join wie bisher automatisch den freien Plot mit der kleinsten ID und spawnt im Büro.
- **Starterauto:** Der rostige Pickup gehört jedem Spieler kostenlos (`Vehicles.StarterId`), auch neu nach Prestige.
- **Start:** Neue Spieler ohne Plot spawnen auf dem Parkplatz vor dem Autohaus vor ihrem Pickup (je Spieler eine Parklücke) und bekommen den Hinweis, ein freies Grundstück zu claimen.
- **Garage:** kommt kostenlos mit dem Grundstück (`AutoBuild`); der Kaufknopf für die Garage entfällt. Nach Prestige ist sie sofort wieder da.
- **Spawn nach dem Claim:** in der Blechhütte vor dem Bett (Premium-Büro weiter vor dem Sofa).
**Affected systems:** PlotService, StarterService (neu), VehicleService, BuildingService, BuildSteps, PrestigeService, CenterBuilder (Parklücken-Marken), LayoutConfig, Types, DataSchema-Vorlage, Strings, HallLayout (SpawnAnchor)

## D-089 – Antworten auf die Balancing-Probleme (Q-037, Q-038)

**Source:** Felix, 2026-11-12 („1.ja 2.ja 3.ja 4.ja 5.lvl 25 aber 35000 6.5 7.nein aber er muss sehr sehr selten sein 8. nein runter schrauben 9.neu starten“)
**Decision:**
1. **Drill-Preise** aufsteigend sortiert (gleiche Preise, nur andere Reihenfolge). Gleichstand MK24/MK25 aufgelöst: MK25 $53 Mio. (Mitte zwischen MK24 und MK26).
2. **Minenpreise** aufsteigend sortiert: jede Mine kostet mindestens so viel wie die vorige (Minen 39/40, 64/65, 68–73, 76–81 betroffen).
3. **XP ab Level 101** je Level +3 % (Level 120 = 13,8 Mio.), danach weiter +3 % je Level. Höhe = Claudes Standardwert, TODO_BALANCE.
4. **Rucksäcke:** größter Rucksack 55.000 (halbe Box-Truck-Fracht). Bis Lava Crucible (29.000) unverändert, darüber gleichmäßig flacher. Grenze = Claudes Standardwert.
5. **Büro-Upgrade:** Level 25, $35.000.
6. **Prestige-Tempo:** +5 % je Prestige, max. +50 %.
7. **Sonderfunde:** Werte bleiben, Ancient zehnmal seltener: 1 : 6.000.000 Hits (vorher 1 : 600.000). Radiant/Pristine unverändert.
8. **Offline (Q-037):** Geld halbiert: Grundwert 15 %, Upgrades 17,5/20/22,5/25 %. Dauer (8/10/12 h) und Preise unverändert. Halbierung = Claudes Standardwert.
9. **Neustart:** neuer DataStore `PlayerData_2`, alle starten frisch. Der alte Store `PlayerData` bleibt unangetastet (nicht gelöscht).
**Affected systems:** Drills, BalanceConfig (MineUnlocks, Leveling, Prestige, SpecialFinds, Offline), Backpacks, OfficeUpgrades, GameConfig.Data.StoreName

## D-088 – Neubalancing: Regeln aus Felix' Balancing-Datei im Spiel

**Source:** Felix, 2026-11-11 (Balancing_Neuentwurf.xlsx: „ich habe ein paar regeln geändert … falls dir probleme auffallen füg sie trotzdem ein und frag mich danach“). Werte selbst: D-087.
**Decision:**
- **Offline = Geld:** Während der Abwesenheit gibt es nur Geld, kein Material, keine XP, kein Lohn. Bruttowert/s = Förderung der Minenarbeiter und platzierten Drills (mit Drill-Level), gedeckelt durch die Elevator-Kapazität, bewertet mit dem Erz-Verkaufswert, × Effizienz × Prestige-Geldbonus. Grundwerte 30 % und 8 h (`GameConfig.Offline.MaxSeconds = 28800`). Schmelzer zählt offline nicht.
- **Offline-Upgrades** im Laptop (App „Company“, ersetzen die bisherigen Platzhalter-Karten): Effizienz 35/40/45/50 % (Level 15/35/55/75), Dauer 10/12 h (Level 30/65), Preise aus der Datei. Remote `BuyOfflineUpgrade`, nur am Laptop, serverseitig geprüft.
- **Prestige:** Fahrzeuge, Mining Luck und Offline-Upgrades werden zurückgesetzt. Spitzhacken, Rucksäcke und Robux-Käufe bleiben.
- **Vorgänger-Regel:** Spitzhacken, Rucksäcke und Drills nur kaufbar, wenn die vorherige Stufe gekauft wurde (Drills: `Machines.BoughtTypes`, einmal gekauft zählt auch nach Verkauf/Platzierung). Fehler `PREDECESSOR_REQUIRED`, Shop zeigt „Buy … first“.
- **Funde je Hit:** ein exklusiver Wurf: Sonderfund Ancient/Radiant/Pristine (Chancen aus der Datei), sonst nächstes Erz 0,15 %, sonst Mengenbonus ×2–×10 mit 1 %, alles × Luck-Faktor. Sonderfunde sind eigene Materialien `<erz>_<rarität>` (Wert und XP aus der Datei, 150 Stück), nicht handelbar.
- **Verladen:** Schmelzbares Erz bleibt nur im Lager, solange es in den Ofen kann (Ofen gebaut, Förderband Lager → Ofen, Platz im Eingangslager). Sonst wird es verladen.
- **Spielstand v15:** `Machines.BoughtTypes` (Umstellung: alle Drill-Typen bis zur höchsten besessenen Stufe plus besessene Förderbänder) und `Offline = { EfficiencyLevel, DurationLevel }`.
- **Anzeige:** Geldbeträge unter 1.000 mit bis zu 2 Nachkommastellen („$2.4“).
**Affected systems:** BalanceConfig (RareDrops, SpecialFinds, Offline), GameConfig, RareDropLogic, OfflineLogic (neu), OfflineSimulation, OfflineService, DataSchema v15, DataService, PrestigeReset, ShopService, MiningService, LoadingService, TradeService, Materials, Remotes, Result, Strings, ShopController, LaptopController, OfflineController, MiningController, TradeController, OreIcon, NumberFormat

## D-087 – Neubalancing: Werte aus Felix' Balancing-Datei im Spiel

**Source:** Felix, 2026-11-11 („hier sind die neuen Werte, ich habe ein paar Regeln geändert, die wir besprochen haben; falls dir Probleme auffallen, füg sie trotzdem ein und frag mich danach“). Datei `Balancing_Neuentwurf.xlsx` (identisch mit `outputs/balancing-20261111/`, Kopie unter `BALANCING/Balancing_Neuentwurf_2026-11-11.xlsx`), Einzelwerte aus `tools/balancing_20261109/definitions.json` und `model.json`.
**Decision:** Hauptschritt 1 von mehreren. Alle Zahlen der bestehenden Systeme sind übernommen, dazu die Mechanik, die sie brauchen:
- **Werte:** Startgeld 80, alle 50 Erze und 22 Barren mit festem Wert und XP (mit Nachkommastellen), 100 Minen mit Einzel-Level und -Preis, 25 Spitzhacken, 22 Rucksäcke, 30 Drills, 6 Fahrzeuge (Box Truck 110.000, Tipper 145.000, Grain 180.000 Fracht; Lastzüge weiter gesperrt bis zum Fahrtest), Bauschritte, Büro-Upgrade (jetzt Level 25 / $21.000 statt 15 / $35.000), Förderband ($1.200, 6.000/min), Worker, Elevator (Start 60, 10 neue Stufen bis 2.200), 192 Kistenpreise, Luck-Preise und -Level je Stufe, Drill-Level, Prestige-Geldbonus 5 % (Tempo-Bonus 0). Der Spätspiel-Preisaufschlag ist aus (alle Preise sind Endpreise).
- **XP-Tabelle:** Bedarf je Level 1–120 einzeln. Ab 121 bleibt der letzte Wert gleich (TODO_BALANCE, Modell endet bei 120).
- **Schmelzer:** 0,04 s je Barren = 1.500 Barren pro Minute. Server und Offline-Rechnung verarbeiten gebündelt (`SmelterLogic.Process`), begrenzt durch Erz im Trichter und Platz im Ausgangslager.
- **Verkauf:** Werte mit Nachkommastellen; der Geld-Erlös je Verkauf wird abgerundet, XP bleiben genau.
- **Spielstände (Datenschema v14):** Level bleibt, der Fortschritt im aktuellen Level wird anteilig auf den neuen Bedarf umgerechnet. Elevator-Kapazität = höchste neue Stufe, die nicht größer als die alte ist (z. B. 350 bleibt 350, 10.000 wird 2.200). Gekaufte Gegenstände, Geld und Minen bleiben.
- **Testmodus:** In Studio mit Attribut `UseMockData = true` an ServerStorage lädt das Spiel ein frisches Profil nur im Speicher, echte Spielstände werden weder gelesen noch geschrieben.
- **Noch nicht umgesetzt (eigene Hauptschritte):** Offline-Geld 30 % für bis zu 8 h (Q-037 offen; Offline bleibt vorerst 1 h Materialmodell), neue Prestige-Regel (nur Spitzhacken/Rucksäcke bleiben), Vorgängerkauf im Shop, Verladen von schmelzbarem Roherz bei Rückstau, 150 Sonderfunde, Offline-Upgrades.
**Affected systems:** BalanceConfig, Pickaxes, Backpacks, Drills, Vehicles, BuildSteps, OfficeUpgrades, Conveyors, Mines, Leveling, RareDropLogic, SmelterLogic, SmelterService, OfflineSimulation, DataSchema (v14), DataService (Testmodus)

## D-086 – Größere Fahrzeugfracht und kürzere späte Fortschrittsabschnitte

Felix hat am 11.11.2026 größere Fahrzeugladungen beauftragt. Die Zeiten dürfen abweichen, und das Spiel soll sich zügig anfühlen. Er hat einen bestehenden Spielstand. Die Spielumsetzung übernimmt Claude.

Die Revision rechnet die Standardprofile mit den vier kaufbaren Fahrzeugen und erhöht die Fracht des Box Trucks auf 110.000. Tipper und Grain erhalten 145.000 bzw. 180.000. Vorgeschlagen sind 1.500 Barren pro Minute und niedrigere späte XP-Schwellen sowie Minen- und Drill-Preise. Die konkreten Modellwerte sind in der Arbeitskopie vom 11.11. überprüfbar. Status `TESTING_REQUIRED` bis zu den Studio-Tests.


## D-085 – Zielbild für Excel-Rechenentwurf freigegeben

**Quelle:** Felix, 2026-11-09: „weiter“ nach dem Checkpoint des Balancing-Zielbilds.
**Entscheidung:** Eine neue Excel-Arbeitskopie mit vollständigem Rechenentwurf, Kauf-/Bestandsmodell, Offline-/Prestige-Szenarien und Prüfbericht erstellen. Das ist keine Freigabe der noch zu berechnenden Zahlen oder einer Übernahme in den Spielcode. Zielbild D-084 bleibt die Richtung; numerische Ergebnisse und neue Fund-/Upgrade-Definitionen bleiben TODO_BALANCE/VORSCHLAG bzw. TESTING_REQUIRED.


## D-084 – Neubalancing, Rückkehrbonus und neue Prestige-Richtung

**Quelle:** Felix, Chat vom 2026-11-08; Q-033 bis Q-036.
**Entscheidung:** Vollständiges Neubalancing aller Zahlen erlaubt. Zahlen aus dem Gespräch sind zu prüfende Richtwerte, keine starren Endwerte. Ausgangspunkte: L10 nach ca. 30 aktiven Minuten, L50 nach ca. sechs Stunden, L100/erstes Prestige nach ca. 30 Stunden; ab ungefähr L50–60 langsamer. Ersetzt alte Zielzeiten aus D-042/D-046.

- 30 Drill-Typen ungefähr von L10/L12/L16 bis L90 verteilen; konkrete Zwischenlevel noch Vorschlag. Ersetzt die vorläufige L100-Häufung aus D-075.
- Rund 15 Minuten ohne erzwungenen Verkauf sollen früh möglich sein; Rucksack, Lager, Fahrzeug, Produktion und Transporte gemeinsam neu abstimmen. Freiwilliger früher Verkauf bleibt möglich.
- Jede Ausrüstungsstufe soll einen praktischen Nutzen haben; Vorgängerkauf als gewünschte Richtung, konkrete Freischaltkette noch Entwurf.
- Manuelles Mining später freiwillige Ergänzung mit zusätzlichen seltenen, sehr wertvollen Funden. Konkrete Erze/Chancen/Preise noch TODO_BALANCE.
- Alle sechs vorhandenen Fahrzeugtypen einschließlich Lastzügen berechnen. Keine weiteren größeren Modelle einplanen. Bestehende Kaufsperre bis Fahrtest bleibt davon unberührt. Q-028 wird durch Gesamtbalancing abgelöst.
- Neues Offline-Zielmodell: Cash-Gutschrift aus belastbarer automatischer Firmenleistung, zunächst ca. 30 %, maximal acht Stunden Ansammlung, später ausbaubar. Ersetzt ausdrücklich das einstündige Materialmodell aus docs/00 §24/docs/14 im künftigen Balancing. Bestehende Implementierung ist noch nicht umgestellt. Cash-only ohne Offline-XP und genaue Behandlung von Kapazitäten sind Empfehlungen des Zielbilds, nicht bereits getestete Spielregeln.
- Neue Prestige-Regel für normale Ausrüstung: nur Spitzhacken und Rucksäcke bleiben, sofort nutzbar. Fahrzeuge und Luck-Upgrades werden künftig ebenfalls zurückgesetzt; Maschinen/Firmenausbau bleiben wie bisher rücksetzbar. Ändert D-012/D-033/D-045. Firmenidentität, Einstellungen, Statistiken, Prestige-Zähler/-Boni und bezahlte Entitlements werden als Metadaten bzw. Rechte weiterhin getrennt von normaler Spielausrüstung behandelt.
- Zweiter Durchlauf grob 15 % kürzer als erster; Felix akzeptiert nach Nachfrage einen stärker beschleunigten Anfang. Daraus keinen pauschalen +15%-Bonus oder künstliche Wartezeiten ableiten.

**Betroffene Systeme:** Economy, XP-Kurve, sämtliche Kauf-/Kapazitätsdefinitionen, Rare Drops/Luck, Offline, Prestige, spätere Kaufvoraussetzungen.
**Entwurfsstand:** `docs/BALANCING_ZIELBILD_2026-11-08.md`. Status des Rechen-/Implementierungsergebnisses: TESTING_REQUIRED. Richtungsantworten bestätigt; konkrete Zahlen, Excel-Modell und Code noch nicht freigegeben oder umgesetzt. Nach diesem Zielbild-Checkpoint ausdrückliche Freigabe abwarten.


IDs fortlaufend (D-001 …). Jede Entscheidung verweist auf ihre Quellfrage und die betroffenen Systeme.

## D-001 – Projektstruktur mit Rojo

**Source Question:** – (Setup)
**Decision:** Code liegt im GitHub-Repo `KleinerHS/roblox-idle-miner` und wird per Rojo nach Roblox Studio synchronisiert. Spezifikation unter `docs/`, Visual References unter `docs/references/`.
**Affected systems:** alle

## D-002 – Halle wird ab Bodenplatte aufgebaut

**Source Question:** Q-001
**Decision:** Beim Start ist nur die Bodenplatte mit Bodenmarkierungen des Endlayouts sichtbar. Außenwände und Dach sind frühe, eigene Tycoon-Bauschritte nach Büro und Elevator.
**Affected systems:** Tycoon, Plot, BuildSteps
**Spec updated:** `docs/04` §4

## D-003 – Startgeld $800, Elevator kostet $200

**Source Question:** Q-002
**Decision:** Neuer Spieler startet mit $800. Elevator ist der Bauschritt nach dem Büro ($0) und kostet $200.
**Affected systems:** Economy, Tycoon, Default Data
**Spec updated:** `docs/02` §4, `docs/12` §32

## D-004 – Worker erst nach Lager, Spieler kann Lager per Rucksack nutzen

**Source Question:** Q-003
**Decision:** Worker sind erst einstellbar, wenn das Lager gebaut ist. Spieler kann Rucksack im Lager abladen und Material aus dem Lager in den Rucksack nehmen, um es am Tresen zu verkaufen. Garage/erstes Fahrzeug werden so gebalanced, dass sie bald nach dem Lager kommen.
**Affected systems:** Worker, Storage, Selling, Progression, Build Plan (Phase 3/4)
**Spec updated:** `docs/06` §17a

## D-005 – Spieler minet an denselben Slots wie Worker/Drills

**Source Question:** Q-004
**Decision:** Der Spieler kann an derselben Stelle minen wie Worker oder Drills, auch wenn beide Mining-Slots belegt sind. Kein dritter Spielerbereich. (Korrigiert durch Felix am 2026-10-04; die erste Fassung „Spieler kann dann nicht minen“ ist ungültig.)
**Affected systems:** Mining, Mine Shaft Layout, Worker, Drill
**Spec updated:** `docs/05` §10 (ersetzt die alte Regel „Spieler darf nicht blockiert werden“)

## D-006 – Rare Drops nach Slice A, einmaliges Überlaufen erlaubt

**Source Question:** Q-005
**Decision:** Rare Drops kommen nicht in Vertical Slice A. Bei fast vollem Rucksack darf ein Rare Drop die Kapazität einmalig überschreiten, nichts geht verloren.
**Affected systems:** Mining, Backpack, Rare Drops
**Bestätigt:** Felix, 2026-10-04 („ja passt“)
**Spec updated:** `docs/03` §7

## D-007 – Quellen für Mining Luck

**Source Question:** Q-006
**Decision:** Mining Luck kommt aus eigenen Luck-Upgrades/-Items und aus Robux-Boostern. Werte TODO_BALANCE.
**Affected systems:** Mining, Equipment, Monetarisierung
**Spec updated:** `docs/10` §17

## D-008 – Ladebereich mit Verladeturm in der Halle

**Source Question:** Q-007
**Decision:** Fahrzeuge stehen zum Beladen in der Halle. Ein kleiner Verladeturm speist das Material direkt in das Fahrzeug.
**Affected systems:** Factory Layout, Vehicles, Storage
**Spec updated:** `docs/04` §25, `docs/06` §38

## D-009 – Fahrzeugwechsel mit Ladung

**Source Question:** Q-008
**Decision:** Cargo gehört zur Fahrzeug-ID und bleibt gespeichert. Wechsel mit Ladung ist erlaubt, nichts geht verloren.
**Affected systems:** Vehicles, Data
**Spec updated:** `docs/07` §48

## D-010 – Lager-Optik

**Source Question:** Q-009
**Decision:** Regale mit allen Verschönerungsdetails wie in `FACTORY_MASTERPLAN_TOPDOWN.png`, dazu ein Silo mit Füllanzeige im Lagerbereich.
**Affected systems:** Storage Visuals, Factory Layout
**Spec updated:** `docs/04` §18

## D-011 – Smelter-Rezepte und Priorität, Legierungen später

**Source Question:** Q-010
**Decision:** Nur Metalle bekommen Schmelz-Rezepte; Coal, Edelsteine und Kristalle nur Rohverkauf. Wertvollstes Erz zuerst, im Laptop umstellbar. Legierungen kommen in einer späteren Version.
**Affected systems:** Smelter, Laptop Production
**Spec updated:** `docs/06` §29

## D-012 – Prestige: Pickaxe, Backpack, Fahrzeuge bleiben

**Source Question:** Q-011
**Decision:** Gekaufte Pickaxes, Backpacks und Fahrzeuge bleiben bei Prestige erhalten. Drills/Maschinen werden zurückgesetzt.
**Affected systems:** Prestige, Inventory, Definitions (`PersistenceClass = "Permanent"` für Pickaxes/Backpacks)
**Spec updated:** `docs/12` §54

## D-013 – Firmenidentität später gegen Robux änderbar

**Source Question:** Q-012
**Decision:** Name, Logo und Farbe sind später in der Company-App änderbar, gegen Robux. Ersteinrichtung kostenlos.
**Affected systems:** Company, Laptop, Monetarisierung
**Spec updated:** `docs/09` §25

## D-014 – Technische Grundsatzentscheidungen Phase 1

**Source Question:** – (Vorschläge aus dem Audit, von Felix mit „Weiter“ freigegeben)
**Decision:** ProfileStore (loleris/MadStudioRoblox, Apache-2.0, Commit `45c9847`) für Session Lock/Autosave/Shutdown-Save unter `src/server/Packages`. Zentrale Remote-Registry. Eigene UI-Komponenten ohne Framework. `StreamingEnabled` aktiv. Plot-Geometrie vorerst als Platzhalter aus `LayoutConfig` (TODO_LAYOUT).
**Affected systems:** Data, Remotes, UI, Map

## D-015 – Spieloberfläche auf Englisch

**Source Question:** Q-014
**Decision:** Alle Spielertexte sind Englisch. Sie stehen zentral in `src/client/UI/Strings.luau`. Projektdokumente bleiben Deutsch.
**Affected systems:** UI, Notifications, Schilder

## D-016 – Bis zu 2 Fahrzeuge gleichzeitig in der Halle

**Source Question:** Q-013
**Decision:** Bis zu 2 eigene Fahrzeuge können gleichzeitig in der Halle stehen (2 Stellplätze in der Garage). Alle weiteren gekauften Fahrzeuge werden über den Spawn-Ring aus- und eingeparkt. Ladung bleibt je Fahrzeug erhalten (D-009).
**Affected systems:** Garage, Vehicles, Factory Layout, Performance (max. 12 Fahrzeuge bei 6 Spielern)
**Spec updated:** `docs/04` §22, `docs/07` §4
## D-017 – Erste Ausrüstungsstufen, Minen kosten ab Mine 03 Geld

**Source Question:** Q-015
**Decision:** Iron Pickaxe kostet $1.000 (Level 2, Power 2, Speed 1,1 bleiben Platzhalter). Reinforced Backpack: Kapazität 1.000, Preis $1.000 (Level 2). Mine 02 wird ab Mining Level 3 ohne Geld freigeschaltet. Ab Mine 03 kosten Minen zusätzlich Geld: Mine 03 = $3.000, danach steigend (Werte offen, Q-016).
**Affected systems:** Equipment, Shop, Mines, Elevator-Menü, Economy
**Spec updated:** `docs/12` §22 (Minen ab 03 zusätzlich mit Geldpreis)
## D-018 – Minen ab 03: Level UND Geld; dritte Ausrüstungsstufe später

**Source Question:** Q-016
**Decision:** Ab Mine 03 braucht eine Mine ein Mindest-Level und zusätzlich einen Geldpreis (Mine 03 = $3.000, D-017). Level-Anforderungen und Preise ab Mine 04 sind TODO_BALANCE. Steel Pickaxe und Cargo Pack sind im Shop sichtbar, aber „Coming soon“ (nicht kaufbar), bis ihre Werte festgelegt sind.
**Affected systems:** Mines, Elevator-Menü, Shop, Balance
## D-019 – Werte dritte Ausrüstungsstufe und Minenpreis-Formel

**Source Question:** Q-016 (präzisierte Antwort)
**Decision:** Steel Pickaxe: 3 Erz/Schlag, 1,25 Schläge/s, $3.000, ab Level 4. Cargo Pack: 2.500 Kapazität, $3.500, ab Level 4. Beide sind kaufbar (nicht mehr „Coming soon“). Minen ab 03 brauchen Level UND Geld; Mine 03 = $3.000, jede weitere Mine +50 % (`BalanceConfig.MinePrice`). Level-Anforderungen ab Mine 03 bleiben TODO_BALANCE.
**Hinweis:** Mit +50 % pro Mine wächst der Preis bis Mine 100 auf ca. 4 × 10^20 $. Muss in der Balance-Phase gegen docs/03 §13 („keine absurden Zahlen“) geprüft werden.
**Affected systems:** Equipment, Shop, Mines, Balance
**Supersedes:** D-018 (Teil „Coming soon“)
## D-020 – Bauschritte Wände, Dach, Lager

**Source Question:** Q-017
**Decision:** Reihenfolge Büro → Elevator → Wände ($1.500, Level 3) → Dach ($2.500, Level 4) → Lager ($5.000, Level 5, 1.000 Kapazität).
**Affected systems:** Tycoon, Storage, Balance

## D-021 – Worker- und Elevator-Werte

**Source Question:** Q-018
**Decision:** Mining-Worker: Einstellung $2.000, Lohn $5/Min, 30 Erz/Min. Transport-Worker: $1.500, $4/Min, 50 Erz pro Gang (20 s). Slot-Puffer 200 Erz. Elevator: 100 Erz pro Fahrt alle 10 s. Entlassen ohne Rückerstattung.
**Affected systems:** Worker, Production, Elevator, Balance

## D-022 – Upgrade-Stufen Lager und Elevator

**Source Question:** Q-019
**Decision:** Lager 1.000 → 2.500 ($3.000, Lv 5) → 5.000 ($8.000, Lv 6) → 10.000 ($20.000, Lv 8) → 25.000 ($50.000, Lv 10). Elevator (Erz pro Fahrt, alle 10 s) 100 → 200 ($2.000, Lv 3) → 350 ($5.000, Lv 5) → 500 ($10.000, Lv 7) → 750 ($20.000, Lv 9) → 1.000 ($40.000, Lv 11). Kauf über die Laptop-Apps STORAGE/ELEVATOR. Weitere Stufen folgen mit den höheren Minen.
**Affected systems:** Storage, Elevator, Laptop, Balance

## D-023 – Edit-Vorschau der Welt per Studio-Plugin

**Source:** Frage von Felix (2026-10-04), warum die Welt ohne Serverstart nicht sichtbar ist; Option a) gewählt.
**Decision:** Die Welt bleibt codegebaut (keine gespeicherten Modelle in der Place-Datei). Ein lokales Studio-Plugin („Idle Miner Preview“) baut sie auf Knopfdruck im Bearbeitungsmodus mit denselben World-Buildern auf und entfernt sie wieder. Die Vorschau wird nie gespeichert und nie ins Spiel kopiert.
**Affected systems:** Werkzeuge (kein Spielsystem)

## D-024 – Schmelzer vor Förderbändern, Minenkauf vorgezogen

**Source:** Vorschlag Claude, bestätigt von Felix 2026-10-05 („D-024 ok“).
**Decision:** Förderbänder verbinden Lager und Schmelzer und hätten ohne Schmelzer keine Aufgabe; deshalb wird der Schmelzer (Phase 8) als 7a vor den Förderbändern (7b) gebaut. Der Minenkauf ab Mine 03 (eigentlich Phase 12) wird vorgezogen, weil Metalle erst ab Mine 03 vorkommen.
**Affected systems:** Build-Plan, Smelter, Mines

## D-025 – Verladeturm belädt automatisch aus dem Lager

**Source:** Felix, 2026-10-05
**Decision:** Der Turm speist direkt aus dem Lager (kein Zwischenspeicher, keine Loader-Worker). Automatisch alles Verkaufbare, wertvollstes zuerst. Manuelles Beladen entfällt komplett. Turm größer und höher.
**Affected systems:** Garage, Loading, Storage

## D-026 – Fahrphysik mit A-Chassis, Modelle später

**Source:** Felix, 2026-10-05 (Option C)
**Decision:** Fahrphysik über A-Chassis 1.7.2 (Creator Store, MPL-2.0). Die Karosserien bleiben vorerst unsere eigenen; bessere Modelle evtl. später (Kauf). Keine Modelle mit echten Markennamen.
**Affected systems:** Vehicles, Driving

## D-027 – Fahrzeughaus größer, modern mit Glaswänden

**Source:** Felix, 2026-10-05
**Decision:** Showroom deutlich größer, moderne Glasfassaden.
**Affected systems:** Vehicle Shop, Map

## D-028 – Minen 03–08, Metalle, Barren, Schmelzer

**Source Question:** Q-022
**Decision:** Mine 03 Lv 6, 04 Lv 8, 05 Lv 10, 06 Lv 12, 07 Lv 14, 08 Lv 16 (Preise nach D-019). Copper 2/2, Tin 3/3, Iron 5/4 (Geld/XP). Barren aus 2 Erz in 3 s: Copper Bar 6/5, Tin Bar 9/7, Iron Bar 14/10. Schmelzer $25.000 ab Level 10, Trichter 200, Ablage 100.
**Affected systems:** Mines, Ores, Smelter, Balance

## D-029 – Ladegeschwindigkeit Verladeturm

**Source Question:** Q-023
**Decision:** 100 Einheiten pro Sekunde.
**Affected systems:** Garage, Loading, Balance

## D-030 – Verladeturm: nur mit Fahrer, schmelzbares Erz bleibt für den Schmelzer

**Source:** Felix, 2026-10-06 („a und b“)
**Decision:** Der Turm belädt nur, wenn der Spieler im Fahrzeug sitzt (ein nur geparktes Fahrzeug leert das Lager nicht; Anzeige „GET IN TO LOAD“). Solange ein Schmelzer gebaut ist, lädt der Turm kein schmelzbares Erz – es bleibt im Lager für den Schmelzer.
**Affected systems:** Loading, Smelter

## D-031 – Werte für Drills, Fahrzeuge und Förderbänder

**Source Question:** Q-020, Q-021, Q-024 (Felix, 2026-10-10)
**Decision:** Drills wie vorgeschlagen, aber MK3 mit 500 Erz/Min (25 Erz alle 3 s) und Puffer 2.500, damit er wie MK1/MK2 5 Minuten Produktion fasst (Felix: Hinweis übernehmen). Garage und Fahrzeuge wie vorgeschlagen. Förderband MK1 $15.000 ab Level 12, 120/min; MK2 und MK3 entfallen, bis es Schmelzer-Upgrades gibt. Weicht bewusst von docs/00 §18 ab (erster Conveyor ~Level 35).
**Affected systems:** Drill, Garage, Vehicles, Conveyors, Balance

## D-032 – Verfahren der Offline-Produktion (technischer Vorschlag, Veto möglich)

**Source:** docs/14 §7–16, docs/06 §50 (Verfahren nicht festgelegt)
**Decision:** Abwesenheit in Abschnitte zu 10 s (eine Elevator-Fahrt) teilen, je Abschnitt dieselben Regeln wie online mit Raten × Dauer; höchstens 360 Abschnitte. Lohn wird offline jede Minute wie online gezahlt (unbezahlte Worker pausieren). Fenster erst ab 60 s Abwesenheit, kürzere Reconnects werden still nachgerechnet.
**Affected systems:** Offline, Production, Workers, Smelter, Conveyors
## D-033 – Prestige-Reset-Liste (aus docs/12 §53–64 und D-012, von Felix bestätigt 2026-10-10)

**Source:** docs/12 §53–64, D-012
**Decision:** Zurückgesetzt: Geld, Level/XP, alle Gebäude inkl. Hütte/Büro (docs/12 §62: Startprogression wieder anbieten), Minen, Lager inkl. Inhalt und Upgrade, Elevator-Upgrade, Worker, Drills, Förderbänder, Schmelzer, Produktionspuffer, Rucksack-Inhalt, Fahrzeugladungen. Erhalten: Prestige-Zähler/Bonus, Firmenidentität (docs/12 §60), Spitzhacken, Rucksäcke, Fahrzeuge (eingelagert bis zur neuen Garage), Robux-Käufe, Einstellungen, Statistik. Prestige nur am Laptop, nicht im Handel oder Fahrzeug, Bestätigung in 2 Schritten mit 3 s Wartezeit.
**Affected systems:** Prestige, Data, Buildings, Vehicles, Trade

## D-034 – Prestige-Bonus

**Source Question:** Q-025 (Felix, 2026-10-10)
**Decision:** Je Prestige +10 % Verkaufsgeld (XP unverändert) und +5 % Mining Speed, Speed-Bonus höchstens +50 %; additiv.
**Affected systems:** Prestige, Selling, Mining, Balance

## D-035 – Inhaltskurve als Startwert

**Source Question:** Q-026 (Felix, 2026-10-10)
**Decision:** Minen 09–100, Erze und Barren nutzen die Kurve aus BalanceConfig.ContentCurve als Startwert; Feinschliff in der Balance-Phase. D-019 (+50 % je Mine) gilt nur bis Mine 08.
**Affected systems:** Ores, Mines, Recipes, Balance

## D-036 – Ausrüstung, Drills MK4–MK6, Upgrades als Startwert; Fahrzeughaus max. 6 Fahrzeuge

**Source Question:** Q-027 (Felix, 2026-10-10)
**Decision:** Werte aus Phase 12b gelten als Startwert. Das Fahrzeughaus wird größer und stellt höchstens 6 Fahrzeuge aus. Fahrzeugmodelle dürfen vorläufig sein, Feinschliff ganz am Ende.
**Affected systems:** Equipment, Drills, Upgrades, Vehicle Shop

## D-037 – Lager aus Palettenboxen, Kisten-Kauf, Ofen-Lager

**Source:** Felix, 2026-10-10 und 2026-10-13
**Decision:** Jede Kiste fasst 1.000 einer Materialsorte. Das Firmenlager wächst über gekaufte Kisten (Laptop): 1. Kiste $100, 2. $500, 3. $1.000, danach jeweils × 1,5; Hochregale mit 4 Paletten übereinander, ~30 Regale (128 Plätze). Ersetzt die Lager-Upgrades (D-022/D-036). Der Ofen hat ein Eingangs- und ein Ausgangslager mit je 4 Hochregalen (16 Kisten) und je ein Förderband (Lager → Eingang, Ausgang → Lager). Ein großes Lager hinter der Halle folgt später.
**Affected systems:** Storage, Smelter, Conveyors, Offline, Trade, Laptop, Data (v9)

## D-038 – Hallen-Layout von Hand, schwebende Schrift statt Schilder

**Source:** Felix, 2026-10-13
**Decision:** Alle Objekte der Halle sind einzeln gruppiert. Die Place-Datei enthält `Workspace.HallLayout` (Ausbau von Plot 1); Felix verschiebt darin frei, der Server übernimmt das Layout für alle Plots. Funktionsteile behalten ihre Namen. Förderband-Strecken und Fahrzeug-Stellplätze bleiben in `LayoutConfig`. Info-Anzeigen sind schwebende, freundliche Schrift statt Schilder.
**Affected systems:** World-Builder, Plot, Building, Storage, Smelter, Garage

## D-039 – Hallen-Leben als reine Client-Optik

**Source:** Felix, 2026-10-13 („es soll nicht so leer und tot wirken“)
**Decision:** Bewegung (Stapler, Lüfter, Rundumleuchten, Ofentrommel, Schnecke, LEDs) und dekorative Arbeiter laufen nur auf dem Client über Tags (AmbientTags), ohne Spiellogik und nur in Kameranähe. Die Objekte stecken in den Gebäuden und sind wie alles andere im HallLayout verschiebbar (Laufwege = unsichtbare Punkte P1…Pn).
**Affected systems:** World-Builder, Client

## D-040 – Kein Lohn während der Offline-Zeit

**Source:** Felix, 2026-10-16
**Decision:** Während der Offline-Zeit (max. 1 h) wird kein Worker-Lohn abgezogen; alle Worker arbeiten weiter. Online gilt der Lohn unverändert (jede Minute). Ändert D-032 (dort: Lohn auch offline).
**Affected systems:** OfflineSimulation, Offline-Fenster (Lohnzeile entfällt, da 0)

## D-041 – Erz geht direkt in den Elevator, keine Transport-Worker

**Source:** Felix, 2026-10-18 (Antwort auf Q-030: „D – es soll einfach immer direkt in den Elevator gehen, auch wenn nur ein Minenarbeiter da ist“)
**Decision:** Mining-Worker und Drills liefern ihr Erz direkt in den Elevator (soweit dort Platz ist); der Slot-Puffer bleibt als Rückstau. Transport-Worker entfallen: keine Neueinstellung mehr; vorhandene werden bei der Migration v9 → v10 entlassen und die Einstellungskosten voll erstattet. Worker-Preise bleiben unverändert (Q-032).
**Affected systems:** ProductionService, OfflineSimulation, WorkerService, WorkerRoles, Laptop (Employees), Data (v10)

## D-042 – Steilere, abschnittsweise XP-Kurve; Zielzeiten

**Source:** Felix, 2026-10-18 (Q-029: L10 nach 1 h, L25 nach 5 h, L50 nach 20 h, L100 nach 50 h aktiver Spielzeit; Q-031: steilere XP-Kurve)
**Decision:** Die Level-Kurve wird abschnittsweise (docs/11 §40) und nach den Zielzeiten per Simulation eingestellt. Die Erz-XP hängen nicht mehr an der Level-Kurve, sondern an einer festen Bezugskurve (= bisherige Kurve 100 × L^1,5), damit sie unverändert bleiben und die steilere Kurve wirkt.
**Affected systems:** Leveling, BalanceConfig, ContentCurve

## D-043 – Drill-Level am Laptop (Level 1–10)

**Source:** Felix, 2026-10-18 („man soll am Laptop nicht die MK-Stufen upgraden können, sondern einen externen Upgrader für den Drill, z. B. Drill MK1 – Lv 1–10“; ersetzt die erste Umsetzung, bei der das Upgrade die MK-Stufe erhöht hat)
**Decision:** Jeder Drill hat ein eigenes Level 1–10, das am Laptop (Employees, Slot-Karte des platzierten Drills) Stufe für Stufe gekauft wird. Die MK-Stufe ändert sich nur durch Kauf eines neuen Drills im Machine-Shop. Startwerte (`BalanceConfig.Drills`, TODO_BALANCE): +10 % Produktion je Level (Lv 10 = +90 %), Puffer wächst mit; Kosten Lv n → n+1 = Drill-Preis × 0,05 × 1,35^(n−1) (Felix 2026-10-18: „5%“ = Kostenanteil statt 20 %, damit ein voll aufgewerteter Drill etwa so viel kostet wie die nächste MK-Stufe; MK1 alle 9 Level ≈ $15.900 für 114 Erz/min, MK2 neu $25.000 für 120). Das zwischenzeitliche +5 % Produktion (45683f6) war ein Missverständnis und ist zurückgenommen. Das Level gehört zum Drill (bleibt beim Entfernen/Handeln erhalten).
**Affected systems:** DrillService, Drills, ProductionService, OfflineSimulation, TradeService, Laptop, DrillSlot-Fenster, Types

## D-044 – Mehr Drill-Stufen

**Source:** Felix, 2026-10-18 (Rückfrage „später mehr Drills“: „A“ = mehr Drill-Stufen; Upgrade am Laptop wie D-043)
**Decision:** Sechs neue Stufen (Level 18, 35, 58, 80, 90, 100) schließen die Lücken zwischen MK3–MK6 und reichen bis Level 100: insgesamt 12 Stufen. Preis ≈ 25.000 × Erzwert auf dem Level (Regel aus D-036), Leistung geometrisch zwischen den Nachbarn, Puffer = 5 Minuten Produktion (Startwerte). Die Anzeige-Nummer folgt der Reihenfolge (MK1–MK12); die IDs bleiben stabil (z. B. `drill_mk4` heißt jetzt „Drill MK5“). Am Laptop gibt es je Drill die Level 1–10 (D-043), keine MK-Stufen-Upgrades.
**Affected systems:** Drills, Machine-Shop, Laptop

## D-045 – Rare Drops und Mining Luck umgesetzt (Startwerte)

**Source:** Felix, 2026-10-18 („ja dann mach weiter“ auf den Vorschlag Rare Drops); Regeln aus docs/03 §7–8, docs/11 §18–21, D-006, D-007
**Decision:** Bei jedem erfolgreichen manuellen Hit würfelt der Server einen Rare Drop (nur Spieler, nie Worker/Drills/Offline). Ein Rare Event ist entweder „LUCKY DROP“ – der Hit bringt ×2 bis ×10 seiner Menge – oder „RARE DROP“ – genau 1 Erz aus den nächsten 1–4 Erzstufen (weiter = seltener). Der Drop darf die Rucksackkapazität einmalig überschreiten (D-006). Mining Luck: 10 Stufen, gekauft am Laptop in der App LUCK (Felix 2026-10-18: „Mining Luck in den Laptop verschieben“, vorher Equipment-Shop), je Stufe +15 % relative Chance. Startwerte (TODO_BALANCE): Grundchance 1 % je Hit, 15 % der Rare Events sind Rare Ore, Luck-Preis $5.000 × 3^(n−1), Luck-Stufe n ab Mining Level 5n. Luck bleibt bei Prestige erhalten (Equipment).
**Affected systems:** MiningService, RareDropLogic, BalanceConfig, ShopService, ShopController, MiningController, HudController, SoundController, Data (v11)

## D-046 – Verladeturm nie Engpass, Spätspiel-Preise teurer, keine neuen Fahrzeuge

**Source:** Felix, 2026-10-18 („Fahrzeuge brauchst du nicht erstellen, ich suche später welche raus, die du einfach einfügst; der Verladeturm soll nie ein Engpass sein, mach ihn deutlich schneller; die Preise sollen später sowieso sehr teuer sein“)
**Decision:** Der Verladeturm füllt jedes Fahrzeug in höchstens `Loading.FullLoadSeconds` (4 s; Rate = Kapazität / 4 s, mindestens 100/s aus D-029). Alle Kaufpreise mit Mindest-Level über 40 (Minen, Spitzhacken, Rucksäcke, Drills, Fahrzeuge, Elevator-Stufen) steigen zentral um × 1,15 je Level darüber (`ContentCurve.latePrice`, Level 100 ≈ × 4.400). Weil die Automation mit schnellem Laden deutlich mehr verkauft, wurde die XP-Kurve neu per Simulation eingestellt (Abschnitt bis L50: Exponent 6,9). Neue Fahrzeuge kommen später mit Felix' Modellen. Felix 2026-10-18: L100 (≈ 50 h) ist wichtiger als L50 – die Kurve bleibt so (L50 ≈ 15 h).
**Affected systems:** LoadingService, BalanceConfig (Loading, ContentCurve, Leveling), ContentCurve, Pickaxes, Backpacks, Drills, Vehicles, Upgrades, Mines

## D-047 – Großes Lager hinter der Halle zurückgestellt

**Source:** Felix, 2026-10-18 („großes Lager vergessen wir erst mal, darüber denke ich ganz am Ende noch mal nach“)
**Decision:** Das große Lager hinter der Halle wird vorerst nicht gebaut; Entscheidung ganz am Ende. Als Nächstes liefert Felix Fahrzeugmodelle in der Reihenfolge, wie sie preislich und kapazitätsmäßig aufsteigen sollen.
**Affected systems:** –

## D-048 – Neue Fahrzeugreihe aus Felix' Modellen, Lastzüge mit echten Anhängern

**Source:** Felix, 2026-10-18 (6 Creator-Store-Modelle in Preis-/Größenreihenfolge; „1.a ja dann müssen wir umbauen, plane bitte schon mal“; „die alten Autos komplett entfernen, im Autohaus sollen nur die kleinen Autos ausgestellt werden, später kommen noch mehr dazu, viele davon auch nur Spaß-Autos“)
**Decision:** Karosserien kommen aus `ServerStorage.Vendor.VehicleBodies` (vorbereitet mit `tools/PrepareVehicleBodies.luau`: ohne Skripte, Logos, Nummernschild-Bilder), gefahren wird weiter mit A-Chassis. IDs bleiben: `vehicle_pickup` = Pickup, `vehicle_van` = Cargo Van, `vehicle_boxtruck` = High-Roof Van, `vehicle_truck` = Box Truck, `vehicle_hauler` = Tipper Road Train (FH 540), neu `vehicle_roadtrain` = Grain Road Train (Scania). Die beiden Lastzüge bekommen echte Anhänger (Plan `PLANS/ROAD_TRAINS.md`) und sind bis dahin „Coming soon“. Im Autohaus stehen nur Pickup, Cargo Van und High-Roof Van. Geschlossene Aufbauten werden übers Dach beladen.
**Affected systems:** Vehicles, VehicleModelBuilder, VehicleShopBuilder, ShopService, ShopController, LoadingService, DevService

## D-049 – HallLayout deckungsgleich mit Plot 1, Studio-Inhalte automatisch sichern

**Source:** Felix, 2026-10-19 („die eine Halle ist falsch gedreht“; „sichere danach automatisch alles im repo“)
**Decision:** `Workspace.HallLayout` liegt jetzt genau auf Plot 1 (LayoutOrigin = Plot-1-CFrame), damit Studio-Ansicht, World Preview und Spiel übereinstimmen. Im Spiel ändert sich nichts (Kopie relativ zum LayoutOrigin). Neue Objekte gehören immer in einen Ordner im HallLayout, nie lose in den Workspace. Nach jeder Änderung an Studio-only-Inhalten (HallLayout, A-Chassis, VehicleBodies) werden sie ohne Rückfrage nach `assets/` exportiert, rückgeprüft und gepusht.
**Affected systems:** HallLayout, World Preview, assets/

## D-050 – Lastzüge: Verladespur am grünen Häuschen, ~60 % Tempo

**Source:** Felix, 2026-10-19 („mach die Verladezone dahin, wo die grüne Hütte vor der Tür ist“; 60 % Geschwindigkeit: „ja“)
**Decision:** Die Durchfahr-Verladespur der Lastzüge kommt an die Stelle des grünen Häuschens vor der Halle (genaues Objekt wird bei T3 bestätigt). Lastzüge fahren etwa 60 % so schnell wie die kleinen Fahrzeuge (TODO_BALANCE bei der Feinabstimmung).
**Affected systems:** Vehicles, Verladespur (T3), PLANS/ROAD_TRAINS.md

## D-051 – Keine Hintergrundmusik

**Source:** Felix, 2026-10-19 („entferne bitte die Musik aus dem Spiel“)
**Decision:** Hintergrundmusik aus (`AmbienceConfig.Music.Enabled = false`). Umgebungsgeräusche, Maschinen- und Ereignis-Sounds bleiben. Die Playlist bleibt in der Config, falls Musik später wieder gewünscht ist.
**Affected systems:** SoundController, AmbienceConfig

## D-052 – Durchfahr-Verladestraße mit einem Rüssel

**Source:** Felix, 2026-10-19 (Skizzen; „Verladestraße, durch die man mit den großen LKWs einfach durchfahren kann … den Verladeturm kannst du gerne komplett umbauen, außerdem muss es nur noch einen Verladerüssel geben“; Antworten: Richtung ja, Verkauf in der Stadt, neue Straßenkurve neben dem Grundstück, alter Turm wird aufbewahrt)
**Decision:** Einfahrt über eine neue Straße neben dem Grundstück (Abzweig von der Zufahrt, zwei weite Kurven) durch ein Zauntor und eine Öffnung in der linken Hallenwand, geradeaus unter dem einen Verladerüssel durch, Rechtskurve, Ausfahrt durch das Rolltor, weiter zum Verkauf in der Stadt. Der Turm steht hinter der Spur, ein Portal trägt den Rüssel über die Spur. Die zwei Stellplätze zum Ausparken liegen vor dem Rüssel mit Front in Fahrtrichtung. Ersetzt den Ort aus D-050 (grüne Hütte). Felix' Kopie des alten Turms liegt in `ServerStorage.Archive.OldLoadingTower`.
**Affected systems:** GarageTemplate, LoadingService, HallTemplates, PlotExterior, PlotBuilder, EnvironmentBuilder, LayoutConfig, HallLayout (Place)

## D-053 – Lastzug mit echten Anhängern (Scania)

**Source:** Felix, 2026-10-19 („weiter“ – Freigabe Lastzug-Schritt 1; 60 % Tempo: „ja“)
**Decision:** Der Grain Road Train (`vehicle_roadtrain`) besteht aus der Zugmaschine (A-Chassis) und drei eigenen Physik-Modellen (Auflieger, Dolly, zweiter Auflieger) mit frei drehenden Rädern und Kugelgelenk-Kupplungen (Knicken bis 75°, Kippen bis 12°). Lastzüge stehen nicht in der Halle, sondern auf der Zufahrt neben dem Grundstück (eigener Platz, höchstens einer). Beladen Anhänger für Anhänger: Jeder Auflieger trägt die Hälfte, der vordere wird zuerst voll. Tempo per A-Chassis-Limiter 60 km/h (TODO_BALANCE). Im Autohaus bleibt er „Coming soon“, bis Felix ihn gefahren hat.
**Affected systems:** TrailerBuilder, VehicleService, LoadingService, DevService, Vehicles, Place (VehicleBodies, AChassis.Tunes)

## D-054 – Rostiger Pickup als Startauto (500 $), verdunkelte Scheiben bei allen Fahrzeugen

**Source:** Felix, 2026-10-21 („das Auto … umbauen, es muss mehr ranzig und verrostet aussehen, es soll das Starterauto werden, das man für 500 $ im Shop bekommt, der Lack soll an manchen Stellen schon abplatzen; außerdem merk dir: alle Fahrzeuge sollen verdunkelte Scheiben haben“)
**Decision:** `vehicle_pickup` bleibt das erste Fahrzeug (Level 7 wie die Garage), kostet 500 $. Optik: verblasster cremeweißer Lack mit abgeplatzten Stellen (eigene kachelbare Textur `assets/textures/rusty_pickup_paint.png`, erzeugt mit `tools/gen_rusty_paint.py`, hochgeladen als `rbxassetid://81833308405600`, MaterialVariant `RustyPickupPaint` über Rojo in `MaterialService`); Stoßstangen, Felgen, Spiegel, Kühlergrill rostbraun. Alle Fahrzeugscheiben sind undurchsichtig dunkel (Attribut `Window = true` an den Scheibenteilen); der Scania bekam eine fehlende Frontscheibe. Gilt auch für alle künftigen Fahrzeuge.
**Affected systems:** Vehicles, Place (VehicleBodies), MaterialService, default.project.json

## D-055 – Jedes Fahrzeug nur einmal

**Source:** Felix, 2026-10-21 („man soll ein Auto nur einmal besitzen können“)
**Decision:** Jeder Fahrzeugtyp kann nur einmal besessen werden. Das Autohaus prüft das bereits serverseitig (`ShopService.buyVehicle`, Fehler ALREADY_DONE) und zeigt „Owned“; jetzt verweigern auch die Dev-Kommandos `GiveVehicle`/`GiveAllVehicles` doppelte Typen.
**Affected systems:** ShopService, DevService

## D-056 – Grüner Verkaufskreis statt Verkaufsgebäude

**Source:** Felix, 2026-10-21 („mach den Sell-Shop weg und mach einfach in der Mitte den Brunnen und die Bäume weg und einen großen grünen Kreis; wenn man da durchfährt, verkauft man automatisch, ohne dass ein Fenster aufgeht“)
**Decision:** Verkaufsgebäude, Tresen und Verkaufsfenster entfallen. In der Insel des Kreisverkehrs (Brunnen, Beete mit Bäumen, Bänke und Laternen entfernt, Insel flach und befahrbar) liegt ein grüner Kreis (Radius 36, `LayoutConfig.SellCircle`). Fährt man mit Ladung hindurch, wird die ganze Fahrzeugladung sofort verkauft; zu Fuß wird der Rucksack verkauft (damit Rucksack-Verkauf weiter möglich ist – Annahme, von Felix zu bestätigen). Rückmeldung nur als kurze Einblendung „SOLD +$… +… Mining XP“. Ersetzt den Fahrzeug-Verkauf mit Bestätigung (docs/07 §25/§31).
**Affected systems:** SellingService, SellingBuilder, SellController, EnvironmentBuilder, LayoutConfig, Remotes

## D-057 – Neue Gestaltung der Map-Mitte

**Source:** Felix, 2026-10-22 („überarbeite bitte die gesamte Mitte, sie muss viel schöner und einladender aussehen, außerdem ist nicht ein großer Parkplatz da; so ähnlich wie im Bild im Plan; die echte Mitte der Map soll immer noch der Sell-Button sein“)
**Decision:** Neuer Baustein `World/CenterBuilder.luau` nach CENTRAL_AREA_REFERENCE.png: Wiese statt grauer Pflasterfläche, Holzzaun am Platzrand, Pflaster-Promenade um den Kreisverkehr mit Blumenbeeten, Bänken und Laternen, Gehwege mit Laternen und Baumalleen entlang der Straßen, ein großer Parkplatz (3 gestaffelte Doppelreihen mit Baum-Inseln und Laternen, „P“-Schild) im freien Sektor zwischen den Straßen zu Plot 4 und 5, Parkplätze vor allen drei Shops, Park mit Teich (Sandufer, Steine, Schilf, Bänke), Garten mit Glas-Pavillon, Picknicktischen und Blumenbeeten, viele Bäume, Büsche, Blumen und Felsen. Die drei Shops stehen jetzt mittig zwischen den Straßen, parallel zu ihrem Sektor, mit Vorplatz und Parkplatz davor (`SectorAngle`, neue Offsets). Der grüne Verkaufskreis bleibt genau in der Map-Mitte. Alle Werte in `LayoutConfig.Center` (TODO_LAYOUT).
**Affected systems:** CenterBuilder, EnvironmentBuilder (alte Platzdeko entfernt), PlotService, LayoutConfig, Equipment-/Machine-/VehicleShopBuilder

## D-058 – LKW-Laden außerhalb der Mitte

**Source:** Felix, 2026-10-22 („wir brauchen einen LKW-Laden, der etwas außerhalb der Mitte ist; er soll genug Platz haben, um alle LKWs auszustellen, und noch 2 extra Plätze vielleicht“)
**Decision:** Neuer Shop „TRUCKS“ (`World/TruckShopBuilder.luau`, ShopId `truck`) hinter dem großen Parkplatz, außerhalb des Platzzauns (Sektor zwischen den Straßen zu Plot 4 und 5), Eingang zur Mitte, Zufahrt zum großen Parkplatz durch eine Lücke im Zaun. Halle 112 × 132 mit Glasfront, zwei offenen Toren, fünf Stellplätzen: Box Truck, Tipper Road Train und Grain Road Train mit allen Anhängern ausgestellt, zwei Plätze „Coming soon“. LKW (Definition `Dealer = "truck"`) werden nur noch dort verkauft; das Autohaus zeigt nur Pickup, Cargo Van und High-Roof Van.
**Affected systems:** TruckShopBuilder, ShopService, ShopController, Strings, Vehicles, LayoutConfig, EnvironmentBuilder, CenterBuilder

## D-059 – Größerer Kreisel, LKW-Laden näher an der Mitte

**Source:** Felix, 2026-10-25 („die Mitte sieht schon sehr gut aus; der LKW-Shop soll doch näher an der Mitte sein, so nah es geht ohne Kollision mit den Straßen; der Kreisel muss größer werden … auf die Breite des aktuellen Bürgersteiges, vielleicht sogar etwas mehr, damit man mit den großen LKWs den Kreisel fahren kann“)
**Decision:** Kreisel-Fahrbahn 40–86 statt 40–64 (46 statt 24 breit = alte Fahrbahn + Promenade + 4). Promenade 86–104, alles andere rückt mit nach außen (Shops +22 Studs). LKW-Laden steht jetzt im Sektor zwischen den Straßen zu Plot 4 und 5 so weit innen, wie die Halle zwischen die Straßen passt (Front bei r ≈ 151, ≈ 8 Studs Abstand zum Gehweg), mit kurzer Zufahrt direkt zur Promenade; die Halle ragt hinten über den Zaun. Dafür zog der große Parkplatz in den Sektor zwischen Plot 5 und 6 (die Hütte dort weiter nach außen), der Garten mit Pavillon liegt jetzt hinter dem Teich.
**Affected systems:** LayoutConfig (RoundaboutOuter, Center, TruckShop, Shop-Offsets, Cabins), CenterBuilder, TruckShopBuilder, EnvironmentBuilder

## D-060 – Pickaxe- und Drill-Shop größer und einladender

**Source:** Felix, 2026-10-22/25 („der Pickaxe- und Drill-Shop muss auch größer und einladender wirken … fang erst mal an, verbessern können wir immer noch“; „mach weiter“)
**Decision:** Equipment-Shop 64 × 22 × 44 (vorher 40 × 16 × 30), Machine-Shop 72 × 24 × 54 (vorher 52 × 18 × 40), beide etwas weiter außen, damit die Parkplätze davor Platz haben. Neuer Baustein `World/ShopDecor.luau` (gestreifte Markisen, beleuchtete Dachschilder in runder Schrift, Fahnen, Pflanzkübel, Podeste mit Spot). Equipment: große Schaufenster mit blau-weißen Markisen, Dachschild „PICKAXES“, Riesen-Spitzhacke auf dem Dach, Teppich und drei Podeste mit den besten Spitzhacken, Bank und Pflanzen vor der Tür, mehr Licht. Machine: breiteres Tor (28 × 16), Dachschild „DRILLS & MACHINES“, orange-schwarzes Vordach, Fassadenstrahler, Fahnen, Pflanzen und ein Drill auf beleuchtetem Podest vor dem Shop.
**Affected systems:** EquipmentShopBuilder, MachineShopBuilder, ShopDecor, LayoutConfig

## D-061 – Lastzüge fahren frei durch den Kreisel

**Source:** Felix, 2026-10-25 („… damit man mit den großen LKWs den Kreisel fahren kann“), Prüfung durch Claude nach D-059/D-060
**Decision:** Schleppkurven-Simulation (`tools/roundabout_sweep.py`, echte Achs- und Kupplungsmaße aus `assets/VehicleBodies.rbxm`, alle 6 Einfahrten, rechts/geradeaus/links, Fahrlinien r = 64/72/80) zeigte: Die Fahrbahn 40–86 reicht (innerste Anhängerkante r ≈ 45), aber beim Ein- und Ausfahren ziehen die Anhänger über Promenade und Gehweg und trafen Bänke, Blumenkästen und Laternen an jeder Einmündung. Deshalb:
- Promenade: statt Deko rundum je Sektor eine Sitzecke in der Sektormitte am äußeren Rand (2 Bänke mit Durchgang in der Mitte, 2 Laternen, 2 Blumenbeete auf der Wiese dahinter); im Sektor des LKW-Ladens keine, dort liegt die Zufahrt.
- Gehweg-Laternen erst ab r = 149 (Promenade + 45), Alleebäume ab r = 124 (Promenade + 20).
- Zufahrt zum LKW-Laden reicht jetzt bis an den Kreisverkehr (vorher endete sie 8 Studs vor der Promenade, eine Bank stand mitten in der Einfahrt); Deko bleibt aus dem Korridor.
- Dritte Holzhütte stand mit der Veranda 5 Studs auf der Straße zu Plot 2 → nach (-80, -178) verschoben.
Ergebnis mit den echten Teilen (`tools/topdown`): keine Berührung, knappster Abstand 1,5 Studs.
**Affected systems:** LayoutConfig (Center.RestSpot*, SidewalkLampStart, AlleyStart, Cabins), CenterBuilder, TruckShopBuilder, tools/roundabout_sweep.py, tools/topdown

## D-062 – Pickaxe-, Drill-Shop und Autohaus nochmals größer

**Source:** Felix, 2026-10-26 („mach den Pickaxe- und Drill-Shop und auch den normalen Autoladen etwas größer“)
**Decision:** Alle drei rund 25 % größer, Front bleibt an derselben Stelle (Parkplätze und Promenade unverändert), die Hallen wachsen nach hinten: Equipment-Shop 80 × 24 × 55 (vorher 64 × 22 × 44), Machine-Shop 90 × 26 × 68 (vorher 72 × 24 × 54), Autohaus 112 × 24 × 85 (vorher 90 × 22 × 68). Drehteller im Autohaus wachsen mit der Halle mit. Abstand zu den Straßen bleibt ≥ 22 Studs von der Straßenmitte, nichts überschneidet sich (Draufsicht-Prüfung).
**Affected systems:** LayoutConfig (EquipmentShop, MachineShop, VehicleShop), VehicleShopBuilder

## D-063 – Läden innen wie echte Geschäfte

**Source:** Felix, 2026-10-26 („versuch jetzt noch mal alle Läden von innen zu überarbeiten, orientier dich an echten Läden vom Innenaufbau und allem, und überarbeite die kleinen Details“)
**Decision:** Neuer Baukasten `World/ShopInterior.luau` (Gondelregale, Wandregale, Kassen mit Laufband, Schreibtische, Bürostühle, Sessel, Sofa, Kaffee-Ecke, Prospektständer, Hängeschilder, Poster, Uhr, Notausgang-Schild, Diebstahlsicherung, Körbe, Puppen, Helme, Schlüsselkasten, Fernseher, Lichtraster, Reifenstapel, Türen).
- **Pickaxe-Shop:** Eingang mit Diebstahlsicherung und Körben, zwei Kassen mit Warteschlange (Shop-Prompt an Kasse 1), Neuheiten-Podeste, drei Gangregale (Tools/Safety/Lights) mit Helmen, Rucksack-Abteilung mit Puppen und Tisch, große Spitzhacken-Wand mit Namensschildern und Spots, Probier-Fels, Personaltür, Poster, Uhr, Rasterdecke.
- **Drill-Shop:** Stufen 4–6 auf Podesten im Showroom, zwei Verkaufsplätze, Wartebereich mit Sesseln, Kaffee und TV, Ersatzteiltheke mit Regal, Servicebereich mit Hebebühne, Hallenstrahler-Raster.
- **Autohaus:** Empfang am Eingang, vier Verkaufsplätze (Sales/Financing), Übergabezone, Lounge mit Kaffee, TV, Sesseln und Kinderecke, Schlüsselkasten, Prospekte, Deckenlichter.
- **LKW-Laden:** Kundenzone hinten mit drei Verkaufsplätzen, Lounge, Ersatzteiltheke mit Regal, Reifenstapel und Poster an den Seiten. Die fünf Stellplätze, auch die zwei freien, bleiben frei.
- **Kleine Korrekturen:** Gangmarkierungen und freie Stellflächen im LKW-Laden enden vor der Kundenzone, Ausstellungs-Spitzhacken größer.
**Affected systems:** ShopInterior, EquipmentShopBuilder, MachineShopBuilder, VehicleShopBuilder, TruckShopBuilder

## D-064 – Shop-Parkplätze an die Straßen angebunden, große Lücken

**Source:** Felix, 2026-10-27 („die kleinen Parkplätze vor den Läden sind nicht an die Straße angebunden, die Deko davor muss weg und die Parkplätze minimal größer, sodass nach dem Bürgersteig direkt der Parkplatz anfängt; außerdem sind die Parklücken viel zu klein … angemessene Größe für die im Spiel fahrbaren Autos“)
**Decision:** Die Parkplätze vor den drei Shops reichen jetzt von Gehweg zu Gehweg (an beide Straßen angebunden) und von der Promenade bis zum Vorplatz des Shops. Bäume, Laternen-Inseln, Bänke und Beete auf und vor der Fläche sind entfernt. Pro Shop eine Reihe mit 6 Lücken à 12 × 24 Studs vor dem Shop, davor eine breite Fahrgasse quer zwischen den Straßen. Der große Parkplatz nutzt dieselbe Lückengröße (2 Doppelreihen). Maße in `LayoutConfig.Center` (StallWidth, StallDepth, LotAisle).
**Affected systems:** CenterBuilder, LayoutConfig

## D-065 – Parkplätze: Lücken 13 × 29, exakte Ränder, Einfahrten

**Source:** Nachprüfung von D-064 gegen Felix' Wunsch vom 2026-10-27 („angemessene Größe für die im Spiel fahrbaren Autos“, „nach dem Bürgersteig direkt der Parkplatz“, „an die Straße angebunden“)
**Decision:** Lücken 13 × 29 Studs statt 12 × 24, weil High-Roof Van (9,7 × 26,4) und Cargo Van (9,8 × 25,3) nicht in 24 Studs passten. Die Parkplatzränder liegen exakt an der Gehweg-Innenkante (rechtwinklige Dreiecke statt schräger Streifen, die unter Shop-Fronten, Fahnen und eine Laterne ragten); je Seite eine Einfahrt über den Gehweg auf Höhe der Fahrgasse. Großer Parkplatz neu als zwei Module (Fahrgasse mit Lücken beidseitig), damit er mit den tieferen Lücken in den Zaun passt; Hütten bleiben frei. Pylon des Autohauses und Schau-Drill des Drill-Shops stehen jetzt auf dem Vorplatz statt auf dem Parkplatz.
**Affected systems:** CenterBuilder, LayoutConfig, VehicleShopBuilder, MachineShopBuilder, tools/topdown (WedgePart in Draufsicht)

## D-066 – Map bleibt im Code, Vorschau automatisch

**Source:** Felix, 2026-10-27 („ist es dumm, die Map wirklich direkt in der Entwicklerumgebung zu bauen … ich finde es etwas nervig“; Vorschlag automatische Vorschau: „ja kannst du machen“)
**Decision:** Die Welt wird weiter per Code gebaut (6 gleiche Plots, schnelle Umbauten, Versionskontrolle); Hand-Deko geht über Layouts wie das HallLayout. Das Plugin „Idle Miner Preview“ baut die Vorschau jetzt automatisch: beim Öffnen von Studio und neu, sobald neuer Code in `ServerScriptService.World` oder `ReplicatedStorage.Shared` ankommt (1,5 s Ruhe abgewartet). Der Knopf „World Preview“ schaltet die automatische Vorschau an/aus; die Einstellung bleibt über Neustarts erhalten.
**Affected systems:** plugin/EditPreview.server.luau, README

## D-067 – Großer Parkplatz an die Straßen angebunden

**Source:** Felix, 2026-10-27 („ja überarbeite ihn auch“, auf die Frage, ob der große Parkplatz wie die Shop-Parkplätze an die Straße angebunden werden soll)
**Decision:** Jede Fahrgasse der beiden Module läuft als Zufahrt (12 Studs breit, gestrichelte Mittellinie) seitlich bis an die Gehwegkante beider Nachbarstraßen, mit Einfahrt über den Gehweg. Eine Seite entfällt nur, wenn eine Hütte im Weg stünde (derzeit keine). Parkplatz, Zufahrten und Einfahrten werden vor Promenade, Laternen, Zaun und Bäumen belegt; Gehweg-Laternen stehen nicht mehr auf Einfahrten.
**Affected systems:** CenterBuilder (`bigLotLayout`, `drivewaysAt`, `sidewalks`)

## D-068 – LKW-Laden: Tresen vorne, Spawn auf der Zufahrt, Zufahrt wie eine Straße

**Source:** Felix, 2026-10-27 („im Truck-Shop muss der Verkaufstresen und der Rest vor den LKWs stehen … nur einen Verkaufstresen; nach dem Kauf sollen die LKWs auf dem kleinen Weg vor dem Laden spawnen, dafür muss der Weg etwas länger werden; der Weg ist komisch an den Kreisel angebunden, mach es wie die anderen Straßen und rechts und links eine kleine Ausschwenkkurve an die Ausfahrt“)
**Decision:** Halle 22 Studs tiefer (154) mit Kundenzone vorne: ein Verkaufstresen mittig vor den Stellplätzen (Shop-Prompt), Lounge und Kaffee vorne; die hintere Kundenzone (3 Schreibtische, Ersatzteiltheke) entfällt. Laden weiter außen (Offset 175,3/211,7), Zufahrt dadurch ~118 Studs lang und 28 breit wie die anderen Straßen, gleiche Höhe und Markierungen, runde Ausrundungen (Radius 14) in den Kreisel, Ausschwenkkurven (Radius 8) am Vorplatz (neuer Baustein `World/RoadFillet.luau`). Ein gekaufter LKW bekommt sofort seinen Stellplatz und steht auf der Zufahrt, Front 4 Studs vor dem Kreisel (`VehicleService.SpawnPurchased`, `TruckShopBuilder.spawnCFrame`). Dev-Kommando `SpawnAtTruckShop`.
**Affected systems:** TruckShopBuilder, RoadFillet, VehicleService, ShopService, DevService, LayoutConfig, CenterBuilder
**Nachtrag 0.52.1 (Prüfung):** Vor dem Spawn wird geprüft, ob auf der Zufahrt schon ein Fahrzeug steht (`VehicleService.IsAreaFree`, `TruckShopBuilder.spawnArea`); dann bleibt der LKW in der Garage statt ineinander zu spawnen. Meldung nach dem Kauf passt jetzt (`TRUCK_PURCHASED`: steht vor dem LKW-Laden; sonst wie bisher Garage). Halle hält 8 Studs Abstand zu Bäumen (eine Kiefernkrone ragte 0,6 Studs durch die Seitenwand).

## D-069 – Drill-Shop breiter und tiefer, Kasse rechts am Eingang

**Source:** Felix, 2026-10-27 („erweitere bitte den Drill-Shop auch an den Seiten und hinten um eine Baumbreite ungefähr … außerdem soll direkt, wenn man reingeht, rechts die Kasse sein“)
**Decision:** Machine-Shop 110 × 26 × 78 (vorher 90 × 26 × 68): je 10 Studs pro Seite und hinten, die Front bleibt stehen. Kasse direkt rechts neben dem Tor, Bedienseite zum Eingang. Bäume halten jetzt zu allen drei Shops 8 Studs Abstand (Kronen ragten sonst in die Wände). Abstand zur Straßenmitte weiterhin 26,7 Studs (Straße 14 + Gehweg 5).
**Affected systems:** LayoutConfig, MachineShopBuilder, CenterBuilder

## D-070 – Podium-Ansicht beim Einkaufen

**Source:** Felix, 2026-10-27 (Idee mit Beispielbild: leeres Podium im Shop, an der Kasse „Kaufen“ → Kamera aufs Podium, unten kleines Menü zum Weiterblättern; Antworten: alle Shops außer LKW-Laden, altes Listenfenster ersetzen, kein Robux-Knopf vorerst, Blättern mit D/E vor und A/Q zurück, durch alle Stufen blättern)
**Decision:** Schritt 1 im Pickaxe-Shop: leeres, beleuchtetes Podium („ShowcaseSpot“, „ShowcaseCamera“) im Eingangsbereich. Die Kasse öffnet statt der Liste die Podium-Ansicht: Kamera fährt zum Podium, das Item dreht sich, die eigene Figur ist ausgeblendet, Laufen und Prompts sind aus. Unten eine Leiste mit ‹/›, Name, Werten, Stufe x/y, Level-Hinweis und Kaufen/Ausrüsten-Knopf; oben Reiter (Pickaxes/Backpacks) und „Close“. Tasten: D/E/→ weiter, A/Q/← zurück, X/Backspace schließen (Esc öffnet bei Roblox das Menü). Modelle für die Ansicht kommen aus `World/ShowcaseItems.luau` (ReplicatedStorage.ShowcaseModels). Danach Drill-Shop und Autohaus, LKW-Laden behält die Liste.
**Nachtrag 2026-10-27 (Felix):** Die drei Gangregale hinter dem Podium sind entfernt; das Podium steht jetzt mitten im Laden und ist eine Marmorsäule (Stufe, Sockel, kannelierter Schaft, Abdeckplatte, goldene Zierringe) statt eines leuchtenden Podests, beleuchtet nur von einem Deckenstrahler.
**Nachtrag 2 (Felix 2026-10-27):** Statt zwei Supermarktkassen ein kleiner Holztresen rechts vom Eingang mit Kasse, Klingel, Mini-Spitzhacke, Helm und Pflanze; dahinter ein Verkäufer (Roblox-Figur, `ShopInterior.clerk`). Der Shop-Prompt sitzt auf der Kundenseite des Tresens.
**Affected systems:** ShopController, EquipmentShopBuilder, ShowcaseItems, ShopService, ShopInterior
**Nachtrag 0.55.3 (Felix 2026-10-28, in Studio entfernt und übernommen):** Riesen-Spitzhacke auf dem Dach, blaue Fahne vor der Tür und die Spitzhacke im Probierfels entfallen; weiße Fahne, Fels und „TRY IT!“-Schild bleiben.
**Nachtrag 0.53.1:** Setzt man die Figur während der Podium-Ansicht zurück (Esc → Reset), schließt die Ansicht automatisch; vorher blieben Kamera und Steuerung gesperrt.

## D-071 – 25 Spitzhacken aus Felix' Pickaxe-Pack

**Source:** Felix, 2026-10-27 („in Roblox_Pickaxe_Pack_V1 … das sind die neuen Spitzhacken“; Vorschläge mit „jo“ bestätigt: alle 25 werden Stufen und ersetzen die alten, Werte zwischen den bestätigten Ankern verteilt und als TODO_BALANCE markiert, englische Namen; Import der Modelle durch Felix)
**Decision:** Die 25 Modelle liegen als Vorlagen in `ServerStorage.Vendor.Pickaxes` (Name = ID, Pivot = Unterkante Mitte, Kopf oben, Farben und Materialien aus dem Manifest, leuchtende Teile Neon mit Attribut `FX`, beidseitig gerendert). Stufen in Pack-Reihenfolge: Standard, Copper, Iron, Gold, Obsidian, Raw Diamond, Nature, Fire, Ice, Electric, Light, Poison, Shadow, Blood, Ghost, Inferno, Rune, Cosmic, Sapphire, Amethyst, Ice Titan, Royal, Crystal King, Shadow King, Primal King. Die bisherigen Werte bleiben als Anker auf den Stufen 1, 3, 4, 6, 9, 12, 15, 19, 23 (Level, Preis, Power, Speed unverändert); die anderen Stufen sind dazwischen verteilt (TODO_BALANCE). Gekaufte/ausgerüstete alte Hacken werden beim Laden auf die Stufe mit denselben Werten umgeschrieben (Datenschema v12): basic→standard, iron→iron, steel→gold, reinforced→raw_diamond, industrial→ice, titanium→poison, carbide→ghost, diamond→sapphire, star_metal→crystal_king. Werkzeug in der Hand, Podium-Ansicht und Spitzhacken-Wand (zwei Reihen) nutzen die Vorlagen; fehlt eine Vorlage, wird der alte Platzhalter aus Parts gebaut.
**Affected systems:** Pickaxes, DataSchema, PickaxeModels (neu), ToolBuilder, ShowcaseItems, EquipmentShopBuilder, assets/Pickaxes.rbxm

## D-072 – Autohaus: Tresen vorne mittig, großer Drehteller für die Kaufansicht

**Source:** Felix, 2026-10-28 („den Pickaxe-Shop lassen wir erst mal so, wir machen mit dem Autohaus weiter: Verkaufstresen mittig vorne beim Eingang, dahinter ein großer Drehteller, bei dem man mit demselben System wie im Pickaxe-Shop Autos kaufen kann“)
**Decision:** Verkaufstresen 14 Studs breit mittig 10 Studs hinter dem Eingang, mit Verkäufer, Bildschirm, Schlüsselablage, Pflanze und Hängeschild „WELCOME · BUY HERE“; Prompt auf der Kundenseite. Der alte Tresen hinten rechts und der Empfang vorne links entfallen. Dahinter ein großer Drehteller (Radius 16, Riffelblech mit rotem Leuchtring, drei Deckenstrahler), leer wie das Podium im Pickaxe-Shop. Die Kasse öffnet die Podium-Ansicht (D-070): Kamera vor dem Tresen erhöht, das gewählte Auto dreht sich auf dem Teller, Blättern mit D/E und A/Q durch alle Autohaus-Fahrzeuge (Pickup, Cargo Van, High-Roof Van; LKW bleiben im LKW-Laden). Die drei Ausstellungsfahrzeuge stehen jetzt links und rechts vorne und rechts hinten.
**Affected systems:** VehicleShopBuilder, ShowcaseItems (Ordner `vehicle`)
**Nachtrag 0.55.1 (Felix 2026-10-28, „ich habe ein paar Sachen entfernt, speicher das bitte so, und hinten in der Mitte soll noch ein Ausstellungsteller sein“):** Übernommen aus Felix' Änderungen in Studio: die 4 Verkaufsschreibtische mit Stühlen und die Übergabezone (Teppich, Schrift, Pfosten) entfallen; die beiden Pflanzen stehen an den Seitenwänden; Bildschirm und Schlüsselablage am Tresen wie von Felix gedreht. Hängeschilder (Sales, Financing, Delivery) bleiben. Neu: großer Ausstellungsteller (30 Studs) hinten mittig mit dem Box Truck als Blickfang, Infotafel „BOX TRUCK · AT TRUCK SHOP“ (im Autohaus nicht kaufbar).
**Nachtrag 0.55.2 (Felix 2026-10-28, „lass es erst mal leer, wir platzieren später was rein“):** Der Teller hinten mittig bleibt leer (ohne Fahrzeug und Infotafel).

## D-073 – Großer Parkplatz: eine Fläche mit zwei großen Einfahrten

**Source:** Felix, 2026-10-28 („mach bitte die zwei einzelnen Parkplätze zu einem großen mit zwei großen Einfahrten“)
**Decision:** Statt zwei Modulen mit Grüninseln und vier schmalen Zufahrten (D-067) eine zusammenhängende Asphaltfläche: parallel zu beiden Gehwegen mit 8 Studs Grünstreifen, außen dem Zaunbogen folgend (mind. 6 Studs Abstand), die Hütte bleibt ausgespart. Vier Lückenreihen (13 × 29) mit zwei Fahrgassen; die beiden Mittelreihen stehen Rücken an Rücken und enden 13 Studs vor dem Rand, sodass beide Gassen verbunden sind. Je Straße eine große Einfahrt, 24 Studs breit, über Grünstreifen und Gehweg bis an die Fahrbahn (links auf Höhe der inneren Gasse, rechts auf Höhe der äußeren). Gehweg-Laternen stehen nicht auf den Einfahrten. Config `BigLotModules`/`BigLotMaxStalls` entfällt.
**Affected systems:** CenterBuilder (`bigLotPlan`, `occupyBigLot`, Aufbau „BigLot“), LayoutConfig.Center

**Nachtrag 0.56.1 (Prüfung Draufsicht):** Die Hütten-Aussparung endete 0,5 Studs vor dem äußeren Rand; dort entstand ein 0,5 Studs dünner, 149 Studs langer Asphaltstreifen, der an der Hütte vorbei bis zur linken Straße lief. Eine Aussparung, die weniger als 4 Studs vor dem inneren oder äußeren Rand endet, reicht jetzt über den Rand. Lücken und Einfahrten unverändert.

## D-074 – 22 Rucksäcke aus Felix' Rucksack-Pack, sichtbar auf dem Rücken, eigene Kasse

**Source:** Felix, 2026-10-28 („füg bitte alles ins Game ein, auch das Glow-Script“; Vorschläge a–d mit „jo“ bestätigt; e: leuchten sollen die Modelle 07–12 und 16–22, die leuchtenden kommen ans Ende, sonst grob ordnen; f: dasselbe Podium, aber die Kasse zum Auswählen links beim Reinkommen; Import der Modelle durch Felix)
**Decision:** Die 22 Modelle liegen als Vorlagen in `ServerStorage.Vendor.Backpacks` (Name = ID; Farben und Materialien aus den GLB-Dateien; Pivot = Befestigungspunkt am Rücken, +Z vom Rücken weg; leuchtende Teile Neon mit Attribut `FX` und schwachem PointLight). Reihenfolge: zuerst die 9 ohne Leuchten (Field Pouch, Leather Satchel, Copper Prospector, Bronze Drill Pack, Iron Hauler, Steel Surveyor, Gold Vault, Blackstone Safe, Obsidian Case), dann die 13 leuchtenden (Verdant Reliquary, Toxic Extractor, Ember Furnace, Lava Crucible, Frost Archive, Tidal Prism, Storm Reactor, Thunder Coil, Amethyst Sanctum, Lunar Oracle, Solar Sovereign, Royal Crystal, Void Emperor). Die bisherigen Werte bleiben als Anker auf den Stufen 1, 3, 5, 8, 12, 17, 22; die übrigen sind verteilt (TODO_BALANCE), höchstens 15.000. Alte Rucksäcke werden beim Laden umgeschrieben (Datenschema v13): starter→field_pouch, reinforced→copper_prospector, cargo→iron_hauler, expedition→blackstone_safe, heavy→ember_furnace, titan→thunder_coil, colossus→void_emperor. Der ausgerüstete Rucksack hängt sichtbar am Rücken (R15, BodyBackAttachment + 0,03, nach Felix' Mount_Backpack.luau). Glow nach Felix' Enable_Glow.luau (`BackpackModels.applyGlow`); ein Bloom wird nur ergänzt, wenn keiner vorhanden ist (das Spiel hat bereits einen). Im Pickaxe-Shop links vom Eingang eine zweite Kasse „BACKPACKS“ mit Verkäuferin, die dieselbe Podium-Ansicht direkt im Reiter Backpacks öffnet; die rechte Kasse öffnet Pickaxes. Rucksack-Tisch zeigt alle 22 (zwei Reihen), die Puppen tragen die drei höchsten Stufen.
**Affected systems:** Backpacks, DataSchema, BackpackModels (neu), BackpackVisualService (neu), ShowcaseItems, EquipmentShopBuilder, ShopService (mehrere Kassen je Shop, Reiter-Vorgabe), ShopController, Bootstrap, assets/Backpacks.rbxm

## D-075 – 30 Drill-Modelle aus Felix' Paket Industrial_Drills, MK13–MK30 hinten angehängt, Podium im Drill-Shop

**Source:** Felix, 2026-10-28 (a: „es soll hinten dran weitergehen“, b: wie a, Balance später; c: „Drill MK1 und so weiter“; d: Größe so lassen; e: „jo, achte darauf, dass der Drehpunkt richtig ist“; f: Podium wie in den anderen Shops, im Laden nur 3–4 Drills als Deko; Import durch Felix)
**Decision:** Die 30 Modelle liegen als Vorlagen `ServerStorage.Vendor.Drills.L01`–`L30` (Farben/Materialien aus den GLB-Dateien; Pivot = Boden unter dem Modell-Ursprung, LookVector = Bohrrichtung). Die Drehgruppen hat der Import aufgelöst; sie sind mit den Drehpunkten aus Felix' `Drill_Config` wieder angelegt: `Rotor` (dreht um sein lokales X) und darin ab L20 `Roller_01–03` (drehen gegenläufig um ihr eigenes X). Maße und Drehpunkte stehen geteilt in `Definitions/DrillModels.luau`. Die bestehenden Drills MK1–MK12 behalten IDs und Werte und bekommen die Modelle L01–L12; MK13–MK30 sind neu (IDs `drill_mk13`–`drill_mk30`, Werte nur fortgeschrieben: Level 100, Preis × 2, Erz × 1,3 je Stufe, alles TODO_BALANCE). Größe wie geliefert (L01 2,9 Studs lang, L30 11,6). Platzierung im Mining-Slot nach der echten Spitzenlänge, Auswurf an der Rückseite. Im Drill-Shop ersetzt ein großer Drehteller die Plattform mit MK1–MK3; die Kasse öffnet die Podium-Ansicht (Drills und Förderbänder); bei Drills fährt die Kamera je nach Größe heran. Deko im Laden nur noch: MK20 draußen, MK10 und MK25 auf Podesten, MK1 auf der Hebebühne.
**Nachtrag 0.58.1 (Felix 2026-10-29: „sie müssen noch größer; der erste Drill soll die Größe vom jetzigen 15. haben, der 20. die Größe des alten mittleren Drill-Modells, ab da nur noch größer, ruhig deutlich größer als die alten“):** Länge je Stufe geometrisch: MK1 6,6 Studs (= geliefertes L15), MK20 19,6 (= altes MK2-Modell), MK30 30 (altes größtes: 23,5); gleichmäßige Vergrößerung je Stufe (`DrillModels.scale`, ×2,2–2,6). Im Mining-Slot steht der Drill so weit seitlich versetzt, dass der Bohrkopf zwischen die Rahmenpfosten passt (große Drills mittig). Geprüft: alle 30 in beiden Slots ohne Kollision mit Rahmen, Lampen oder Felsen (nur der Kopf in den Erzadern). Drill-Shop: Drehteller größer (Radius 13, seit 0.58.2 Radius 16, Felix: „darf notfalls größer werden“ – MK30 passt ganz drauf), Kamera weiter weg; Deko jetzt MK15 draußen (quer zur Fassade), MK5 und MK12 auf Podesten, MK1 auf der Hebebühne.
**Affected systems:** Drills, DrillModels (neu), DrillModelBuilder, DrillAnimController, MachineShopBuilder, ShowcaseItems, ShopController, assets/Drills.rbxm

## D-076 – Rucksack-Leuchten nach Stufe

**Source:** Felix, 2026-10-28 („sie sollen ab Stufe 9 leuchten, aber bis Stufe 13 nur ganz leicht, danach immer stärker; gegen Ende können sie auch ruhig überbelichtet sein“)
**Decision:** `BackpackModels.applyGlow(model, tier)` setzt die Stärke je Stufe: bis Stufe 13 schwach (Neon halb durchsichtig, kleines Licht), ab 14 steigend, Stufe 22 maximal (Farbe Richtung Weiß, Licht Reichweite 12, Helligkeit 3,2). Die Modelle der Stufen 1–9 haben keine Leuchtteile; sichtbar wird es daher ab Stufe 10.
**Affected systems:** BackpackModels

## D-077 – Felix' Änderungen an Drill-Shop, Pickaxe-Shop und LKW-Laden übernommen

**Source:** Felix, 2026-10-29 („ich habe gerade ein paar Veränderungen an der Map gemacht, speicher sie bitte“), in der Studio-Vorschau bearbeitet; per Vergleich mit einem frischen Bau ermittelt (Umgebung, Straßen, Parkplätze unverändert)
**Decision:** Drill-Shop: graue Fahne, Ersatzbohrköpfe-Ständer, Schriftzug „SERVICE AREA“, beide Verkaufsplätze (Schreibtische, Stühle), Prospektständer, Ersatzteiltheke mit Klingel und Stuhl sowie der Reifenstapel entfallen; Wartebereich: drei Sessel nebeneinander weiter vorne, Tisch davor. Pickaxe-Shop: auch die weiße Fahne entfällt (keine Fahnen mehr). LKW-Laden: statt zwei Toren links und rechts ein großes offenes Tor in der Mitte (32 Studs, gegenüber der Zufahrt), die Seiten sind verglast; Sofa und Tisch der Lounge 6 bzw. 5,5 Studs weiter nach vorne. Zwei doppelte Glasscheiben, die direkt in Workspace lagen, wurden entfernt.
**Nachtrag 0.58.4 (Felix 2026-10-29, „im Drill-Shop noch zwei Schauflächen für Drills auf der rechten Seite vor dem Spind und den Ölfässern; vor dem Laden auf die kleine orange Fahne senkrecht DRILLS, Größe der Fahne nicht verändern“):** Zwei flache Podeste (14 × 8, Riffelblech, Warnstreifen zur Ladenmitte) vor Spind bzw. Ölfässern mit Drill MK8 und MK11, Bohrspitze zur Ladenmitte, Namensschild davor. Orange Fahne: „DRILLS“ senkrecht in Weiß auf beiden Seiten, Fahnengröße unverändert.
**Affected systems:** MachineShopBuilder, EquipmentShopBuilder, TruckShopBuilder

## D-078 – Autohaus: größerer Eingang mit Oberlicht und automatischen Schiebetüren

**Source:** Felix, 2026-10-29 („beim Autohaus müssen noch Glasscheiben über die Eingangstür, außerdem gehen die Stangen da einfach durch; mach den Eingang etwas größer und mach bitte Glas-Schiebetüren, die sich automatisch öffnen“)
**Decision:** Eingang 16 Studs breit (vorher 12) und 12 hoch. Die Glasfront besteht aus zwei getrennten Abschnitten links und rechts der Tür, damit keine Pfosten mehr in der Öffnung stehen; Türrahmen bis unters Dach, Sturz, darüber ein Oberlicht aus Glas mit Querriegel. Zwei gläserne Schiebeflügel mit dunklem Rahmen öffnen sich automatisch (je 7,7 Studs zur Seite, innen vor der Glasfront), sobald irgendein Spieler höchstens 12 Studs vor der Tür steht, und schließen wieder. Rein optisch und auf jedem Client berechnet (`AutoDoorController`, Tag „AutoDoor“), Flügel nicht kollidierend.
**Affected systems:** VehicleShopBuilder, AutoDoorController (neu), Bootstrap (Client)

## D-079 – Laptop-Oberfläche „Mine OS“ V4 integriert

**Source:** Felix, 2026-10-29 („Bitte integriere das Laptop-Overlay aus Version V4 … dunkles Design beibehalten, Apps ausschließlich über die Taskleiste, immer maximiert oberhalb der Taskleiste, Taskleiste bleibt beim App-Wechsel sichtbar, Schließen/Minimieren führt zum leeren Desktop, das X in der Taskleiste schließt den gesamten Laptop … mit vorhandenen Spielsystemen verbinden, tatsächliche Regeln verwenden, bestehende Systeme erhalten, alle Apps und Bildschirmgrößen testen“), Paket `Laptop_Overlay_MineOS_V4` (CLAUDE_HANDOFF.md, UI_BINDINGS.json)
**Decision:** Die Oberfläche liegt unverändert als `src/client/UI/MineOS_Laptop.rbxmx` im Projekt (keine Scripts). `LaptopController` klont sie und verbindet sie mit den Spielsystemen; der alte Laptop (Seitenleiste) entfällt, seine Funktionen bleiben erhalten:
- Navigation genau nach Vorgabe; Start immer auf dem leeren Desktop; Escape schließt den Laptop wie bisher; Kamera-Zoom wie bisher.
- Overview: alle sechs Kacheln mit echten Werten, Hinweisleiste je nach Zustand (Lager fehlt/voll, Mitarbeiter unbezahlt, alles läuft).
- Employees: statt Beispiel-Crew/„Hire employee“ die echten Slots je Mine (Reiter) mit Einstellen/Entlassen und Drill entfernen; Mitarbeiter-Upgrade und Team-Effizienz gibt es nicht.
- Storage: Kapazität wächst bei uns über Kisten (D-037) → Karte „Storage crates“ mit Kistenkauf; statt „Transfer rate“ (kein System) die Liste der gelagerten Materialien.
- Elevator: Status und echtes Kapazitäts-Upgrade; statt „Transport speed“ der Durchsatz (Info); Schalter „Automatic transport“ ausgeblendet (der Elevator fährt immer automatisch).
- Production: Gesamtausstoß mit Schmelzer-Status, Maschinen-Karte blättert durch die platzierten Drills (Entfernen), Upgrade-Karte = Drill-Level (D-043), Inventar-Hinweis.
- Luck: echte Chance, Level, Preis, Level-Voraussetzung; Fundprofil je Hit aus BalanceConfig.RareDrops (normal, Bonus ×2–×3, Bonus ×4–×10, seltenes Erz); Benachrichtigungs-Schalter ausgeblendet.
- Company: Name mit Logo, Besitzer, Farbe und Logo als Info-Karten statt der Beispiel-Upgrades „Logistics“/„Workforce training“ (kein System).
- Prestige: Zähler, Bonus nach dem nächsten Prestige, Level-Voraussetzung (100) mit Balken; „Review prestige“ öffnet den Bestätigungsdialog (deckt die Taskleiste nicht ab) mit Reset-/Behalten-Liste und 3 Sekunden Wartezeit.
- Settings: echte Einstellung Handelsanfragen; Sound/Benachrichtigungen/Rare-Find-Alerts ohne Spielsystem ausgeblendet; Erscheinungsbild fest „Dark“.
- Taskleiste: Kontostand, Firmenname, lokale Uhrzeit/Datum, Markierung der aktiven App. Die Roblox-Hotbar wird ausgeblendet, solange der Laptop offen ist (sie lag über dem Company-Knopf).
- Kleine Bildschirme: alle Texte skalieren (Obergrenze Originalgröße, mindestens 7 px), auf Bildschirmen unter 500 px Höhe nutzt der Laptop die volle Höhe.
**Affected systems:** LaptopController (neu geschrieben), UI/MineOS_Laptop.rbxmx (neu)
**Nachtrag 0.59.1 (Felix 2026-10-29, „der Schließ-Button soll nicht in der Taskleiste sein, sondern oben rechts; außerdem soll man auch über Esc rauskommen, muss aber nicht dabeistehen“):** Laptop-Schließen sitzt jetzt oben rechts direkt neben dem Laptop (außerhalb, damit es nicht mit dem X der App-Fenster verwechselt wird). Escape schließt den Laptop: Roblox meldet Escape als bereits verarbeitet (eigenes Menü), die frühere Prüfung darauf verhinderte das Schließen; zusätzlich schließt der Laptop, wenn das Roblox-Menü aufgeht. Kein Hinweistext.

## D-080 – Drill-Shop: Verkaufstresen aus Felix' Paket mit Verkäufer

**Source:** Felix, 2026-10-29 („im Game-Ordner ist jetzt auch ein Drill_Shop_Verkaufstresen, ich habe ihn schon importiert … füg ihn ein und stell auch einen Arbeiter dahinter“)
**Decision:** Vorlage `ServerStorage.Vendor.DrillCounter` aus `Drill_Shop_Counter.glb` (Farben/Materialien aus der GLB: Shop-Orange, Graphit, gebürsteter Stahl, Gummi, Warn-Amber, Tasten, Gold; Bildschirm-Texturen „BUY“ und Terminal als SurfaceAppearance; nur das Gehäuse kollidiert). Der Tresen ersetzt den bisherigen Tresen aus Parts an derselben Stelle rechts am Eingang, gedreht, sodass der BUY-Bildschirm wie bisher zum Gang zeigt; Kasse (Prompt) und Schild „$ CASHIER“ bleiben. Verkäufer (Roblox-Figur, orange) an der Fußposition aus der Paket-Anleitung hinter dem Tresen, Blick zum Kunden. Ohne Vorlage baut der Code den alten Tresen mit Verkäufer.
**Affected systems:** MachineShopBuilder, assets/DrillCounter.rbxm, tools/ExportRbxmx.luau (Content-Werte und SurfaceAppearance-Texturen werden jetzt mitgesichert)

## D-081 – Neue Starter-Blechhütte (27 × 22) mit Deko und Lampen

**Source:** Felix, 2026-10-30 („wir haben jetzt eine neue Blechhütte, der Tisch, Laptop, Bett und Schrank bleiben drinnen, es kommen noch paar Deko-Sachen dazu“; Paket `Starter_Blechhuette_27x22` mit `Starterhuette_Deko_4_Modelle`; zur Tür: „lass sie erst mal weg“)
**Decision:** In `Workspace.HallLayout.Office` ersetzt das Modell `StarterHut` (aus `Starter_Blechhuette_27x22.glb`) die alte Hülle aus Parts (Boden, Wände, Giebel, Dach, Fenster, Lampe) an derselben Stelle und mit derselben Blickrichtung; Eingang vorne rechts.
- Farben und Materialien aus der GLB übernommen (Wand-/Dach-/Türblech-Texturen kamen beim Import mit), Fenster aus Glas.
- Türblatt weggelassen, der Eingang bleibt offen.
- Die sichtbaren Meshes kollidieren nicht und reagieren nicht auf Raycasts (ihre automatische Kollisionshülle hätte den Raum ausgefüllt). Begehbar machen unsichtbare Boxen nach `Collision_Guide.json` (Boden, Stufen, Wände mit Tür- und Fensteröffnungen), dazu Boxen vor beiden Fenstern und zwei schräge Dachflächen (Ordner `StarterHut/Collision`).
- Möbel 0,48 höher (der neue Boden liegt höher).
- Der Schrank (8,96 hoch) passt an der Seitenwand nicht mehr unter das schräge Dach und steht jetzt mittig an der Rückwand zwischen Bett und Schreibtisch, Türen zum Raum.
- Deko aus dem Paket, Farben aus der GLB, Holz als Wood-Material in der Farbe der Holztextur:
  - `DeskLamp` auf dem Schreibtisch, SpotLight Richtung Laptop (Reichweite 7, Helligkeit 1,1, Winkel 85).
  - `BedsideCrate` neben dem Kopfende des Betts.
  - `BedShelf` an der linken Wand am Fußende des Betts.
  - `CeilingLamp` unter dem First, SpotLight nach unten (18 / 1,7 / 115).
  - Lichtfarbe #FFE2AB, Glühbirnen Neon, Werte aus `Lichtpunkte.json`.
  - Kiste und Regal haben je eine unsichtbare Kollisionsbox.
**Affected systems:** Place-Datei (`Workspace.HallLayout.Office`), `assets/HallLayout.rbxm`

## D-082 – Büro-Upgrade Stufe 2: Premium-Firmenbüro 42 × 48

**Source:** Felix, 2026-10-30 („ich plane, dass man die Hütte upgraden können soll, das ist die Lvl-2-Variante, es soll ganz einfach über einen Kauf-Button neben der Hütte machbar sein“; Paket `Premium_Firmenbuero_42x48`). Antworten: Level 15 und $35.000; Monitor öffnet das Mine OS; Spawn vor dem Sofa; Eingangstüren öffnen automatisch.
**Decision:**
- **Kauf:** Neue Definition `OfficeUpgrades` (Stufe 2 `office_premium`, $35.000, ab Mining Level 15). Neben der Hütte (vor dem Eingang rechts) steht ein Bodenknopf „UPGRADE PREMIUM OFFICE“ wie die Bau-Knöpfe. Er erscheint, sobald das Büro steht und die Firma eingerichtet ist. Geprüft wird nur auf dem Server (Besitz, Level, Geld).
- **Speichern:** Der Besitz liegt wie ein Gebäude in `Buildings.office_premium`, ohne neue Datenversion. Prestige setzt ihn wie alle Gebäude zurück, dann steht wieder die Hütte.
- **Umbau:** Nach dem Kauf reißt `BuildingService` die Hütte ab und baut das Premium-Büro aus der Vorlage `ServerStorage.Vendor.PremiumOffice`.
- **Platz:** Das Büro steht hinten rechts in der Hallenecke (Mitte 126,5 / 91,5 lokal zum Plot), Eingang zum Elevator. Die Fläche ist frei von Säulen und anderen Objekten.
- **Vorlage:**
  - Komplettfassung aus Felix' Import. Farben und Materialien stammen aus der GLB. Die acht Texturen (Walnuss, Leder, Firmenschriftzug, Monitor, Ziele-Tafel, Wandbild, Teppich, Fußmatte) sind hochgeladen und als SurfaceAppearance gesetzt.
  - 13 Lichter aus `PremiumOffice_LichtRig.rbxmx`.
  - Unsichtbare Kollision für Boden, Wände (Eingang offen), Dach und die großen Möbel. Die sichtbaren Meshes kollidieren nicht.
- **Türen:** Die beiden Glasflügel öffnen automatisch nach außen (90°), sobald jemand vor oder hinter der Tür steht. Dafür kann `AutoDoorController` jetzt auch Drehtüren (Attribut `Swing`, Scharnier-Attachment `Hinge`, Bereich `DoorSensor`).
- **Computer:** Der Monitor auf dem Chef-Schreibtisch ist der Firmen-Computer: Model „Laptop“ mit Prompt „Use Computer“. Er öffnet das Mine OS wie bisher der Laptop; Kamera-Zoom auf den Bildschirm.
- **Spawn:** vor dem Ledersofa.
- **Firmenname:** Logowand und Fußmatte zeigen vorerst den Platzhalter „YOUR COMPANY“ aus dem Paket.
**Affected systems:** OfficeUpgrades (neu), LayoutConfig (BuildButtons.office_premium, OfficeUpgrades), BuildTemplates (buildOfficeUpgrade), BuildingService, AutoDoorController, Place-Datei `ServerStorage.Vendor.PremiumOffice`, `assets/PremiumOffice.rbxm`

## D-083 – Firmenname im Premium-Büro

**Source:** Felix, 2026-10-30 (Antwort auf die Frage, ob auf Logowand und Fußmatte statt „YOUR COMPANY“ der Firmenname stehen soll: „ja, mach das“)
**Decision:** Logowand und Fußmatte zeigen den Firmennamen in Großbuchstaben, ohne eingerichtete Firma den Platzhalter „YOUR COMPANY“.
- **Logowand:** Statt der Schriftzug-Textur zeigt ein SurfaceGui den Namen, cremefarben mit dunkelbraunem Rand wie im Paket.
- **Fußmatte:** Die Textur ist eine Kopie ohne Schrift (Logo und Rahmen bleiben). Der Name steht als SurfaceGui an der alten Stelle, lesbar beim Hereinkommen.
- **Technik:** Gesetzt wird der Name vom Server (`BuildingService`, alle TextLabels mit Attribut `CompanyName` in den Gebäuden des Plots). Das gilt auch für spätere Gebäude mit diesem Attribut.
**Affected systems:** BuildingService, Place-Datei `ServerStorage.Vendor.PremiumOffice`, `assets/PremiumOffice.rbxm`
