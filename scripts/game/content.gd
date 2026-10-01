class_name Content
extends RefCounted

## Every card, sponsor, room and number the prototype runs on, in one place
## so tuning means editing this file.

const GROUP_SIZE := 5
const CAST_SIZE := 100
const ROOMS: Array[String] = ["THE GREEN ROOM", "BLADE HALL", "THE SPLASH ZONE", "THE FINALE STAGE"]
const EPISODE_TARGETS: Array[int] = [40000, 70000, 105000, 145000, 200000]
const AIRTIME_PER_ROOM := 3
const OPENING_HAND := 5
const DRAW_PER_ROOM := 2
const MAX_HAND := 8
## Survivors heal this share of their max HP between episodes.
const HEAL_BETWEEN_EPISODES := 0.3
## Survive this many episodes to become a star.
const STAR_FAME := 2
## Stars act against you once their defiance reaches this.
const DEFIANCE_TO_ACT := 2
const DEFIANCE_ACT_CHANCE := 0.4
## Viewers per point of spectacle (damage taken, with bonuses).
const VIEWERS_PER_SPECTACLE := 1000
## A death pays its spectacle once at this multiplier (the shock), then the
## contestant is gone.
const SHOCK_MULTIPLIER := 1.5
## Budget earned per 1,000 viewers.
const BUDGET_PER_K_VIEWERS := 1.0
const SPONSOR_SLOTS := 3

## target: "one" (pick a contestant), "all" (everyone alive), "none" (the room).
const CARDS := {
	"blade": {"name": "Swinging Blade", "cost": 1, "min": 3, "max": 7, "target": "one", "text": "3-7 damage.", "price": 20},
	"pit": {"name": "Pit of Mild Regret", "cost": 1, "min": 2, "max": 4, "target": "one", "text": "2-4 damage.", "price": 15},
	"laser": {"name": "Precision Laser", "cost": 1, "min": 2, "max": 2, "target": "one", "text": "Exactly 2 damage. Surgical.", "price": 30},
	"mimic": {"name": "Snapping Mimic", "cost": 1, "min": 4, "max": 6, "target": "one", "text": "4-6 damage.", "price": 25},
	"wrecking": {"name": "Wrecking Ball", "cost": 2, "min": 6, "max": 12, "target": "one", "text": "6-12 damage. Subtle.", "price": 35},
	"frost": {"name": "Frost Vent", "cost": 1, "min": 1, "max": 3, "chill": 3, "target": "one", "text": "1-3 damage. Their next hit deals +3.", "price": 30},
	"coin": {"name": "Rigged Coin", "cost": 1, "coin": 10, "target": "one", "text": "50%: 10 damage. 50%: nothing. Fun!", "price": 25},
	"papercuts": {"name": "Paper Cut Storm", "cost": 1, "min": 1, "max": 2, "target": "all", "text": "1-2 damage to everyone.", "price": 25},
	"flame": {"name": "Flame Jet", "cost": 2, "min": 1, "max": 4, "target": "all", "text": "1-4 damage to everyone.", "price": 35},
	"ceiling": {"name": "Collapsing Ceiling", "cost": 3, "min": 3, "max": 6, "target": "all", "text": "3-6 damage to everyone.", "price": 45},
	"bandage": {"name": "Bandage Drone", "cost": 1, "heal_min": 3, "heal_max": 6, "target": "one", "text": "Heal 3-6. For when you overdid it.", "price": 20},
	"medic": {"name": "Medic Intern", "cost": 2, "heal_min": 1, "heal_max": 3, "target": "all", "text": "Heal everyone 1-3. He's trying his best.", "price": 30},
	"guilt": {"name": "Guilt Trip", "cost": 0, "spotlight": 1.0, "target": "one", "text": "No damage. Their hits this room count double.", "price": 30},
	"laugh": {"name": "Laugh Track", "cost": 1, "room_bonus": 0.5, "target": "none", "text": "Every hit this room is worth +50% spectacle.", "price": 30},
}
const STARTING_DECK: Array[String] = ["blade", "blade", "pit", "pit", "pit", "laser", "laser", "flame", "papercuts", "bandage", "bandage", "frost", "guilt"]

const SPONSORS := {
	"coffins": {"name": "Grimsby's Discount Coffins", "text": "Deaths pay double shock viewers.", "price": 50},
	"thread": {"name": "Thread & Needle Co.", "text": "Exactly 1 HP pays x20 instead of x10.", "price": 60},
	"splat": {"name": "Splat Energy Slurry", "text": "Every damaging hit deals +1.", "price": 40},
	"ogre": {"name": "Ogre-Shield Insurance", "text": "Once per episode, a lethal hit leaves them at 1 HP instead.", "price": 70},
	"intern": {"name": "Unpaid Intern Solutions", "text": "+1 airtime every room.", "price": 80},
}

## Perks shape how a contestant takes damage. Weights pick them for the cast.
const PERKS := {
	"plain": {"name": "", "weight": 6, "text": ""},
	"tough": {"name": "Tough", "weight": 2, "text": "Takes 1 less damage per hit."},
	"fragile": {"name": "Fragile", "weight": 2, "text": "Takes 1 more damage per hit."},
	"lucky": {"name": "Lucky", "weight": 2, "text": "Dodges 25% of hits."},
	"dramatic": {"name": "Dramatic", "weight": 2, "text": "Their spectacle counts 50% more."},
}


## Survivor payout by how close to zero they ended: the closer, the better.
static func close_call_multiplier(hp: int, max_hp: int, sponsors: Array) -> float:
	if hp <= 0:
		return 0.0
	if hp == 1:
		return 20.0 if sponsors.has("thread") else 10.0
	var ratio := float(hp) / float(maxi(1, max_hp))
	if ratio <= 0.15:
		return 5.0
	if ratio <= 0.3:
		return 3.0
	if ratio <= 0.5:
		return 1.5
	return 1.0


static func close_call_label(multiplier: float) -> String:
	if multiplier >= 10.0:
		return "HANGING BY A THREAD"
	if multiplier >= 5.0:
		return "BARELY BREATHING"
	if multiplier >= 3.0:
		return "BADLY HURT"
	if multiplier >= 1.5:
		return "ROUGHED UP"
	return "FINE, SADLY"
