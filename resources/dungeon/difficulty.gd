extends RefCounted

# Stable IDs are stored in saves. Order determines the next unlock.
const ORDER = ["standard","challenging","severe","nightmare","peculiar"]
const TIERS = {
	"standard":{"name":"Standard","scraps":1.0,"first":6,"budget":0,"waves":0,"tempo":1.0,"rare":0,"beds":0,"pulse":0.0,"hint":"The original Rotten Roots route."},
	"challenging":{"name":"Challenging","scraps":1.30,"first":12,"budget":1,"waves":0,"tempo":.90,"rare":1,"beds":0,"pulse":0.0,"hint":"Mixed company and shorter attack gaps."},
	"severe":{"name":"Severe","scraps":1.65,"first":20,"budget":2,"waves":1,"tempo":.82,"rare":2,"beds":1,"pulse":0.0,"hint":"Reinforcements and lingering seedbeds."},
	"nightmare":{"name":"Nightmare","scraps":2.10,"first":30,"budget":3,"waves":1,"tempo":.74,"rare":3,"beds":2,"pulse":6.5,"hint":"Early Gardener chains and rising roots."},
	"peculiar":{"name":"Peculiar","scraps":2.70,"first":45,"budget":4,"waves":2,"tempo":.68,"rare":4,"beds":3,"pulse":5.0,"hint":"Extra waves, spreading beds and faster rising roots."}
}
const RETENTION = {"victory":1.0,"defeat":.30,"abandoned":.20}
const VICTORY_SCRAPS = 10

static func payout(unbanked: int,outcome: String,tier: String) -> int:
	var earned := unbanked+(VICTORY_SCRAPS if outcome=="victory" else 0)
	return floori(earned*TIERS[tier].scraps*RETENTION[outcome])
