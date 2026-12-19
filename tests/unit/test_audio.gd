## Sonidos v2 (docs/AUDIO.md): variantes por sonido y mezcla suave (pico máximo -6 dBFS).
extends TestSuite


func test_every_sound_has_three_variants() -> bool:
	for key: String in AudioManager.SFX:
		check_eq(AudioManager.variant_count(key), 3, "%s tiene 3 variantes" % key)
	return true


func test_peaks_leave_headroom() -> bool:
	for key: String in AudioManager.SFX:
		# El WAV fuente (el importado puede ir comprimido): cabecera de 44 bytes + PCM 16 bits.
		var bytes := FileAccess.get_file_as_bytes(AudioManager.SFX_DIR + AudioManager.SFX[key])
		if bytes.size() < 46 or bytes.slice(36, 40).get_string_from_ascii() != "data":
			check(false, "%s es WAV PCM simple" % key)
			continue
		var peak := 0
		for i in range(44, bytes.size() - 1, 2):
			peak = maxi(peak, absi(bytes.decode_s16(i)))
		var db := 20.0 * log(maxf(peak, 1) / 32768.0) / log(10.0)
		check(db <= -5.5, "%s: pico %.1f dBFS (máx -6)" % [key, db])
	return true


func test_cooldown_avoids_stacking() -> bool:
	var before := AudioManager.play_counts.get("kunai_hit", 0) as int
	var busy := 0
	AudioManager.play("kunai_hit")
	for p in AudioManager._players:
		busy += 1 if p.playing else 0
	AudioManager.play("kunai_hit")
	AudioManager.play("kunai_hit")
	var busy_after := 0
	for p in AudioManager._players:
		busy_after += 1 if p.playing else 0
	check_eq(AudioManager.play_counts["kunai_hit"], before + 3, "cuenta todas las peticiones")
	check(busy_after <= busy, "pero no apila el mismo sonido en el mismo instante")
	return true
