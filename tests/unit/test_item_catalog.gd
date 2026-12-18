extends TestSuite


func test_catalog_loads_all_items() -> bool:
	var items := ItemCatalog.items()
	check(items.size() >= 12, "al menos 12 objetos implementados (hay %d)" % items.size())
	var ids: Dictionary[StringName, bool] = {}
	var kinds: Dictionary[int, bool] = {}
	for it in items:
		check(it.id != &"" and not ids.has(it.id), "id único: %s" % it.id)
		ids[it.id] = true
		kinds[it.kind] = true
		check(it.icon != null, "%s tiene ícono" % it.id)
		check(it.display_name != "" and it.quote != "", "%s tiene nombre y frase" % it.id)
		check(it.quality >= 0 and it.quality <= 4, "%s calidad 0-4" % it.id)
		if it.kind == ItemData.Kind.ACTIVE:
			check(it.max_charges > 0, "%s (activo) tiene cargas" % it.id)
		if it.kind == ItemData.Kind.ACTIVE or it.kind == ItemData.Kind.SEAL:
			check(it.effect != null, "%s (activo/sello) tiene efecto" % it.id)
		for f in it.families:
			check(ItemCatalog.FAMILIES.has(f), "%s: familia válida %s" % [it.id, f])
	for k: int in [ItemData.Kind.PASSIVE, ItemData.Kind.ACTIVE, ItemData.Kind.TRINKET, ItemData.Kind.SEAL]:
		check(kinds.has(k), "hay objetos del tipo %s" % ItemData.KIND_NAMES[k])
	return true


func test_each_family_can_transform() -> bool:
	var ts := ItemCatalog.transformations()
	check_eq(ts.size(), 3, "tres transformaciones (Copista, Encuadernado, Origamista)")
	for t in ts:
		var n := 0
		for it in ItemCatalog.items():
			if it.in_pool and it.has_family(t.family):
				n += 1
		check(n >= t.required, "%s: hay %d objetos de su familia (necesita %d)" % [t.display_name, n, t.required])
	return true


func test_synergies_reference_real_items() -> bool:
	var ss := ItemCatalog.synergies()
	check(ss.size() >= 2, "al menos dos sinergias de pares")
	for s in ss:
		check(ItemCatalog.get_item(s.item_a) != null and ItemCatalog.get_item(s.item_b) != null, "%s usa objetos existentes" % s.id)
	return true


func test_draw_is_deterministic_and_excludes() -> bool:
	var a := RandomNumberGenerator.new()
	var b := RandomNumberGenerator.new()
	a.seed = 42
	b.seed = 42
	var none: Array[StringName] = []
	for i in 20:
		check_eq(ItemCatalog.draw(a, none), ItemCatalog.draw(b, none), "misma semilla, mismo objeto (%d)" % i)
	var all_but_one: Array[StringName] = []
	for it in ItemCatalog.items():
		all_but_one.append(it.id)
	all_but_one.erase(&"plumin_acero")
	check_eq(ItemCatalog.draw(a, all_but_one).id, &"plumin_acero", "no saca objetos excluidos")
	all_but_one.append(&"plumin_acero")
	check(ItemCatalog.draw(a, all_but_one) == null, "pool vacío: ningún objeto")
	return true
