extends RefCounted

const PLAYABLE = ["nobody", "puddle", "rat", "clown", "mole", "magician"]
const KITS = {
	"nobody": {"specials":["bash","",""], "passives":["","",""], "style":"An earnest brawler with an awkward three-hit combo.", "ultimate":""},
	"puddle": {"specials":["burst","glob",""], "passives":["","",""], "style":"Grounded flowing movement and sweeping water attacks.", "ultimate":"flash_flood"},
	"rat": {"specials":["rotten_bite","filthy_trail","plague_bomb"], "passives":["scavenger","contamination","dirty_fighter"], "style":"Scurry through gaps and wear down enemies with poison.", "ultimate":"infestation"},
	"clown": {"specials":["jack_box","punchline","balloon_trouble"], "passives":["last_laugh","practical_joke","comedy_errors"], "style":"Lead enemies into traps and surprise them with confetti.", "ultimate":"grand_finale"},
	"mole": {"specials":["surprise_excavation","sinkhole","fault_line"], "passives":["ambush_predator","aftershock","seismic_awareness"], "style":"Burrow, choose where to surface, and reshape the fight.", "ultimate":"underground_uprising"},
	"magician": {"specials":["hat_trick","rabbit_rally","big_bunny"], "passives":["multiplying_rabbits","strength_numbers","parting_gift"], "style":"Mark a target and direct a troupe of independent bunnies.", "ultimate":"rabbitastrophe"}
}
# Damage, startup, active, recovery, cooldown, reach, half-angle, push, drive.
const MOVES = {
	"gnaw":[3,.055,.10,.125,0,38,62,43,69],
	"scurry":[0,0,.18,.12,.61,0,0,0,505],
	"rotten_bite":[10,.12,.15,.22,3.0,50,67,118,165],
	"filthy_trail":[2,.08,.09,.24,6.5,33,0,0,0],
	"plague_bomb":[5,.16,.09,.22,8.4,180,0,60,0],
	"juggling_act":[4,.09,.07,.22,0,240,0,56,0],
	"slapstick":[0,0,.24,.19,.79,0,0,0,400],
	"jack_box":[12,.16,.08,.21,4.2,61,0,175,0],
	"punchline":[10,.14,.08,.23,7.0,63,0,130,0],
	"balloon_trouble":[12,.12,.08,.26,7.5,178,35,170,0],
	"excavate_left":[4,.09,.10,.115,0,50,52,85,45],
	"excavate_right":[5,.10,.10,.13,0,53,59,108,50],
	"excavate_up":[9,.15,.13,.18,0,61,72,238,98],
	"burrow":[0,0,2.35,.20,3.5,0,0,0,0],
	"surprise_excavation":[13,.16,.14,.27,3.6,64,180,253,65],
	"sinkhole":[7,.16,.09,.21,6.2,95,0,30,0],
	"fault_line":[9,.17,.1,.23,7.9,156,0,170,0],
	"pick_a_card":[4,.075,.06,.22,0,260,0,42,0],
	"vanishing_act":[0,0,.16,.16,.86,76,0,0,0],
	"hat_trick":[5,.18,.08,.22,8.0,40,0,0,0],
	"rabbit_rally":[0,.12,.08,.18,10.0,0,0,0,0],
	"big_bunny":[10,.22,.09,.27,13.0,62,0,128,0],
	"flash_flood":[9,.16,2.2,.25,0,45,180,176,0],
	"infestation":[5,.26,.10,.28,0,44,0,48,0],
	"grand_finale":[12,.28,.09,.34,0,155,0,140,0],
	"underground_uprising":[14,.28,.09,.32,0,155,0,247,0],
	"rabbitastrophe":[5,.28,.09,.34,0,48,0,49,0]
}
const ULTIMATES = {
	"flash_flood":["Flash Flood", "Steer a wave through enemies."],
	"infestation":["Infestation", "Release a swarm of biting rats."],
	"grand_finale":["The Grand Finale", "Rain confetti, balloons and circus props."],
	"underground_uprising":["Underground Uprising", "Erupt across the arena."],
	"rabbitastrophe":["The Great Rabbitastrophe", "Bring out a whole theatre of bunnies."]
}
const CHARGE = {"maximum":100.0, "hit":3.6, "kill":4.0, "signature":5.0, "special_gap":.58, "fluid_gap":1.2}
const STATUS = {"poison_duration":4.0,"poison_tick":.68,"poison_cap":4,"mark":4.5,"balloon":1.85,
	"ambush":2.5,"critical":3.0,"rally":6.0,"trail":3.0,"cloud":4.6,"trap":11.0,"decoy":3.2,"sink":2.3}
const PASSIVE = {"scavenger":.26,"contamination_targets":3,"dirty_fighter":.25,"last_laugh":.31,
	"practical_joke":.36,"comedy_errors":.38,"ambush_predator":.55,"aftershock_gap":2.4,"seismic_awareness":.32,
	"multiply":.38,"numbers_step":.09,"numbers_cap":.36,"gift_radius":50.0}
const SUMMON = {
	"cap":12,"persistent_cap":8,"army_size":10,"rat_cap":5,"giant_cap":1,"bunny_life":17.0,"giant_life":14.0,"swarm_life":9.0,"army_life":12.0,
	"bunny_hp":3,"giant_hp":12,"rat_hp":2,"bunny_speed":147.0,"giant_speed":170.0,"rat_speed":181.0,
	"bunny_gap":.99,"giant_gap":1.3,"rat_gap":.56,"rally_speed":1.4,"rally_gap":.65,"rally_damage":1.4,
	"mark_radius":270.0,"follow_radius":325.0
}
const EFFECTS = {
	"gnaw":"poison", "rotten_bite":"poison", "filthy_trail":"trail", "plague_bomb":"bomb",
	"juggling_act":"ball", "jack_box":"trap", "punchline":"decoy", "balloon_trouble":"balloon",
	"surprise_excavation":"eruption", "sinkhole":"sink", "fault_line":"fracture",
	"pick_a_card":"card", "hat_trick":"summon", "rabbit_rally":"rally", "big_bunny":"giant",
	"infestation":"swarm", "grand_finale":"finale", "underground_uprising":"uprising", "rabbitastrophe":"army"
}
const EXPEDITIONS = {
	"rat":{"event":"passage","hint":"E  Squeeze through","name":"Squeezed through the drain"},
	"clown":{"event":"plate","hint":"E  Decoy the pressure plate","name":"Fooled the pressure plate"},
	"mole":{"event":"tremor","hint":"E  Follow the tremor","name":"Uncovered a buried keepsake"},
	"magician":{"event":"retrieve","hint":"E  Send a bunny through","name":"Retrieved a distant keepsake"}
}
