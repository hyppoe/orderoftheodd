extends SceneTree
# Estimates minutes of active play needed to reach each rank from assumed event
# rates. These are modelling assumptions, not measurements of human players.
const State = preload("res://scripts/progression/state.gd")
const Data = preload("res://resources/progression/odd.gd")

# Events per minute for a player who fights steadily and uses the whole kit.
const RATES = {
	"basic":30.0,"signature":5.0,"dodge":2.2,"follow":1.4,"kill":6.0,"combo":3.0,"room":.7,"shared":3.0,
	"mix":1.6,"hard_room":.2,"clean_room":.18,"victory":.065,"higher_victory":.025,"flawless":.008,
	"poison":16.0,"poison_tick":30.0,"spread":.8,"scavenge":.5,"dirty":10.0,"boss_poison":2.5,"gnaw_kill":2.0,
	"trick":4.0,"ricochet":3.0,"lure":2.0,"double_trap":.5,"multi":.9,"balloon":2.2,"trick_mix":.6,"critical":2.0,
	"surface":3.0,"scramble":1.4,"ambush":3.0,"aftershock":1.6,"under_strike":2.2,"seismic":2.0,
	"mark":8.0,"summon_hit":22.0,"rally_hit":10.0,"multiply":.9,"summon_kill":2.0,"numbers":10.0,"marked_kill":1.6,"troupe":3.0,"gift":.5,
	"fluid":3.0,"flood_hit":1.2,"vent":.9,"hot_kill":2.0,"chain":4.0,"stagger":3.0,"shrug":1.2,"crumble":2.0,
	"absorb":3.0,"counter":1.4,"reflect":1.0,"mend":.5,"thorn":1.4,"lifesteal":4.0,"low_kill":1.4,"refuse":.15,
	"aerial_hit":3.0,"shiny":1.0,"drawn":1.5,"confused_hit":2.0,"confused_kill":.5,"light_hit":4.0,"dazed_hit":4.0,
	"charmed_hit":3.0,"bubble_combo":1.5,"resonance_max":.8,"phase":2.0,"possess":.7,"possess_hit":2.5,"haunt_spread":.8,
	"beat":12.0,"skip":1.2,"loop":.9,"groove_max":.8,"replay_hit":2.0,"banger_hit":2.0,
	"soul":2.0,"raise":1.6,"risen_hit":8.0,"sacrifice":.9,"sacrifice_hit":1.2,"wisp_hit":1.0,
	"rune":8.0,"spell":3.0,"discover":0.0,"variety":1.8,"spell_hit":9.0,"triple":.6
}
# One-off discoveries and first uses arrive on a schedule instead of repeating.
const ONCE = {"passage":3.0,"plate":3.0,"tremor":3.0,"retrieve":3.0,"ember":3.0,"cairn":3.0,"rest":3.0,"grave":3.0,"shallows":5.0,"roost":3.0,"markings":3.0,"tide":3.0,"veil":3.0,"resonate":3.0,"commune":3.0,"study":3.0}

func _initialize():
	var failed := false
	print("hero        D     C     B     A     S   (minutes)")
	for hero in Data.HEROES:
		var model := State.new()
		var owed := {}
		var reached := {}
		var minute := 0.0
		var step := .25
		while model.rank(hero)<5 and minute<200:
			minute += step
			var tags := {}
			for row in Data.CHALLENGES[hero]:tags[row[1]] = true
			for tag in tags:
				var count := 0
				if ONCE.has(tag):
					if is_equal_approx(minute,ONCE[tag]):count = 1
				else:
					var rate: float = RATES.get(tag,0.0)
					if tag.begins_with("hit."):rate = 5.0
					if tag=="discover" and model.spellbook.size()<15:rate = .5
					if tag.begins_with("cast."):rate = .35
					if tag=="explore":rate = .8 if minute<10 else 0.0
					owed[tag] = owed.get(tag,0.0)+rate*step
					count = int(owed[tag])
					owed[tag] -= count
				for i in count:model.event(hero,tag)
			for level in range(1,model.rank(hero)+1):
				if not reached.has(level):reached[level] = minute
		var line: String = "%-9s" % hero
		for level in range(1,6):line += "%6.1f" % reached.get(level,-1.0)
		print(line)
		var bounds := [[2.5,6.0],[7.0,13.0],[14.0,27.0],[32.0,55.0],[55.0,95.0]]
		for level in 5:
			var at: float = reached.get(level+1,999.0)
			if at<bounds[level][0] or at>bounds[level][1]:
				failed = true
				print("  outside target: ",Data.RANKS[level+1]," ",at)
	print("PACING FAIL" if failed else "PACING PASS")
	quit(int(failed))
