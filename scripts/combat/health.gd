extends Node
signal hurt(amount, impulse)
signal defeated
var maximum: int
var hp: int
var immunity := 0.0
var resistance: float
var practice := false
var god := false
var absorber := Callable()
var last_stand := Callable()

func setup(stats):
	maximum = stats.hp
	hp = maximum
	resistance = stats.resistance

func damage(amount: int, impulse: Vector2, grace: float) -> bool:
	if god or immunity>0 or hp<=0:return false
	immunity = grace
	if absorber.is_valid() and absorber.call(amount):return false
	if not practice:
		if amount>=hp and last_stand.is_valid() and last_stand.call():amount = hp-1
		hp = maxi(0,hp-amount)
	hurt.emit(amount,impulse*resistance)
	if hp==0:defeated.emit()
	return true
