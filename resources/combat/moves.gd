extends RefCounted
# Damage, startup, active, recovery, cooldown, reach, half-angle, push, forward speed.
const DATA = {
	"punch":[4,.055,.095,.125,.0,47,48,73,74],
	"hook":[5,.075,.11,.14,.0,53,74,95,72],
	"finish":[8,.115,.13,.24,.0,63,78,255,116],
	"bash":[13,.19,.17,.26,2.6,43,58,345,385],
	"roll":[0,0,.21,.105,.68,0,0,0,343],
	"lash":[6,.075,.135,.17,.0,86,33,92,0],
	"burst":[10,.13,.17,.24,3.2,94,180,235,0],
	"glob":[7,.12,.05,.19,1.65,320,0,137,292],
	"surge":[0,0,.18,.115,.73,0,0,0,456],
	"bite":[1,.42,.18,.59,1.5,29,56,157,234],
	"spit":[1,.54,.07,.64,2.1,315,0,108,112],
	"slam":[3,.77,.17,1.04,2.5,86,64,268,30]
}
static func get_move(id: String) -> Dictionary:
	var a = DATA.get(id,preload("res://resources/characters/order.gd").MOVES.get(id))
	if a==null:return {}
	return {"id":id,"damage":a[0],"wind":a[1],"live":a[2],"rest":a[3],"cool":a[4],
		"reach":a[5],"arc":a[6],"push":a[7],"drive":a[8]}
