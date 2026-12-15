extends RefCounted

const PLAYABLE = ["nobody", "puddle", "rat", "clown", "mole", "magician", "toaster", "brick", "turtle", "zombie"]
const KITS = {
	"nobody": {"specials":["bash","",""], "passives":["","",""], "style":"An earnest brawler with an awkward three-hit combo.", "ultimate":""},
	"puddle": {"specials":["burst","glob",""], "passives":["","",""], "style":"Grounded flowing movement and sweeping water attacks.", "ultimate":"flash_flood"},
	"rat": {"specials":["rotten_bite","filthy_trail","plague_bomb"], "passives":["scavenger","contamination","dirty_fighter"], "style":"Scurry through gaps and wear down enemies with poison.", "ultimate":"infestation"},
	"clown": {"specials":["jack_box","punchline","balloon_trouble"], "passives":["last_laugh","practical_joke","comedy_errors"], "style":"Lead enemies into traps and surprise them with confetti.", "ultimate":"grand_finale"},
	"mole": {"specials":["surprise_excavation","sinkhole","fault_line"], "passives":["ambush_predator","aftershock","seismic_awareness"], "style":"Burrow, choose where to surface, and reshape the fight.", "ultimate":"underground_uprising"},
	"magician": {"specials":["hat_trick","rabbit_rally","big_bunny"], "passives":["multiplying_rabbits","strength_numbers","parting_gift"], "style":"Mark a target and direct a troupe of independent bunnies.", "ultimate":"rabbitastrophe"},
	"toaster": {"specials":["pop_bomb","cord_arc","crumb_spill"], "passives":["thermostat","conductive","warm_welcome"], "style":"Stoke the heat, lob burning toast and chain sparks.", "ultimate":"breakfast_rush"},
	"brick": {"specials":["demolition","stone_orbit","tremor_line"], "passives":["mortar","crumbling_blow","rubble"], "style":"Heavy masonry that staggers, endures and shatters ground.", "ultimate":"cathedral_fall"},
	"turtle": {"specials":["shell_guard","lantern_ward","shell_cannon"], "passives":["elder_patience","moss_mend","thorned_ruins"], "style":"Tuck in, soak the blow, send it back.", "ultimate":"sanctuary_bloom"},
	"zombie": {"specials":["grasping_hand","limb_lob","grave_waltz"], "passives":["second_helping","refuses_rest","desperate_manners"], "style":"Stay in close, feed on every blow and refuse to fall.", "ultimate":"unrestful_night"}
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
	"scramble":[0,0,.24,.09,.72,0,0,0,372],
	"surprise_excavation":[13,3.07,.14,.34,5.0,64,180,253,0],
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
	"rabbitastrophe":[5,.28,.09,.34,0,48,0,49,0],
	"toast_a":[4,.10,.05,.17,0,230,0,55,0],
	"toast_b":[4,.09,.05,.17,0,230,0,60,0],
	"toast_c":[7,.17,.06,.24,0,250,0,165,0],
	"pop_up":[0,0,.22,.11,.76,0,0,0,356],
	"pop_bomb":[11,.24,.09,.24,4.6,190,0,200,0],
	"cord_arc":[7,.15,.08,.22,5.8,175,70,40,0],
	"crumb_spill":[3,.13,.08,.22,7.6,90,0,20,0],
	"breakfast_rush":[9,.34,.10,.34,0,150,0,150,0],
	"brick_jab":[5,.10,.09,.15,0,52,56,92,58],
	"brick_cross":[6,.12,.10,.16,0,57,82,112,62],
	"keystone":[12,.23,.12,.30,0,68,96,285,82],
	"scatter":[0,0,.24,.10,.86,0,0,0,338],
	"demolition":[13,.36,.14,.36,5.2,94,180,305,0],
	"stone_orbit":[4,.15,.10,.20,7.0,58,0,55,0],
	"tremor_line":[9,.22,.10,.26,7.6,150,0,145,0],
	"cathedral_fall":[15,.36,.10,.40,0,155,0,265,0],
	"beak_snap":[4,.09,.08,.14,0,47,52,70,70],
	"shell_bump":[6,.12,.10,.19,0,51,88,145,95],
	"lantern_swing":[8,.16,.12,.24,0,64,118,205,45],
	"shell_spin":[0,0,.28,.12,.86,0,0,0,305],
	"shell_guard":[9,.10,1.00,.22,5.6,72,180,235,0],
	"lantern_ward":[3,.17,.10,.24,8.0,72,0,60,0],
	"shell_cannon":[12,.19,.30,.30,7.0,34,180,240,325],
	"sanctuary_bloom":[8,.36,.12,.36,0,150,0,190,0],
	"cane_jab":[4,.08,.08,.13,0,64,36,60,52],
	"cane_hook":[5,.09,.10,.15,0,58,90,90,62],
	"hat_butt":[9,.15,.12,.24,0,50,62,225,135],
	"lurch":[0,0,.24,.13,.76,0,0,0,334],
	"grasping_hand":[7,.17,.10,.20,4.6,190,0,30,0],
	"limb_lob":[10,.19,.08,.24,5.5,165,0,195,0],
	"grave_waltz":[4,.15,.62,.25,8.0,66,180,80,0],
	"unrestful_night":[8,.36,.10,.40,0,140,0,70,0]
}
const ULTIMATES = {
	"flash_flood":["Flash Flood", "Steer a wave through enemies."],
	"infestation":["Infestation", "Release a swarm of biting rats."],
	"grand_finale":["The Grand Finale", "Rain confetti, balloons and circus props."],
	"underground_uprising":["Underground Uprising", "Erupt across the arena."],
	"rabbitastrophe":["The Great Rabbitastrophe", "Bring out a whole theatre of bunnies."],
	"breakfast_rush":["Breakfast Rush", "A hail of blazing toast and sparks."],
	"cathedral_fall":["Cathedral Fall", "Call down the old masonry."],
	"sanctuary_bloom":["Sanctuary in Bloom", "Blossom, ward off harm and mend."],
	"unrestful_night":["Unrestful Night", "Hands rise and drink from the living."]
}
const CHARGE = {"maximum":100.0, "hit":3.6, "kill":4.0, "signature":5.0, "special_gap":.58, "fluid_gap":1.2}
const STATUS = {"poison_duration":4.0,"poison_tick":.68,"poison_cap":4,"mark":4.5,"balloon":1.85,
	"ambush":2.5,"critical":3.0,"rally":6.0,"trail":3.0,"cloud":4.6,"trap":11.0,"decoy":3.2,"sink":2.3}
const PASSIVE = {"scavenger":.26,"contamination_targets":3,"dirty_fighter":.25,"last_laugh":.31,
	"practical_joke":.36,"comedy_errors":.38,"ambush_predator":.55,"aftershock_gap":2.4,"seismic_awareness":.32,
	"multiply":.38,"numbers_step":.09,"numbers_cap":.36,"gift_radius":50.0,
	"hot_bonus":.25,"crumble":.35,"patience":.6,"drink":.14,"desperate":.30}
const HEAT = {"main":8.0,"special":17.0,"borrowed":8.0,"decay":7.0,"rest":1.1,"hot":60.0,"maximum":100.0,"after_vent":30.0,"dodge":24.0}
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
	"infestation":"swarm", "grand_finale":"finale", "underground_uprising":"uprising", "rabbitastrophe":"army",
	"toast_a":"toast", "toast_b":"toast", "toast_c":"toast", "pop_bomb":"pop", "cord_arc":"arc", "crumb_spill":"crumbs",
	"breakfast_rush":"breakfast", "demolition":"demolition", "stone_orbit":"orbit", "tremor_line":"tremor_line",
	"cathedral_fall":"cathedral", "shell_guard":"guard", "lantern_ward":"ward", "sanctuary_bloom":"bloom",
	"grasping_hand":"grasp", "limb_lob":"limb", "grave_waltz":"waltz", "unrestful_night":"night"
}
const EXPEDITIONS = {
	"rat":{"event":"passage","hint":"E  Squeeze through","name":"Squeezed through the drain"},
	"clown":{"event":"plate","hint":"E  Decoy the pressure plate","name":"Fooled the pressure plate"},
	"mole":{"event":"tremor","hint":"E  Follow the tremor","name":"Uncovered a buried keepsake"},
	"magician":{"event":"retrieve","hint":"E  Send a bunny through","name":"Retrieved a distant keepsake"},
	"toaster":{"event":"ember","hint":"E  Warm the cold stove","name":"Rekindled the little stove"},
	"brick":{"event":"cairn","hint":"E  Set the fallen stone","name":"Rebuilt the leaning cairn"},
	"turtle":{"event":"rest","hint":"E  Light the wayside lantern","name":"Lit a traveller's lantern"},
	"zombie":{"event":"grave","hint":"E  Tidy your own grave","name":"Paid respects, to yourself"}
}
