-- Generated from the game client's TaxiPathNode transport paths. Do not edit.
-- stops: { continent, worldX, worldY, label }; legs: { fromStop, toStop, ride seconds }; wait = average seconds
local _, ns = ...
ns.Data = ns.Data or {}
ns.Data.Transports = {
	{ path = 241, kind = "boat", faction = "N", wait = 177, stops = { { 1, -1005.6, -3841.6, "Ratchet" }, { 0, -14277.7, 582.9, "Booty Bay" } }, legs = { { 1, 2, 111 }, { 2, 1, 122 } } },
	{ path = 285, kind = "zeppelin", faction = "H", wait = 141, stops = { { 0, -12464, 231.6, "Grom'gol" }, { 1, 1360.9, -4631.3, "Orgrimmar" } }, legs = { { 1, 2, 97 }, { 2, 1, 65 } } },
	{ path = 292, kind = "boat", faction = "A", wait = 160, stops = { { 0, -3905.2, -585.8, "Menethil Harbor" }, { 1, -4016.4, -4740.6, "Theramore" } }, legs = { { 1, 2, 98 }, { 2, 1, 101 } } },
	{ path = 293, kind = "boat", faction = "A", wait = 150, stops = { { 1, 8532, 1023.7, "Rut'theran Village" }, { 1, 6594.4, 759.8, "Auberdine" } }, legs = { { 1, 2, 89 }, { 2, 1, 92 } } },
	{ path = 301, kind = "zeppelin", faction = "H", wait = 156, stops = { { 0, -12406.9, 211.8, "Grom'gol" }, { 0, 2062.6, 235.3, "Undercity" } }, legs = { { 1, 2, 108 }, { 2, 1, 85 } } },
	{ path = 302, kind = "zeppelin", faction = "H", wait = 174, stops = { { 1, 1318.1, -4658, "Orgrimmar" }, { 0, 2062.4, 293, "Undercity" } }, legs = { { 1, 2, 132 }, { 2, 1, 95 } } },
	{ path = 11167, kind = "boat", faction = "A", wait = 231, stops = { { 0, -3709.5, -575.1, "Menethil Harbor" }, { 0, -1102.6, -554.7, "Southshore" }, { 1, 6406.2, 823.1, "Auberdine" } }, legs = { { 1, 2, 133 }, { 2, 3, 79 }, { 3, 1, 71 } } },
	{ path = 11391, kind = "boat", faction = "N", wait = 123, stops = { { 1, -6932.6, -4950.8, "Steamwheedle Port" }, { 0, -8232.3, -5800.8, "Powderfuse Port" } }, legs = { { 1, 2, 62 }, { 2, 1, 64 } } },
	{ path = 11398, kind = "airship", faction = "A", wait = 179, stops = { { 0, 544.8, 424.2, "Dalaran" }, { 2991, 1848.3, 569.1, "Zephras Isle" } }, legs = { { 1, 2, 108 }, { 2, 1, 131 } } },
	{ path = 11457, kind = "airship", faction = "H", wait = 180, stops = { { 1, -802, 366.5, "Mulgore" }, { 2991, 1952.1, 1017.1, "Zephras Isle" } }, legs = { { 1, 2, 88 }, { 2, 1, 153 } } },
	{ path = 11616, kind = "boat", faction = "A", wait = 117, stops = { { 1, 6548.3, 942.2, "Auberdine" }, { 0, -8654.5, 1344.4, "Stormwind Harbor" } }, legs = { { 1, 2, 63 }, { 2, 1, 51 } } },
}
