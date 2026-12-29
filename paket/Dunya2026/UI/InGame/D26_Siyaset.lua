-- Dunya 2026: ulkelerin 2026 sonundaki ic siyaseti.
-- Sayilar 0-100 arasi TASARIM TAHMINIDIR (olculmus endeks degil): once ulkeler arasi siralama, sonra oyun dengesi gozetildi.
-- m mesruiyet, k devlet kapasitesi, o ordu sadakati, d muhalefetin gucu, kriz ekonomik kriz,
-- secim: 2027 Ocak'tan sayilan ay (0 = secim yok), ara: iki secim arasi ay, serbest: sonuc sandikta degisebilir mi.
D26_SIYASET = {
	USA = { m = 47, k = 84, o = 92, d = 50, kriz = 12, secim = 23, ara = 48, serbest = true, taraf = { "Republicans", "Democrats" } },
	RUS = { m = 66, k = 66, o = 80, d = 14, kriz = 30, secim = 39, ara = 72, serbest = false, taraf = { "Kremlin", "Dissident elites" } },
	TUR = { m = 46, k = 62, o = 80, d = 54, kriz = 45, secim = 17, ara = 60, serbest = true, taraf = { "AK Party and MHP", "CHP and allies" } },
	GBR = { m = 42, k = 84, o = 95, d = 52, kriz = 22, secim = 32, ara = 60, serbest = true, taraf = { "Labour", "Reform UK" } },
	FRA = { m = 34, k = 82, o = 94, d = 56, kriz = 28, secim = 4, ara = 60, serbest = true, taraf = { "Centrists", "National Rally" } },
	DEU = { m = 44, k = 86, o = 96, d = 50, kriz = 24, secim = 27, ara = 48, serbest = true, taraf = { "CDU and SPD", "AfD" } },
	ITA = { m = 52, k = 72, o = 95, d = 46, kriz = 22, secim = 11, ara = 60, serbest = true, taraf = { "Brothers of Italy", "Democratic Party" } },
	ESP = { m = 42, k = 76, o = 95, d = 52, kriz = 16, secim = 8, ara = 48, serbest = true, taraf = { "PSOE", "PP and Vox" } },
	POL = { m = 50, k = 74, o = 95, d = 50, kriz = 14, secim = 10, ara = 48, serbest = true, taraf = { "Civic Coalition", "Law and Justice" } },
	AUT = { m = 46, k = 82, o = 97, d = 50, kriz = 22, secim = 33, ara = 60, serbest = true, taraf = { "Governing coalition", "FPÖ" } },
	GRC = { m = 48, k = 66, o = 94, d = 46, kriz = 18, secim = 6, ara = 48, serbest = true, taraf = { "New Democracy", "Opposition parties" } },
	UKR = { m = 55, k = 52, o = 84, d = 42, kriz = 55, secim = 0, ara = 60, serbest = true, taraf = { "Presidential office", "Opposition parties" } },
	AZE = { m = 64, k = 58, o = 84, d = 12, kriz = 16, secim = 50, ara = 84, serbest = false, taraf = { "Presidential office", "Banned opposition" } },
	ISR = { m = 46, k = 82, o = 95, d = 50, kriz = 24, secim = 46, ara = 48, serbest = true, taraf = { "Governing coalition", "Opposition bloc" } },
	EGY = { m = 52, k = 56, o = 88, d = 30, kriz = 45, secim = 36, ara = 72, serbest = false, taraf = { "Presidency and army", "Banned opposition" } },
	SYR = { m = 50, k = 28, o = 52, d = 36, kriz = 62, secim = 0, ara = 60, serbest = false, taraf = { "Transitional government", "Rival factions" } },
	IRQ = { m = 46, k = 38, o = 58, d = 44, kriz = 30, secim = 35, ara = 48, serbest = true, taraf = { "Coordination Framework", "Rival blocs" } },
	IRN = { m = 28, k = 50, o = 70, d = 48, kriz = 72, secim = 18, ara = 48, serbest = false, taraf = { "Islamic Republic", "Protest movement" } },
	SAU = { m = 72, k = 66, o = 86, d = 12, kriz = 14, secim = 0, ara = 60, serbest = false, taraf = { "Royal court", "Rival princes" } },
	ARE = { m = 80, k = 74, o = 90, d = 6, kriz = 8, secim = 0, ara = 60, serbest = false, taraf = { "Ruling families", "Rival court factions" } },
	QAT = { m = 78, k = 72, o = 90, d = 6, kriz = 12, secim = 0, ara = 60, serbest = false, taraf = { "Ruling family", "Rival court factions" } },
	LBY = { m = 28, k = 20, o = 36, d = 50, kriz = 38, secim = 0, ara = 60, serbest = false, taraf = { "Tripoli government", "Rival militias" } },
};

-- Mudahale gucu: baska ulkede ag kurma hizi.
D26_GUC = { USA = 8, RUS = 8, GBR = 6, ISR = 6, FRA = 4, TUR = 4, IRN = 4, SAU = 3, ARE = 3, DEU = 2, QAT = 2 };

-- Bugun var oldugu bilinen nufuz: [kuran][ulke] = ag gucu. Ag, kendi haline birakilirsa bu tabana iner.
D26_AG = {
	USA = { IRQ = 35, SAU = 30, EGY = 30, UKR = 45, ISR = 40, POL = 25, RUS = 8, IRN = 22, TUR = 20, SYR = 26, LBY = 18, QAT = 35, ARE = 30, GBR = 35, DEU = 30, ITA = 25, ESP = 20, GRC = 28, FRA = 14, AZE = 12, AUT = 10 },
	RUS = { UKR = 25, LBY = 35, SYR = 18, AZE = 18, AUT = 16, DEU = 14, TUR = 12, FRA = 12, USA = 12, EGY = 12, GRC = 12, IRQ = 10, GBR = 8, ITA = 10, IRN = 14 },
	GBR = { UKR = 25, IRQ = 18, ARE = 15, QAT = 15, IRN = 14, RUS = 8, LBY = 12, SAU = 12 },
	ISR = { IRN = 40, SYR = 25, AZE = 20, IRQ = 18, EGY = 12, ARE = 12 },
	FRA = { LBY = 15, UKR = 14, ARE = 10, EGY = 8 },
	TUR = { SYR = 45, AZE = 35, LBY = 35, IRQ = 22, QAT = 15, DEU = 10, AUT = 8 },
	IRN = { IRQ = 45, SYR = 10, AZE = 8 },
	SAU = { EGY = 20, SYR = 18, IRQ = 12, LBY = 8 },
	ARE = { LBY = 30, EGY = 20, SYR = 8 },
	QAT = { SYR = 18, LBY = 12, EGY = 6 },
};
