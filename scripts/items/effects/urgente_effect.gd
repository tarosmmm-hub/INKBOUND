## Sello «Urgente» (sello de lacre, un solo uso): "El próximo atril que abras trae dos
## objetos y te quedas con ambos."
extends ItemEffect


func activate() -> bool:
	if inventory.urgent_pending:
		return false
	inventory.urgent_pending = true
	AudioManager.play("item_seal", -2.0)
	FX.feedback(FX.Tier.SMALL)
	return true
