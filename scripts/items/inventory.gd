## Inventario de Nib durante una expedición: pasivos (sin límite), un activo con cargas,
## una baratija y un sello de lacre. Recalcula las estadísticas, monta la tubería de
## disparo y reparte los eventos a los efectos de cada objeto, transformación y sinergia.
## Vive dentro de Nib: al terminar la expedición desaparece con él (nada persiste).
class_name Inventory
extends Node2D

signal changed

## Cargas que suma cada sala limpia.
const CHARGE_PER_ROOM: int = 1

var nib: Nib
var base_stats: PlayerStats
var passives: Array[ItemData] = []
var active_item: ItemData
var active_charges: int = 0
var trinket: ItemData
var seal: ItemData
var transformations: Array[TransformationData] = []
var synergies: Array[SynergyData] = []
## Sello «Urgente»: el próximo atril trae dos objetos.
var urgent_pending: bool = false

var _effects: Dictionary[Resource, ItemEffect] = {}
## Mejoras temporales: id -> {"item": ItemData, "time": float}.
var _buffs: Dictionary[StringName, Dictionary] = {}
var _launcher: KunaiLauncher


func setup(p_nib: Nib) -> void:
	nib = p_nib
	base_stats = nib.stats
	nib.stats = base_stats.duplicate() as PlayerStats
	Events.room_entered.connect(_on_room_entered)
	Events.room_cleared.connect(_on_room_cleared)
	Events.kunai_volley.connect(_on_volley)
	Events.kunai_hit.connect(_on_kunai_hit)
	Events.kunai_finished.connect(_on_kunai_finished)


# --- Consultas ------------------------------------------------------------------

func all_items() -> Array[ItemData]:
	var out: Array[ItemData] = passives.duplicate()
	for it: ItemData in [active_item, trinket, seal]:
		if it != null:
			out.append(it)
	return out


func item_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for it in all_items():
		out.append(it.id)
	return out


func has_item(item_id: StringName) -> bool:
	return item_ids().has(item_id)


## Cuántos objetos distintos de una familia se han conseguido en la expedición.
func family_count(family: String) -> int:
	var n := 0
	for it in all_items():
		if it.has_family(family):
			n += 1
	return n


func has_transformation(t_id: StringName) -> bool:
	for t in transformations:
		if t.id == t_id:
			return true
	return false


func has_synergy(s_id: StringName) -> bool:
	for s in synergies:
		if s.id == s_id:
			return true
	return false


func effect_for(res: Resource) -> ItemEffect:
	return _effects.get(res, null)


func launcher() -> KunaiLauncher:
	if _launcher == null or not is_instance_valid(_launcher):
		_launcher = get_tree().get_first_node_in_group(&"kunai_launcher") as KunaiLauncher
	return _launcher


# --- Recoger y soltar -------------------------------------------------------------

## Añade un objeto. Devuelve el objeto que queda desplazado (activo, baratija o sello
## anterior), que el atril debe mostrar en su lugar; o null.
func add_item(item: ItemData) -> ItemData:
	if item == null or has_item(item.id):
		return null
	var displaced: ItemData = null
	match item.kind:
		ItemData.Kind.PASSIVE:
			passives.append(item)
		ItemData.Kind.ACTIVE:
			displaced = active_item
			if displaced != null:
				_detach(displaced)
			active_item = item
			active_charges = item.max_charges
		ItemData.Kind.TRINKET:
			displaced = trinket
			if displaced != null:
				_detach(displaced)
			trinket = item
		ItemData.Kind.SEAL:
			displaced = seal
			if displaced != null:
				_detach(displaced)
			seal = item
	_attach(item)
	recompute()
	Events.item_picked.emit(item)
	if displaced != null:
		Events.item_dropped.emit(displaced)
	_emit_slots()
	_check_transformations()
	_check_synergies()
	changed.emit()
	return displaced


func remove_item(item: ItemData) -> void:
	if item == null:
		return
	if passives.has(item):
		passives.erase(item)
	elif active_item == item:
		active_item = null
		active_charges = 0
	elif trinket == item:
		trinket = null
	elif seal == item:
		seal = null
	else:
		return
	_detach(item)
	recompute()
	_emit_slots()
	changed.emit()


func clear_all() -> void:
	for it in all_items():
		remove_item(it)
	for t in transformations:
		_detach(t)
	for s in synergies:
		_detach(s)
	transformations.clear()
	synergies.clear()
	_buffs.clear()
	urgent_pending = false
	recompute()
	nib.set_look(&"")
	changed.emit()


func _attach(res: Resource) -> void:
	var e: ItemEffect = null
	if res is ItemData:
		e = (res as ItemData).make_effect()
	elif res is TransformationData:
		e = (res as TransformationData).make_effect()
	elif res is SynergyData:
		e = (res as SynergyData).make_effect()
	if e == null:
		return
	e.item = res as ItemData
	e.inventory = self
	_effects[res] = e
	e.on_added()


func _detach(res: Resource) -> void:
	var e: ItemEffect = _effects.get(res, null)
	if e != null:
		e.on_removed()
		_effects.erase(res)


func _check_transformations() -> void:
	for t in ItemCatalog.transformations():
		if has_transformation(t.id) or family_count(t.family) < t.required:
			continue
		transformations.append(t)
		_attach(t)
		nib.set_look(t.id)
		recompute()
		Events.transformation_gained.emit(t)
		AudioManager.play("transform", -2.0, 0.0)
		FX.feedback(FX.Tier.MEDIUM)


func _check_synergies() -> void:
	for s in ItemCatalog.synergies():
		if has_synergy(s.id) or not s.matches(has_item):
			continue
		synergies.append(s)
		_attach(s)
		Events.synergy_found.emit(s)


func _emit_slots() -> void:
	Events.active_item_changed.emit(active_item, active_charges, active_item.max_charges if active_item else 0)
	Events.trinket_changed.emit(trinket)
	Events.seal_changed.emit(seal)


# --- Estadísticas y tubería -----------------------------------------------------

## Estadísticas = base + sumas de todos los objetos (y mejoras temporales), después
## los multiplicadores. La vida máxima se ajusta conservando la actual.
func recompute() -> void:
	if nib == null:
		return
	var s := base_stats.duplicate() as PlayerStats
	var mult := 1.0
	var sources: Array[ItemData] = passives.duplicate()
	if active_item != null:
		sources.append(active_item)
	if trinket != null:
		sources.append(trinket)
	for b: StringName in _buffs:
		sources.append(_buffs[b]["item"] as ItemData)
	for it in sources:
		it.apply_stats(s)
		mult *= it.damage_mult
	s.damage = maxf(0.5, s.damage * mult)
	s.fire_rate = maxf(0.6, s.fire_rate)
	s.shot_speed = maxf(0.4, s.shot_speed)
	s.range_tiles = maxf(1.5, s.range_tiles)
	s.move_speed = clampf(s.move_speed, 0.5, 2.0)
	s.masks = clampi(s.masks, 1, 12)
	s.dash_distance_tiles *= dash_distance_mult()
	nib.stats = s
	nib.pipeline.clear()
	for it in sources:
		for m in it.shot_modifiers:
			nib.pipeline.add(m)
	if nib.health != null and int(nib.health.max_health) != s.max_health_halves():
		nib.health.set_max_health(float(s.max_health_halves()))


func dash_distance_mult() -> float:
	return 1.35 if has_transformation(&"origamista") else 1.0


## Mejora temporal de estadísticas (Barco de Papel): `stats_item` aporta las sumas.
func add_buff(buff_id: StringName, stats_item: ItemData, seconds: float) -> void:
	_buffs[buff_id] = {"item": stats_item, "time": seconds}
	recompute()


func has_buff(buff_id: StringName) -> bool:
	return _buffs.has(buff_id)


# --- Activos y sellos --------------------------------------------------------------

func use_active() -> bool:
	if active_item == null or active_charges < active_item.max_charges:
		if active_item != null:
			AudioManager.play("item_empty", -8.0)
		return false
	var e: ItemEffect = _effects.get(active_item, null)
	if e == null or not e.activate():
		return false
	active_charges = 0
	Events.active_item_used.emit(active_item)
	_emit_slots()
	return true


func use_seal() -> bool:
	if seal == null:
		return false
	var e: ItemEffect = _effects.get(seal, null)
	if e == null or not e.activate():
		return false
	var used := seal
	Events.active_item_used.emit(used)
	remove_item(used)
	return true


func add_charges(n: int) -> void:
	if active_item == null:
		return
	active_charges = clampi(active_charges + n, 0, active_item.max_charges)
	_emit_slots()


# --- Eventos ----------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not _buffs.is_empty():
		var expired: Array[StringName] = []
		for b: StringName in _buffs:
			_buffs[b]["time"] = float(_buffs[b]["time"]) - delta
			if float(_buffs[b]["time"]) <= 0.0:
				expired.append(b)
		for b in expired:
			_buffs.erase(b)
		if not expired.is_empty():
			recompute()
	for e: ItemEffect in _effects.values():
		e.physics_process(delta)


func _on_room_entered(_room: Node) -> void:
	for e: ItemEffect in _effects.values():
		e.on_room_entered()


func _on_room_cleared(_room: Node) -> void:
	add_charges(CHARGE_PER_ROOM)
	for e: ItemEffect in _effects.values():
		e.on_room_cleared()


func _on_volley(s: RefCounted, list: Array) -> void:
	var spec := s as ShotSpec
	var kunais: Array[Kunai] = []
	kunais.assign(list)
	for e: ItemEffect in _effects.values():
		e.on_volley(spec, kunais)


func _on_kunai_hit(k: Node2D, hb: Node, info: DamageInfo) -> void:
	var kunai := k as Kunai
	var hurt := hb as HurtboxComponent
	if kunai == null or hurt == null:
		return
	for e: ItemEffect in _effects.values():
		e.on_kunai_hit(kunai, hurt, info)


func _on_kunai_finished(k: Node2D) -> void:
	var kunai := k as Kunai
	if kunai == null:
		return
	for e: ItemEffect in _effects.values():
		e.on_kunai_finished(kunai)
