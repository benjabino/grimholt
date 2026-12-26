class_name D
## Everything Grimholt is made of, as plain tables.
const EL := ["steel", "blood", "fire", "ice", "storm", "void", "venom", "gold"]
const ECOL := [Color("c4ccd6"), Color("d02a1e"), Color("ff7a24"), Color("7cc8ff"), Color("9aa8ff"), Color("b860e8"), Color("8cd038"), Color("f0b840")]
const RAR := ["Worn", "Magic", "Rare", "Legendary", "Relic"]
const RCOL := [Color("b8b0a4"), Color("6f86ff"), Color("f0dc50"), Color("d08a3c"), Color("e8503c")]
const CLS := {
	"warrior": {"n": "Warrior", "w": ["s", "a"], "hp": 138, "hpl": 19, "arm": 18, "spd": 4.15, "d": "Plate, horn and fury. Wades into the pack and leaves it in pieces."},
	"sorcerer": {"n": "Sorcerer", "w": ["t", "n"], "hp": 78, "hpl": 10, "arm": 4, "spd": 4.1, "d": "Burns, freezes and unmakes whole fields of the dead."},
	"rogue": {"n": "Rogue", "w": ["d", "c"], "hp": 124, "hpl": 17, "arm": 14, "spd": 4.7, "d": "A shadow with too many knives. Slips one blow in four."},
	"archer": {"n": "Archer", "w": ["b", "x"], "hp": 104, "hpl": 13, "arm": 10, "spd": 4.45, "d": "Fills the sky with arrows and the moor with wolves."}}
## weapon kinds: rate = swings a second, m = damage per swing
const WPN := {
	"s": {"n": "Longsword", "c": "warrior", "r": 2.3, "rate": 1.35, "m": 1.12, "arc": 2.1, "el": 0, "gain": "+3% damage, +0.5% attack speed"},
	"a": {"n": "Axe", "c": "warrior", "r": 2.1, "rate": 1.05, "m": 1.54, "arc": 2.9, "el": 1, "gain": "+3% damage, +2% critical damage"},
	"t": {"n": "Staff", "c": "sorcerer", "r": 7.5, "rate": 1.05, "m": 1.15, "arc": 0.0, "el": 2, "gain": "+3% damage, +0.6% area"},
	"n": {"n": "Wand", "c": "sorcerer", "r": 7.0, "rate": 1.8, "m": 0.72, "arc": 0.0, "el": 4, "gain": "+3% damage, +0.5% faster casting"},
	"d": {"n": "Dagger", "c": "rogue", "r": 1.85, "rate": 2.3, "m": 0.86, "arc": 1.5, "el": 0, "gain": "+3% damage, +0.4% critical chance"},
	"c": {"n": "Claw", "c": "rogue", "r": 1.9, "rate": 1.95, "m": 1.0, "arc": 1.9, "el": 6, "gain": "+3% damage, +0.5% attack speed"},
	"b": {"n": "Bow", "c": "archer", "r": 8.5, "rate": 1.55, "m": 1.26, "arc": 0.0, "el": 0, "gain": "+3% damage, +0.5% attack speed"},
	"x": {"n": "Crossbow", "c": "archer", "r": 9.0, "rate": 0.95, "m": 2.1, "arc": 0.0, "el": 0, "gain": "+3% damage, +2% critical damage"}}
const WC := {"s": "w", "a": "w", "t": "s", "n": "s", "d": "r", "c": "r", "b": "a", "x": "a"} # whose hands
const BC := {"s": "s", "a": "s", "t": "t", "n": "n", "d": "d", "c": "d", "b": "b", "x": "x"} # which way they stand
const TINT := [Color(1, 1, 1), Color(1.08, 0.98, 0.88), Color(0.92, 0.97, 1.08), Color(0.97, 1.05, 0.92), Color(1.07, 0.93, 0.93), Color(1.24, 1.05, 0.72), Color(0.78, 0.92, 1.22), Color(0.94, 0.50, 0.46), Color(0.80, 1.16, 0.80), Color(0.68, 0.68, 0.78), Color(0.66, 0.54, 0.80), Color(1.16, 1.12, 1.02)]
# the gods are dead. this is what is left of them: [name, colour, nearest element, stat, how much of it a level, what waking does]
const GODS := [["Tyr", Color("d6dcea"), 0, "dmg", 4.0, "Every few hits, one lands three times as hard."], ["Surt", Color("ff6a1c"), 2, "atk", 5.0, "Your hits set the ground on fire."], ["Skadi", Color("8fe4ff"), 3, "arm", 0.0, "Your hits freeze."], ["Thor", Color("5c8cff"), 4, "as", 2.5, "Your hits call down lightning."],
	["Hel", Color("a452ff"), 5, "critd", 8.0, "What you kill explodes."], ["Jormungand", Color("8ae028"), 6, "ail", 7.0, "Your hits poison, and the poison piles up."], ["Odin", Color("ffd23c"), 7, "abl", 6.0, "Every ability you have grows a rank."], ["Fenrir", Color("ea2a2a"), 1, "crit", 1.5, "Every kill makes you faster."],
	["Loki", Color("24dcc0"), 6, "cdr", 2.5, "An ability can be ready again at once."], ["Freya", Color("ff90b4"), 1, "life", 3.0, "Every kill heals you."], ["Njord", Color("2c96dc"), 3, "area", 4.0, "A wave breaks out of you when they come close."], ["Baldr", Color("fff2c4"), 7, "res", 2.5, "Once in a while, light pulls you back from death."]]
const TASTE := {"warrior": 0, "sorcerer": 1, "rogue": 5, "archer": 3} # whose blood the first jarl was keeping, for you
const GCOST := [3, 5, 8, 12, 18, 26, 36, 50, 70, 100] # drops, for each level of the ten
const GORD := [3, 9, 1, 4, 2, 0, 5, 10, 7, 6, 8, 11] # whose blood runs where, going down
# two that wake in the same gear, and find they know each other
const BONDS := [[3, 10, "Storm Surge", "The wave carries lightning. Everyone it touches is struck."], [2, 3, "Shatterbolt", "Lightning breaks the frozen into flying ice."], [1, 5, "Wildfire", "Poison burns. Fire on a poisoned enemy goes off like oil."], [1, 4, "Pyre", "What explodes leaves the ground on fire."],
	[4, 9, "Life and Death", "Every explosion heals you."], [4, 7, "The Hunt", "Every explosion drives the wolf faster."], [6, 8, "Two Liars", "When an ability comes back at once, it casts itself again."], [2, 10, "Black Ice", "The wave freezes everyone it touches."],
	[0, 3, "Judgement", "Tyr's blow always brings Thor's lightning."], [0, 7, "The Bitten Hand", "The faster the wolf runs, the sooner Tyr strikes."], [3, 5, "World's End", "Lightning jumps between the poisoned."], [6, 9, "Valhalla", "Sometimes the dead get up and fight for you."],
	[1, 8, "Ragnarok", "Every ability you cast leaves fire behind."], [7, 8, "Father and Son", "When an ability comes back at once, the wolf runs with it."], [4, 11, "Never Dead", "When light saves you, everything near you dies of it."], [2, 5, "Cold Blood", "The frozen take double from poison."]]
static func deep_lv(d: int) -> int: return 38 + 2 * d
static func god_of(d: int, second := false) -> int: return GORD[(d + 6 if second else d - 1) % 12]
const DIE := {"s": "s", "a": "s", "t": "t", "n": "t", "d": "d", "c": "d", "b": "b", "x": "b"}
## abilities. a = how it behaves, m = damage of weapon hit, cd seconds, then shape numbers
const SK := {
	"harvest": {"n": "Red Harvest", "a": "whirl", "el": 1, "m": 0.80, "cd": 7.0, "r": 1.95, "dur": 2.4, "d": "Spin through the pack in a storm of edges and blood."},
	"skull": {"n": "Skullsplitter", "a": "cleave", "el": 1, "m": 3.1, "cd": 4.2, "r": 3.4, "arc": 2.6, "d": "One huge cut. Strikes the wounded for far more."},
	"ragna": {"n": "Wrathfall", "a": "slam", "el": 2, "m": 4.2, "cd": 9.0, "r": 3.6, "d": "Leap into the thickest of them and break the ground open."},
	"sunder": {"n": "Sundering Wave", "a": "volley", "el": 7, "m": 1.9, "cd": 3.6, "n_": 1, "wave": 1, "sp": 11.0, "pierce": 99, "r": 1.3, "d": "The swing leaves the sword and keeps on going."},
	"shieldw": {"n": "Shields of the Fallen", "a": "orbit", "el": 7, "m": 0.8, "cd": 10.0, "n_": 3, "r": 1.8, "dur": 6.0, "d": "Dead kinsmen's shields circle you and crush what they touch."},
	"einher": {"n": "Call the Einherjar", "a": "summon", "el": 7, "m": 0.75, "cd": 16.0, "n_": 2, "dur": 11.0, "kind": "ghost", "d": "Golden dead rise and fight at your side."},
	"verdict": {"n": "Thunder Verdict", "a": "rain", "el": 4, "m": 1.7, "cd": 5.2, "n_": 4, "r": 1.5, "kind": "bolt", "d": "Lightning picks out your enemies one by one."},
	"fissure": {"n": "Storm Fissure", "a": "line", "el": 4, "m": 2.4, "cd": 5.6, "len": 8.0, "r": 1.3, "d": "Split the earth in a line and let the sky fill it."},
	"stride": {"n": "Stormstride", "a": "dash", "el": 4, "m": 2.0, "cd": 7.0, "n_": 4, "r": 1.3, "d": "Become the bolt. Strike four foes before the thunder."},
	"lances": {"n": "Fire Lances", "a": "volley", "el": 2, "m": 1.35, "cd": 3.0, "n_": 3, "sp": 10.0, "pierce": 0, "boom": 1.5, "spread": 0.28, "d": "Spears of flame that burst on the first thing they meet."},
	"cinder": {"n": "Wall of Cinders", "a": "zone", "el": 2, "m": 0.5, "cd": 8.0, "r": 2.5, "dur": 4.5, "kind": "fire", "d": "The ground catches, and stays caught."},
	"muspel": {"n": "Fall of Muspel", "a": "rain", "el": 2, "m": 3.4, "cd": 9.5, "n_": 5, "r": 2.1, "kind": "meteor", "d": "Pieces of a burning world come down."},
	"shards": {"n": "Ice Shards", "a": "volley", "el": 3, "m": 0.75, "cd": 2.6, "n_": 7, "sp": 12.0, "pierce": 2, "spread": 0.8, "slow": 1.0, "d": "A fan of razored ice that goes through and through."},
	"nova": {"n": "Frostbite Nova", "a": "nova", "el": 3, "m": 2.0, "cd": 6.5, "r": 4.4, "freeze": 1.7, "d": "Everything near you stops."},
	"fimbul": {"n": "Fimbulwinter", "a": "zone", "el": 3, "m": 0.55, "cd": 12.0, "r": 4.0, "dur": 6.0, "kind": "ice", "slow": 1.0, "follow": 1, "d": "Drag the last winter along behind you."},
	"hex": {"n": "Hex Lightning", "a": "chain", "el": 5, "m": 1.5, "cd": 3.2, "n_": 7, "d": "A curse that leaps from throat to throat."},
	"maelst": {"n": "Soul Maelstrom", "a": "zone", "el": 5, "m": 0.5, "cd": 11.0, "r": 3.4, "dur": 4.0, "kind": "void", "pull": 1, "d": "Tear a hole. Everything falls towards it."},
	"serpent": {"n": "World Serpent", "a": "orbit", "el": 5, "m": 0.95, "cd": 10.0, "n_": 5, "r": 3.2, "dur": 6.5, "d": "Coils of violet light devour whatever comes close."},
	"shadow": {"n": "Shadowstep", "a": "dash", "el": 5, "m": 1.9, "cd": 5.5, "n_": 3, "r": 1.2, "d": "Three throats, one breath."},
	"twin": {"n": "Twin Shade", "a": "summon", "el": 5, "m": 0.7, "cd": 14.0, "n_": 2, "dur": 10.0, "kind": "ghost", "d": "Your shadow stands up and draws its knives."},
	"mark": {"n": "Death Mark", "a": "rain", "el": 5, "m": 3.3, "cd": 7.0, "n_": 3, "r": 1.7, "kind": "mark", "d": "Brand them. A moment later the brand goes off."},
	"viper": {"n": "Viper Flurry", "a": "cleave", "el": 6, "m": 1.0, "cd": 3.0, "r": 2.6, "arc": 2.4, "n_": 4, "poison": 1.0, "d": "Four strikes, each one venomed."},
	"miasma": {"n": "Miasma", "a": "zone", "el": 6, "m": 0.45, "cd": 8.0, "r": 3.1, "dur": 6.0, "kind": "venom", "poison": 1.0, "d": "A green fog that nothing living walks out of."},
	"plague": {"n": "Plague Burst", "a": "nova", "el": 6, "m": 2.3, "cd": 7.0, "r": 4.0, "poison": 2.0, "d": "Let it all out at once."},
	"knives": {"n": "Fan of Knives", "a": "volley", "el": 0, "m": 0.85, "cd": 3.4, "n_": 14, "sp": 11.0, "pierce": 1, "spread": 6.28, "d": "Every knife you own, in every direction."},
	"vortex": {"n": "Blade Vortex", "a": "orbit", "el": 0, "m": 0.55, "cd": 9.0, "n_": 6, "r": 1.9, "dur": 6.0, "fast": 1, "d": "Steel that will not come down."},
	"cuts": {"n": "Thousand Cuts", "a": "rain", "el": 0, "m": 1.0, "cd": 5.5, "n_": 9, "r": 1.3, "kind": "slash", "d": "They only notice once you have stopped."},
	"split": {"n": "Splitshot", "a": "volley", "el": 0, "m": 0.95, "cd": 2.8, "n_": 5, "sp": 14.0, "pierce": 1, "spread": 0.5, "d": "Five arrows off one string."},
	"arain": {"n": "Rain of Arrows", "a": "zone", "el": 0, "m": 0.5, "cd": 6.5, "r": 2.8, "dur": 2.6, "kind": "arrows", "d": "Darken the sky over them."},
	"valk": {"n": "Valkyrie's Spear", "a": "volley", "el": 7, "m": 4.4, "cd": 8.0, "n_": 1, "sp": 16.0, "pierce": 99, "wave": 2, "r": 1.1, "d": "One golden shot that does not stop for anyone."},
	"bomb": {"n": "Bombard Bolt", "a": "volley", "el": 2, "m": 2.5, "cd": 3.8, "n_": 1, "sp": 12.0, "pierce": 0, "boom": 2.4, "d": "A bolt with a barrel's worth of fire in it."},
	"impale": {"n": "Impaler", "a": "line", "el": 0, "m": 3.2, "cd": 5.5, "len": 10.0, "r": 1.0, "d": "Iron stakes burst up in a line."},
	"mines": {"n": "Powder Mines", "a": "rain", "el": 2, "m": 2.6, "cd": 7.0, "n_": 5, "r": 1.9, "kind": "mine", "d": "Scatter them. Wait. Smile."},
	"fenrir": {"n": "Fenrir's Kin", "a": "summon", "el": 3, "m": 0.7, "cd": 14.0, "n_": 3, "dur": 12.0, "kind": "wolf", "d": "Spirit wolves run down whatever runs."},
	"raven": {"n": "Raven Swarm", "a": "volley", "el": 5, "m": 0.9, "cd": 4.5, "n_": 7, "sp": 8.0, "pierce": 2, "spread": 3.0, "home": 1, "d": "They always find the eyes."},
	"snare": {"n": "Thornsnare", "a": "nova", "el": 6, "m": 1.9, "cd": 7.0, "r": 4.0, "freeze": 1.5, "poison": 1.0, "d": "Black roots take hold and squeeze."}}
## one more big hit per class, spent from the Fury globe
const ULT := {"warrior": ["Valhalla's Gate", 7], "sorcerer": ["Twilight of the Gods", 2], "rogue": ["Night Eats All", 5], "archer": ["The Sky Falls", 0]}
const KEY := {
	"frenzy": ["Blood Frenzy", "Every kill quickens you by 4%, up to ten times. At full frenzy your blows burst with blood."],
	"unbroken": ["Unbroken", "Every fifth wound you take erupts as a golden shockwave."],
	"static": ["Static Heart", "Critical strikes throw a lightning chain through the pack."],
	"kindle": ["Kindling", "Whatever dies to you goes up in a blast of fire."],
	"shatter": ["Shatter", "Frozen or slowed enemies burst into flying ice when they die."],
	"echo": ["Echo", "One cast in four happens twice."],
	"firstb": ["First Blood", "Unhurt enemies always take a critical strike, and it opens a rift beneath them."],
	"contag": ["Contagion", "The poisoned dead leave a cloud that poisons the living."],
	"dance": ["Knife Dance", "Every few steps you throw a ring of knives without slowing down."],
	"skyfall": ["Skyfall", "Every sixth shot calls a rain of arrows on its target."],
	"demol": ["Demolisher", "Kills set off a powder blast."],
	"pack": ["Pack Bond", "One more wolf always runs with you, and never leaves."],
	"reaper": ["Reaper's Turn", "Your heavy third blow also cuts everything around you for 120% damage."],
	"holdfast": ["Hold Fast", "Stand still for half a second and you take 40% less damage until you move."],
	"thunderhead": ["Thunderhead", "Every ability you use also drops three bolts on whoever is near."],
	"phoenix": ["Ash Bird", "The blow that would kill you becomes a great fire and leaves you with 40% life. Once a minute."],
	"thinice": ["Thin Ice", "Frozen enemies take 40% more damage from everything you do."],
	"opengrave": ["Open Grave", "Every twelfth kill calls up a ghost that fights beside you for 10 seconds."],
	"gone": ["Gone", "For two seconds after a roll, your next hit does triple damage."],
	"rot": ["Rot", "Poisoned enemies take 20% more damage from you, and hit you 30% softer."],
	"neverstill": ["Never Still", "Every second on the move adds 5% damage, up to 40%. Standing still loses it."],
	"longshot": ["Long Shot", "The further away they are, the harder you hit them, up to 50% more."],
	"minefield": ["Parting Gift", "Every roll leaves a mine where you stood."],
	"kinship": ["Blood Kin", "Each companion at your side adds 8% damage, up to five of them."],
	"redoath": ["Red Oath", "Every wound makes you 12% stronger for six seconds, up to five wounds."],
	"answer": ["The Sky Answers", "Whoever strikes you is struck by lightning."],
	"meltwater": ["Meltwater", "Fire on a frozen or chilled enemy bursts into steam for 120% damage around it."],
	"blackcurse": ["Black Thaw", "When something frozen dies, a curse leaps from it to four others."],
	"helkiss": ["Kiss of Hel", "Critical hits poison. The poisoned are critically hit 15% more often."],
	"greensteel": ["Green Steel", "The poisoned dead burst into knives."],
	"firearrow": ["Pitch and Flame", "Every second shot of your held attack bursts into fire."],
	"hounds": ["Powder Hounds", "When a companion's time is up it goes off like a keg, for 400% damage."]}
## branches: s = ability, p = passive [name, stat, per rank], k = keystone
const TREE := {
	"warrior": [
		{"n": "Berserker", "w": "a", "el": 1, "x": [["s", "harvest"], ["p", "Butcher's Grip", "dmg", 10], ["p", "Bloodrush", "as", 7], ["s", "skull"], ["p", "Deep Wounds", "critd", 23], ["k", "frenzy"], ["p", "Red Thirst", "ls", 1.0], ["s", "ragna"], ["p", "Carnage", "area", 10], ["k", "reaper"]]},
		{"n": "Jarlsguard", "w": "s", "el": 7, "x": [["s", "sunder"], ["p", "Oathsteel", "dmg", 10], ["p", "Iron Hide", "arm", 17], ["s", "shieldw"], ["p", "Oxheart", "life", 10], ["k", "unbroken"], ["p", "Old Tactics", "cdr", 7], ["s", "einher"], ["p", "Warlord", "dmg", 13], ["k", "holdfast"]]},
		{"n": "Thunderborn", "w": "sa", "el": 4, "x": [["s", "verdict"], ["p", "Conductor", "e4", 15], ["p", "Quick Hands", "as", 7], ["s", "fissure"], ["p", "Keen Eye", "crit", 3.5], ["k", "static"], ["p", "Stormcaller", "cdr", 7], ["s", "stride"], ["p", "Overcharge", "e4", 20], ["k", "thunderhead"]]}],
	"sorcerer": [
		{"n": "Pyre", "w": "t", "el": 2, "x": [["s", "lances"], ["p", "Ember Tongue", "e2", 15], ["p", "Bellows", "area", 10], ["s", "cinder"], ["p", "White Heat", "critd", 23], ["k", "kindle"], ["p", "Ashen Skin", "life", 10], ["s", "muspel"], ["p", "Inferno", "e2", 20], ["k", "phoenix"]]},
		{"n": "Rime", "w": "tn", "el": 3, "x": [["s", "shards"], ["p", "Cold Blood", "e3", 15], ["p", "Frost Ward", "arm", 17], ["s", "nova"], ["p", "Brittle", "crit", 3.5], ["k", "shatter"], ["p", "Long Night", "cdr", 7], ["s", "fimbul"], ["p", "Absolute Cold", "e3", 20], ["k", "thinice"]]},
		{"n": "Seidr", "w": "n", "el": 5, "x": [["s", "hex"], ["p", "Whispers", "e5", 15], ["p", "Fluent Tongue", "as", 7], ["s", "maelst"], ["p", "Bargain", "cdr", 7], ["k", "echo"], ["p", "Soul Tithe", "ls", 1.0], ["s", "serpent"], ["p", "Unmaking", "e5", 20], ["k", "opengrave"]]}],
	"rogue": [
		{"n": "Nightblade", "w": "d", "el": 5, "x": [["s", "shadow"], ["p", "Dark Edge", "e5", 15], ["p", "Killer's Eye", "crit", 3.5], ["s", "mark"], ["p", "Vital Points", "critd", 23], ["k", "firstb"], ["p", "Smoke", "ms", 3.5], ["s", "twin"], ["p", "Eclipse", "e5", 20], ["k", "gone"]]},
		{"n": "Venomfang", "w": "c", "el": 6, "x": [["s", "viper"], ["p", "Toxins", "e6", 15], ["p", "Quick Claws", "as", 7], ["s", "miasma"], ["p", "Thick Blood", "life", 10], ["k", "contag"], ["p", "Spread", "area", 10], ["s", "plague"], ["p", "Black Bile", "e6", 20], ["k", "rot"]]},
		{"n": "Bladedancer", "w": "dc", "el": 0, "x": [["s", "knives"], ["p", "Honed", "dmg", 10], ["p", "Light Feet", "ms", 3.5], ["s", "vortex"], ["p", "Flurry", "as", 7], ["k", "dance"], ["p", "Bleed Dry", "ls", 1.0], ["s", "cuts"], ["p", "Edge of Edges", "dmg", 13], ["k", "neverstill"]]}],
	"archer": [
		{"n": "Stormbow", "w": "b", "el": 0, "x": [["s", "split"], ["p", "Strong Draw", "dmg", 10], ["p", "Rapid Nock", "as", 7], ["s", "arain"], ["p", "Hawk Eye", "crit", 3.5], ["k", "skyfall"], ["p", "Second Quiver", "cdr", 7], ["s", "valk"], ["p", "Valkyrie's Gift", "dmg", 13], ["k", "longshot"]]},
		{"n": "Siegebolt", "w": "x", "el": 2, "x": [["s", "bomb"], ["p", "Black Powder", "e2", 15], ["p", "Wide Blast", "area", 10], ["s", "impale"], ["p", "Heavy Heads", "critd", 23], ["k", "demol"], ["p", "Dug In", "arm", 17], ["s", "mines"], ["p", "Grand Siege", "e2", 20], ["k", "minefield"]]},
		{"n": "Wildcaller", "w": "bx", "el": 3, "x": [["s", "raven"], ["p", "Old Songs", "dmg", 10], ["p", "Thick Pelt", "life", 10], ["s", "snare"], ["p", "Fleet", "ms", 3.5], ["k", "pack"], ["p", "Moon Hunger", "ls", 1.0], ["s", "fenrir"], ["p", "Alpha", "dmg", 13], ["k", "kinship"]]}]}
## the web: one round stone, four heroes round it, each growing outward from a start of its own, and a middle that belongs to nobody.
## where each thing sits on one hero's side, x to the right and y outward from the very middle. the other three are the same, a quarter turn on
## 0 to 2 the paths, 3 where they meet, 4 to 21 the rings, 22 the bargains out at the edge, 23 the cornerstone
const ASHZ := [3400, 3400] # the stone, and the middle of it
const FOOT := [1700, 1700]
const ASH := [
	[[-140,774],[-245,800],[-358,812],[-482,818],[-618,857],[-741,943],[-324,909],[-381,1032],[-404,1166],[-526,1264],[-83,765],[-131,717],[-487,761],[-539,804],[-407,960],[-457,1033]],
	[[0,865],[0,993],[-70,1105],[-125,1221],[-128,1349],[-91,1480],[70,1105],[125,1221],[128,1349],[91,1480],[-53,940],[53,940],[-155,1151],[-201,1226],[155,1151],[201,1226]],
	[[140,774],[245,800],[324,909],[381,1032],[404,1166],[526,1264],[358,812],[482,818],[618,857],[741,943],[131,717],[83,765],[407,960],[457,1033],[487,761],[539,804]],
	[[-298,1350],[298,1350]],
	[[-227,853],[-244,897],[-187,878],[-203,925]],
	[[-378,759],[-363,715],[-419,737],[-406,689]],
	[[-678,829],[-697,786],[-723,840],[-746,796]],
	[[-618,913],[-648,950],[-588,949],[-617,989]],
	[[-353,1190],[-334,1233],[-308,1179],[-285,1223]],
	[[-314,964],[-337,1005],[-278,994],[-301,1039]],
	[[54,1008],[81,1047],[97,989],[127,1028]],
	[[-54,1008],[-97,989],[-81,1047],[-127,1028]],
	[[-166,1389],[-213,1395],[-169,1436],[-219,1444]],
	[[166,1389],[169,1436],[213,1395],[219,1444]],
	[[-37,1157],[-43,1204],[8,1171],[4,1221]],
	[[-67,1364],[-40,1402],[-25,1343],[6,1382]],
	[[227,853],[187,878],[244,897],[203,925]],
	[[378,759],[419,737],[363,715],[406,689]],
	[[678,829],[723,840],[697,786],[746,796]],
	[[618,913],[588,949],[648,950],[617,989]],
	[[353,1190],[308,1179],[334,1233],[285,1223]],
	[[314,964],[278,994],[337,1005],[301,1039]],
	[[-891,987],[-659,1342],[-133,1594],[133,1594],[659,1342],[891,987]],
	[[0,618]]]
## and the middle, 96: 0 to 3 the way in from each start, 4 to 7 the inner ring, 8 to 11 its four powers, 12 to 27 four rings between two heroes, 28 the very middle, 29 to 36 the long ways out of those rings
const MID := [[0,430],[430,0],[0,-430],[-430,0],[0,245],[245,0],[0,-245],[-245,0],[173,173],[173,-173],[-173,-173],[-173,173],[272,272],[258,429],[429,258],[417,417],[272,-272],[429,-258],[258,-429],[417,-417],[-272,-272],[-258,-429],[-429,-258],[-417,-417],[-272,272],[-429,258],[-258,429],[-417,417],[0,0],[308,620],[620,308],[620,-308],[308,-620],[-308,-620],[-620,-308],[-620,308],[-308,620]]
const WAT := [[0, 1], [0, 2], [0, 4], [0, 4], [0, 8], [0, 6], [1, 1], [1, 1], [1, 4], [1, 8], [1, 2], [1, 4], [2, 1], [2, 6], [2, 8], [2, 8], [2, 4], [2, 2]] # which path and which place a ring hangs from
const OAT := [[0, 5], [0, 9], [1, 5], [1, 9], [2, 5], [2, 9]] # and the bargains
const RING := ["warrior", "rogue", "archer", "sorcerer"]
const CROSS := [[6, 3], [18, 3]] # where one hero's side reaches the next one's: the left end, and the right end
const NMID := 6 # points before the middle lets you in
const MIDC := [["life", 5], ["area", 8], ["cdr", 5], ["as", 5], ["crit", 3], ["ms", 4], ["arm", 18], ["res", 6], ["dmg", 8]] # the small things along its ways
const PAR := [-1, 0, 1, 2, 3, 4, 1, 6, 7, 8, 0, 0, 3, 3, 7, 7] # what each one comes after
const NEED := [0, 1, 3, 6, 10, 15, 4, 8, 13, 18, 0, 0, 0, 0, 0, 0] # and how many points must be in the web first
const NMEET := 20
const MEET := {"warrior": ["redoath", "answer"], "sorcerer": ["meltwater", "blackcurse"], "rogue": ["helkiss", "greensteel"], "archer": ["firearrow", "hounds"]} # what only opens where two paths meet
const RMAX := {"s": 5, "p": 3, "k": 1, "t": 1, "c": 1, "n": 1, "o": 1, "h": 99999}
## the rings: three small things and one large one. any hero can use any of them. [name, small ones, the large one, what it does, colour]
const WHEEL := {
	"e0": ["Whetstone", [["dmg", 10], ["critd", 15], ["dmg", 10]], "Cold Steel", "Every steel hit opens them up: 3% more from everything you do, up to eight times.", 0],
	"e1": ["Slaughter", [["e1", 14], ["ls", 0.8], ["e1", 14]], "Open Vein", "Blood does 40% more to anything below half life.", 1],
	"e2": ["Tinder", [["e2", 14], ["ail", 14], ["e2", 14]], "Burnt Out", "Fire finishes ordinary enemies at once when they fall below 20% life.", 2],
	"e3": ["Hoarfrost", [["e3", 14], ["ail", 14], ["e3", 14]], "Deep Cold", "One ice hit in six freezes them solid.", 3],
	"e4": ["Stormcloud", [["e4", 14], ["as", 5], ["e4", 14]], "Overload", "Every tenth storm hit brings down a bolt for 300% damage.", 4],
	"e5": ["Hollow Ground", [["e5", 14], ["cdr", 5], ["e5", 14]], "Hollowing", "Every void hit makes the next one on them 6% stronger, up to eight times.", 5],
	"e6": ["Bad Blood", [["e6", 14], ["ail", 14], ["e6", 14]], "Slow Death", "Poison does 60% more, and jumps to a neighbour when they die.", 6],
	"e7": ["First Light", [["e7", 14], ["res", 6], ["e7", 14]], "Hallowed", "Every radiant hit lays a little shield over you, up to 20% of your life.", 7],
	"stone": ["Cairn", [["arm", 18], ["life", 5], ["res", 6]], "Stone Skin", "Go 4 seconds without being hit and the next blow does nothing to you.", 0],
	"wind": ["Open Moor", [["ms", 4], ["as", 5], ["ms", 4]], "Following Wind", "Every kill makes you 2% faster in all things for 5 seconds, up to 20%.", 4],
	"eye": ["Hawk's Perch", [["crit", 3], ["critd", 15], ["crit", 3]], "Second Sight", "Every critical hit takes a tenth of a second off all your waits.", 7],
	"butcher": ["Chopping Block", [["atk", 12], ["as", 5], ["atk", 12]], "Heavy Hand", "The third blow of your held attack hits 60% harder and holds them still.", 1],
	"verse": ["Old Verses", [["abl", 12], ["cdr", 5], ["abl", 12]], "Fifth Verse", "Every fifth ability is ready again at once.", 5],
	"burst": ["Bloat", [["area", 8], ["abl", 10], ["area", 8]], "Bursting Point", "One kill in five goes off for 15% of its life, and what that kills can go off too.", 2],
	"kennel": ["Kennel", [["pet", 18], ["life", 5], ["pet", 18]], "One More Hunt", "Every kill keeps all your companions with you a second longer.", 3],
	"over": ["Red Cup", [["ls", 0.8], ["life", 5], ["ls", 0.8]], "Overflow", "Healing past full becomes a shield, up to 20% of your life.", 1],
	"wall": ["Last Stand", [["low", 20], ["arm", 18], ["low", 20]], "Back to the Wall", "Below half life you take 25% less damage and run 15% faster.", 1],
	"trophy": ["Trophy Hall", [["bossd", 16], ["critd", 15], ["bossd", 16]], "Trophies", "Every champion or boss you kill gives you 5% damage for a minute, up to five.", 7],
	"passing": ["Quick Feet", [["ms", 4], ["cdr", 5], ["res", 6]], "In Passing", "Every roll also throws your first ability, at half strength.", 4],
	"hoard": ["Hoard", [["mf", 12], ["gf", 18], ["mf", 12]], "Nose for Gold", "Champions always drop one more thing.", 7],
	"cup": ["Mead Hall", [["life", 5], ["reg", 3], ["life", 5]], "Strong Mead", "Drinking makes you 30% stronger for 6 seconds.", 2],
	"twice": ["War Drum", [["abl", 10], ["critd", 15], ["abl", 10]], "Twice Unleashed", "Fury fills 40% faster, and letting it go makes every ability ready.", 5],
	"tight": ["Loom", [["cdr", 5], ["abl", 10], ["cdr", 5]], "Tight Weave", "Weaving hits 40% harder instead of 25%, and gives back a third of the wait.", 7],
	# the middle belongs to everyone. m: the four on the inner ring and the one inside it. g: the four between two heroes
	"m0": ["Foreign Tongue", [], "Foreign Tongue", "Abilities you learned from other classes hit 25% harder.", 5],
	"m1": ["God-Eater", [], "God-Eater", "Every god awake in your gear makes you 4% stronger.", 7],
	"m2": ["Old Hands", [], "Old Hands", "Every milestone you have reached with any weapon makes you 1% stronger.", 0],
	"m3": ["Second Thread", [], "Second Thread", "Weaving also heals 3% of your life.", 1],
	"m4": ["The Well", [], "The Well", "Every path you have an ability on makes you 4% stronger. There are twelve.", 7],
	"g0": ["Reeds", [["critd", 15], ["atk", 12], ["abl", 12]], "Ambush", "Your first blow on anything at full life hits 40% harder.", 6],
	"g1": ["Shield Line", [["arm", 18], ["life", 5], ["area", 8]], "Thick of It", "Every enemy close to you adds 4% damage, up to ten of them.", 1],
	"g2": ["Crossroads", [["atk", 12], ["cdr", 5], ["abl", 12]], "Both Hands", "For 2 seconds after an ability, your held attack hits 40% harder.", 4],
	"g3": ["High Pass", [["bossd", 16], ["low", 20], ["crit", 3]], "Giant Killer", "Enemies of a higher level than yours take 25% more from you.", 2]}
const WHEELS := {
	"warrior": ["e1", "butcher", "wall", "over", "trophy", "wind", "e7", "stone", "kennel", "twice", "cup", "tight", "e4", "verse", "eye", "burst", "passing", "hoard"],
	"sorcerer": ["e2", "burst", "butcher", "twice", "verse", "cup", "e3", "stone", "over", "trophy", "tight", "eye", "e5", "wall", "kennel", "passing", "hoard", "wind"],
	"rogue": ["e5", "eye", "trophy", "passing", "twice", "burst", "e6", "over", "kennel", "cup", "tight", "stone", "e0", "wind", "butcher", "wall", "verse", "hoard"],
	"archer": ["e0", "eye", "wind", "butcher", "verse", "trophy", "e2", "burst", "stone", "twice", "tight", "cup", "e3", "kennel", "over", "wall", "passing", "hoard"]}
## the bargains: a great deal of one thing, for good
const PACT := {
	"hands": ["Hands Over Words", "Your held attack does 80% more. Your abilities do 40% less."], "glass": ["Glass Blade", "You do 50% more damage. You have half your life."], "blunt": ["Blunt Truth", "You never land a critical hit. Everything you do hits 35% harder."],
	"paid": ["Paid in Blood", "Your abilities come back twice as fast. Each one costs 5% of your life."], "words": ["Words Over Hands", "Your abilities do 45% more. Your held attack does half."], "dry": ["Dry Horn", "You can never drink again. You heal 3% of your life every second."]}
const PACTS := ["hands", "glass", "blunt", "paid", "words", "dry"]
const NPACT := 25
const HEART := ["Cornerstone", "2% more damage and 1% more life, every time. There is no end to it."]
const WEAVE := 1.25 # an ability from another path than the last one
const GRIP := 1.12 # the weapon a path likes best
## every ability splits. you take one road and the other one closes: [name, sign, words, what changes]. x_ times, a_ plus, the rest is simply so
const TW := {
	"harvest": [["Wide Harvest", "wide", "Spins 40% wider and drags them in.", {"x_r": 1.4, "pull": 1, "x_m": 0.85}], ["Long Harvest", "long", "Spins almost twice as long. In a crowd every turn heals you 1%.", {"x_dur": 1.9, "x_m": 0.8, "leech": 0.01}]],
	"skull": [["Headtaker", "heavy", "A narrow cut that hits 60% harder.", {"x_m": 1.6, "arc": 1.3}], ["Full Circle", "wide", "Cuts all the way around you and is ready sooner.", {"arc": 6.4, "x_cd": 0.7, "x_m": 0.8}]],
	"ragna": [["Fallen Star", "after", "Leaves the ground burning where you land.", {"x_m": 0.9, "then": ["cinder", 0.8, 2, 0.45, 1]}], ["Hammerfall", "quick", "Twice as often, with a lighter blow.", {"x_cd": 0.5, "x_m": 0.7, "x_r": 0.85}]],
	"sunder": [["Three Waves", "many", "A fan of waves instead of one.", {"n_": 3, "fix": 1, "spread": 0.75, "x_m": 0.55}], ["Thunderwave", "quick", "The wave is lightning and comes back much sooner.", {"el": 4, "x_cd": 0.55, "x_m": 0.8}]],
	"shieldw": [["Shield Wall", "guard", "Two more shields, close in. You take 25% less damage while they circle.", {"a_n_": 2, "x_r": 0.8, "guard": 0.25}], ["Thrown Wide", "wide", "They circle far out, faster and harder.", {"x_r": 1.7, "fast": 1, "x_m": 1.25}]],
	"einher": [["Longship Crew", "many", "Five rise instead of two. Each is weaker.", {"n_": 5, "fix": 1, "x_m": 0.55}], ["The Champion", "one", "One rises. He hits like three and stays half again as long.", {"n_": 1, "x_m": 3.0, "x_dur": 1.5}]],
	"verdict": [["Storm Court", "many", "Nine lighter bolts.", {"n_": 9, "fix": 1, "x_m": 0.6}], ["Last Word", "one", "One bolt with the weight of four.", {"n_": 1, "x_m": 4.2, "x_r": 1.6}]],
	"fissure": [["Crow's Foot", "many", "Three rifts in a fan.", {"fan": 3, "x_m": 0.6}], ["Deep Rift", "heavy", "One rift, twice as wide and harder.", {"x_r": 1.9, "x_m": 1.3, "x_cd": 1.1}]],
	"stride": [["Nine Strides", "many", "Strikes nine foes, each a little lighter.", {"n_": 9, "fix": 1, "x_m": 0.62}], ["Short Step", "quick", "Strikes two, and is ready in half the time.", {"n_": 2, "fix": 1, "x_cd": 0.45}]],
	"lances": [["Pyre Spear", "one", "One great spear. The blast is twice as wide.", {"n_": 1, "x_m": 2.9, "x_boom": 2.0}], ["Cinder Swarm", "many", "Nine small flames that find their own way.", {"n_": 9, "fix": 1, "spread": 1.5, "x_boom": 0.6, "x_m": 0.45, "home": 1, "x_sp": 0.8}]],
	"cinder": [["Walking Fire", "walk", "The fire goes where you go, and lasts longer.", {"follow": 1, "x_dur": 1.5}], ["Kiln", "tight", "Smaller, twice as hot, and pulls them in.", {"x_r": 0.75, "x_m": 2.0, "pull": 1}]],
	"muspel": [["Cinderfall", "many", "Fourteen small ones all over the field.", {"n_": 14, "fix": 1, "x_r": 0.7, "x_m": 0.46}], ["The Red Moon", "one", "One. It covers half the screen.", {"n_": 1, "x_r": 2.1, "x_m": 3.8}]],
	"shards": [["Ring of Ice", "wide", "Thrown in every direction at once.", {"n_": 18, "fix": 1, "spread": 6.28}], ["The Long Icicle", "pierce", "One spike that freezes everything it goes through.", {"n_": 1, "pierce": 99, "x_m": 4.4, "freeze": 1.5, "slow": 0.0}]],
	"nova": [["Deep Frost", "long", "Holds them nearly twice as long.", {"freeze": 3.2, "x_cd": 1.1}], ["Cold Snap", "quick", "Smaller, and ready in half the time.", {"x_cd": 0.5, "x_r": 0.8, "freeze": 1.0}]],
	"fimbul": [["Whiteout", "wide", "Half again as wide.", {"x_r": 1.5, "x_m": 0.85}], ["Heart of Winter", "tight", "Close around you, and twice as cold.", {"x_r": 0.7, "x_m": 2.0}]],
	"hex": [["Long Curse", "many", "Leaps to fifteen instead of seven.", {"n_": 15, "fix": 1, "x_m": 0.72}], ["Heavy Curse", "heavy", "Leaps to three, and hits more than twice as hard.", {"n_": 3, "fix": 1, "x_m": 2.3}]],
	"maelst": [["Twin Maws", "many", "Two holes open instead of one.", {"zn": 2, "x_r": 0.85, "x_m": 0.8}], ["Hungry Dark", "wide", "Reaches 45% further.", {"x_r": 1.45}]],
	"serpent": [["Coiled Close", "guard", "Tight around you. You take 25% less damage while it lasts.", {"x_r": 0.6, "x_m": 1.25, "guard": 0.25}], ["Wide Coils", "wide", "Three more coils, a little further out.", {"a_n_": 3, "x_r": 1.2}]],
	"shadow": [["Nine Throats", "many", "Nine cuts, each lighter.", {"n_": 9, "fix": 1, "x_m": 0.52}], ["One Throat", "quick", "One cut, twice as deep, in half the time.", {"n_": 1, "x_m": 2.0, "x_cd": 0.5}]],
	"mark": [["Black List", "many", "Marks nine of them.", {"n_": 9, "fix": 1, "x_m": 0.5}], ["Death Warrant", "one", "Marks one. It takes the whole room with it.", {"n_": 1, "x_m": 3.4, "x_r": 1.6}]],
	"twin": [["Court of Shades", "many", "Five shades, each weaker.", {"n_": 5, "fix": 1, "x_m": 0.55}], ["Living Shadow", "long", "One shade that stays three times as long.", {"n_": 1, "x_m": 1.5, "x_dur": 3.0}]],
	"viper": [["Constrictor", "tight", "Nine quick strikes into one spot.", {"n_": 9, "arc": 1.3, "x_m": 0.62}], ["Coil", "wide", "Strikes all the way around you.", {"arc": 6.4, "x_m": 0.85}]],
	"miasma": [["Plague Walker", "walk", "The fog goes where you go.", {"follow": 1, "x_r": 0.9}], ["Bog", "cold", "Much wider, and it slows them.", {"x_r": 1.45, "slow": 1.0, "x_m": 0.85}]],
	"plague": [["Long Rot", "long", "Half the blow, and three times the poison.", {"x_m": 0.5, "poison": 6.0}], ["Quick Death", "quick", "Smaller, and ready in half the time.", {"x_cd": 0.5, "x_r": 0.8, "x_m": 0.85}]],
	"knives": [["Second Handful", "after", "Another ring follows the first.", {"x_m": 0.85, "then": ["knives", 0.7, 0, 0.3, 0]}], ["Straight Ahead", "pierce", "All of them forward, through four enemies each.", {"spread": 0.7, "pierce": 3}]],
	"vortex": [["Outer Ring", "wide", "Four more blades, much further out.", {"a_n_": 4, "x_r": 1.65}], ["Grinder", "tight", "Close in, and hits 80% harder.", {"x_r": 0.8, "x_m": 1.8}]],
	"cuts": [["Ten Thousand", "many", "Twice as many cuts.", {"n_": 20, "fix": 1, "x_m": 0.62}], ["Single Cut", "one", "One line across the whole room.", {"n_": 1, "x_m": 6.0, "x_r": 2.4}]],
	"split": [["Wide Volley", "many", "Twelve arrows across a wide arc.", {"n_": 12, "fix": 1, "spread": 1.5, "x_m": 0.72}], ["Down the Line", "pierce", "Three arrows, close together, through everything.", {"n_": 3, "fix": 1, "spread": 0.08, "pierce": 99, "x_m": 1.9}]],
	"arain": [["Long Rain", "long", "Falls more than twice as long.", {"x_dur": 2.3, "x_m": 0.75}], ["Black Sky", "wide", "Covers 60% more ground.", {"x_r": 1.6}]],
	"valk": [["Three Sisters", "many", "Three spears in a fan.", {"n_": 3, "fix": 1, "spread": 0.55, "x_m": 0.48}], ["Swift Sister", "quick", "Ready in half the time.", {"x_cd": 0.5, "x_m": 0.72}]],
	"bomb": [["Cluster Bolt", "many", "Six smaller bolts at once.", {"n_": 6, "fix": 1, "spread": 1.0, "x_boom": 0.6, "x_m": 0.42}], ["Siege Charge", "heavy", "A far bigger blast. Takes longer to load.", {"x_boom": 1.8, "x_m": 1.7, "x_cd": 1.35}]],
	"impale": [["Field of Stakes", "many", "Three rows in a fan.", {"fan": 3, "x_m": 0.55}], ["Kingstake", "heavy", "Shorter, twice as wide, and hits 70% harder.", {"x_len": 0.65, "x_r": 2.0, "x_m": 1.7}]],
	"mines": [["Powder Trail", "many", "Thirteen small ones.", {"n_": 13, "fix": 1, "x_m": 0.5}], ["Cellar Charge", "one", "One keg. Stand back.", {"n_": 1, "x_m": 4.0, "x_r": 2.2}]],
	"fenrir": [["The Long Pack", "many", "Six wolves, each weaker.", {"n_": 6, "fix": 1, "x_m": 0.62}], ["Garm", "one", "One hound. He bites like four and stays half again as long.", {"n_": 1, "x_m": 4.0, "x_dur": 1.5}]],
	"raven": [["The Murder", "many", "Fifteen ravens.", {"n_": 15, "fix": 1, "x_m": 0.6}], ["Thought and Memory", "pierce", "Two ravens. Each goes through nine enemies.", {"n_": 2, "fix": 1, "pierce": 8, "x_m": 3.0}]],
	"snare": [["Strangleroot", "long", "Holds them twice as long.", {"freeze": 3.0, "x_cd": 1.1}], ["Bramble Step", "quick", "Smaller, and ready in half the time.", {"x_cd": 0.5, "x_r": 0.8, "freeze": 0.9}]]}
## stat: [text, per-level growth weight, base, colour group]
const AFF := {
	"dmg": ["+%s%% damage", 8, 1.1], "flat": ["+%s weapon damage", 2, 1.0], "as": ["+%s%% attack speed", 4, 0.28], "crit": ["+%s%% critical chance", 2, 0.12], "critd": ["+%s%% critical damage", 12, 0.9],
	"hp": ["+%s life", 9, 3.4], "life": ["+%s%% life", 3, 0.3], "arm": ["+%s armor", 6, 2.2], "res": ["+%s%% resistances", 4, 0.5], "ls": ["+%s%% life per kill", 0.4, 0.03], "reg": ["+%s life each second", 0.6, 0.35],
	"ms": ["+%s%% movement speed", 3, 0.16], "mf": ["+%s%% magic find", 7, 0.85], "gf": ["+%s%% gold found", 12, 1.4], "cdr": ["+%s%% faster abilities", 3, 0.22], "area": ["+%s%% ability area", 4, 0.3], "sk": ["+%s to all abilities", 1, 0.0],
	"e1": ["+%s%% blood damage", 9, 1.2], "e2": ["+%s%% fire damage", 9, 1.2], "e3": ["+%s%% ice damage", 9, 1.2], "e4": ["+%s%% storm damage", 9, 1.2], "e5": ["+%s%% void damage", 9, 1.2], "e6": ["+%s%% venom damage", 9, 1.2], "e7": ["+%s%% radiant damage", 9, 1.2], "thorn": ["Attackers take %s damage", 5, 2.6], "xp": ["+%s%% experience", 3, 0.2],
	"atk": ["+%s%% damage with held attacks", 10, 1.35], "abl": ["+%s%% ability damage", 10, 1.35], "bossd": ["+%s%% damage to champions and bosses", 12, 1.6], "full": ["+%s%% damage while above 80%% life", 12, 1.5], "low": ["+%s%% damage while below half life", 18, 2.2],
	"crowd": ["+%s%% damage for each enemy close to you", 2, 0.22], "ail": ["+%s%% damage to burning, chilled or poisoned", 12, 1.5], "pet": ["+%s%% damage from companions", 6, 0.0], "b0": ["+%s to first path abilities", 1, 0.0], "b1": ["+%s to second path abilities", 1, 0.0], "b2": ["+%s to third path abilities", 1, 0.0]}
const SHORT := {"res": "%s%% resistances", "ls": "%s%% life per kill", "reg": "%s life a second", "ms": "%s%% speed", "mf": "%s%% magic find", "gf": "%s%% gold found", "cdr": "%s%% faster abilities", "area": "%s%% ability area", "sk": "%s all abilities", "thorn": "%s thorns", "xp": "%s%% experience",
	"e1": "%s%% blood damage", "e2": "%s%% fire damage", "e3": "%s%% ice damage", "e4": "%s%% storm damage", "e5": "%s%% void damage", "e6": "%s%% venom damage", "e7": "%s%% radiant damage", "atk": "%s%% held attacks", "abl": "%s%% ability damage", "bossd": "%s%% boss damage", "full": "%s%% damage at high life", "low": "%s%% damage at low life", "crowd": "%s%% damage per close enemy", "ail": "%s%% damage to the burning, chilled or poisoned"} # what fits under a name on the ground
const WHOLE := ["sk", "b0", "b1", "b2"] # counted in ranks, not in parts
const POOL := {
	"weapon": ["atk", "abl", "bossd", "ail", "dmg", "flat", "as", "crit", "critd", "ls", "cdr", "area", "sk", "e1", "e2", "e3", "e4", "e5", "e6", "e7"],
	"helm": ["b0", "b1", "b2", "abl", "hp", "life", "arm", "res", "cdr", "sk", "mf", "xp", "crit"], "armor": ["full", "low", "hp", "life", "arm", "res", "thorn", "reg", "dmg", "area"], "gloves": ["atk", "crowd", "ail", "as", "crit", "critd", "dmg", "hp", "arm", "gf", "ls"],
	"boots": ["ms", "hp", "arm", "res", "mf", "gf", "reg"], "ring": ["full", "low", "bossd", "crowd", "dmg", "crit", "critd", "hp", "mf", "gf", "ls", "res", "e1", "e2", "e3", "e4", "e5", "e6", "e7", "as"], "amulet": ["b0", "b1", "b2", "abl", "sk", "dmg", "cdr", "area", "life", "mf", "crit", "xp", "e1", "e2", "e3", "e4", "e5", "e6", "e7"]}
const SLOTS := ["weapon", "helm", "armor", "gloves", "boots", "ring", "amulet", "relic"]
const BASE := {
	"s": ["Rusted Longsword", "Bearded Blade", "Etched Longsword", "Jarl's Longsword", "Godsteel Sword"], "a": ["Notched Axe", "Bearded Axe", "Skull Axe", "Jotun Axe", "Godsteel Axe"], "t": ["Gnarled Staff", "Seer's Staff", "Ember Staff", "Hel Staff", "World-Root Staff"], "n": ["Bone Wand", "Carved Wand", "Raven Wand", "Grave Wand", "Star Wand"],
	"d": ["Chipped Dagger", "Skinning Knife", "Seax", "Black Seax", "Godsteel Seax"], "c": ["Iron Claws", "Hooked Claws", "Wolf Claws", "Troll Claws", "Fenrir Claws"], "b": ["Short Bow", "Hunter's Bow", "Yew Longbow", "Horn Bow", "Valkyrie Bow"], "x": ["Light Crossbow", "War Crossbow", "Siege Crossbow", "Dvergr Crossbow", "Godsteel Arbalest"],
	"helm": ["Leather Cap", "Horned Helm", "Ridge Helm", "Jarl's Helm", "Godsteel Helm"], "armor": ["Hide Coat", "Fur Mail", "Lamellar", "Jotun Plate", "Godsteel Plate"], "gloves": ["Wraps", "Mail Gloves", "Spiked Gauntlets", "Troll Grips", "Godsteel Grips"], "boots": ["Worn Boots", "Fur Boots", "Mail Boots", "Spiked Greaves", "Godsteel Greaves"], "ring": ["Iron Ring", "Silver Ring", "Gold Ring", "Etched Ring", "Star Ring"], "amulet": ["Tooth Charm", "Silver Torc", "Sun Amulet", "Etched Amulet", "World Amulet"]}
const PRE := ["Grim", "Bloody", "Howling", "Ashen", "Frozen", "Raven", "Wolf", "Doom", "Hollow", "Storm", "Black", "Bitter", "Drowned", "Oath", "Skull", "Iron"]
const SUF := ["bite", "song", "bane", "reaver", "ward", "fall", "ruin", "maw", "tide", "sorrow", "howl", "mark", "toll", "wake", "thorn", "oath"]
## legendaries: base, name, affixes (stat, strength), ability it grants or ""
const LEG := [
	["s", "Tyrfing, the Oathbreaker", [["dmg", 2.2], ["crit", 2.0], ["ls", 1.5]], "sunder"], ["s", "Gramr", [["dmg", 1.8], ["e4", 2.4], ["as", 1.6]], "verdict"], ["a", "Widow's Harvest", [["critd", 2.6], ["dmg", 1.8], ["e1", 2.0]], "harvest"], ["a", "Jotunsbane", [["flat", 2.8], ["area", 2.2], ["dmg", 1.6]], "fissure"],
	["t", "Cinderroot", [["e2", 2.8], ["area", 2.0], ["cdr", 1.6]], "muspel"], ["t", "Winter's Spine", [["e3", 2.8], ["cdr", 2.0], ["sk", 1.0]], "nova"], ["n", "The Ninth Whisper", [["e5", 2.8], ["as", 2.0], ["crit", 1.8]], "hex"], ["n", "Ormr", [["dmg", 2.0], ["cdr", 2.2], ["ls", 1.6]], "serpent"],
	["d", "Nattmara", [["crit", 2.4], ["critd", 2.4], ["e5", 2.0]], "shadow"], ["d", "Thousandth Cut", [["as", 2.6], ["dmg", 1.8], ["ls", 1.4]], "cuts"], ["c", "Garmr's Teeth", [["e6", 2.8], ["as", 1.8], ["dmg", 1.6]], "miasma"], ["c", "Kinslayers", [["crit", 2.2], ["ls", 2.0], ["dmg", 1.8]], "viper"],
	["b", "Skuld's Last Word", [["dmg", 2.2], ["crit", 2.0], ["as", 1.8]], "arain"], ["b", "Moonstring", [["as", 2.4], ["critd", 2.2], ["ms", 1.6]], "raven"], ["x", "Bifrost's Bolt", [["critd", 2.6], ["e2", 2.4], ["area", 1.8]], "bomb"], ["x", "Nailmaker", [["flat", 2.8], ["dmg", 2.0], ["arm", 2.0]], "impale"],
	["helm", "Crown of the Drowned Jarl", [["life", 2.2], ["sk", 1.0], ["res", 2.0]], ""], ["helm", "One-Eye's Hood", [["xp", 2.4], ["mf", 2.4], ["cdr", 1.8]], ""], ["armor", "Hide of Nidhogg", [["hp", 2.4], ["thorn", 3.0], ["arm", 2.2]], ""], ["armor", "Shroud of Hel", [["life", 2.4], ["dmg", 1.8], ["reg", 2.6]], ""],
	["gloves", "Hands of the Strangler", [["as", 2.6], ["critd", 2.2], ["ls", 1.6]], ""], ["boots", "Sleipnir's Tread", [["ms", 2.8], ["mf", 2.0], ["hp", 1.8]], ""], ["ring", "Andvari's Debt", [["mf", 3.2], ["gf", 3.4], ["crit", 1.6]], ""], ["ring", "Draupnir", [["dmg", 2.2], ["crit", 2.2], ["critd", 2.0]], ""], ["amulet", "Tears of the Norns", [["sk", 1.0], ["cdr", 2.2], ["area", 2.0]], ""]]
## relics: name, line, affixes, ability cast on its own every few seconds
const RELIC := [["Emberheart", "Still beating. Still furious.", [["e2", 2.0], ["life", 1.5]], "muspel"], ["Frostbell", "Rings once for each of the dead.", [["e3", 2.0], ["res", 1.8]], "nova"], ["The Drowned Compass", "It never points north.", [["mf", 2.6], ["ms", 1.6]], "sunder"], ["Eye of the Storm", "It blinks before lightning.", [["e4", 2.2], ["crit", 1.6]], "verdict"], ["Briar Crown", "Worn by the last king of nothing.", [["thorn", 3.0], ["hp", 2.0]], "snare"], ["Hourglass of Dusk", "The sand falls up.", [["cdr", 2.6], ["xp", 1.8]], "maelst"], ["Dragon's Tooth", "Pulled, not found.", [["dmg", 2.0], ["critd", 2.2]], "lances"], ["Moonwell Lantern", "Lights only what hunts you.", [["area", 2.0], ["reg", 2.4]], "fenrir"], ["Grave Chalice", "Drink, and owe.", [["ls", 2.4], ["life", 1.6]], "miasma"], ["Raven Mask", "It remembers faces.", [["crit", 2.0], ["e5", 2.0]], "raven"], ["Star Astrolabe", "Charts a sky that burned.", [["sk", 1.0], ["area", 1.8]], "valk"], ["Golem Core", "Warm to the touch.", [["arm", 3.0], ["hp", 2.4]], "shieldw"], ["Phoenix Feather", "Cannot be burned twice.", [["e2", 2.0], ["reg", 3.0]], "cinder"], ["Tidehorn", "Blow it and something answers.", [["res", 2.4], ["life", 1.8]], "sunder"], ["Witch's Key", "Opens people.", [["sk", 1.0], ["e5", 1.8]], "hex"], ["Weeping Tablet", "The last line is your name.", [["cdr", 2.0], ["dmg", 1.8]], "fissure"], ["Serpent Ring", "It has already eaten its tail.", [["e6", 2.4], ["ls", 1.6]], "plague"], ["Void Cube", "Heavier every night.", [["e5", 2.4], ["critd", 1.8]], "maelst"], ["Windrunner's Boot", "The other one got away.", [["ms", 3.0], ["as", 1.8]], "knives"], ["World Seed", "Plant it when all this is over.", [["life", 2.4], ["xp", 2.0]], "einher"]]
## the dead and the living. hp, dmg, speed, reach, style, size, gore
const MOB := [
	{"n": "Draugr", "hp": 1.25, "dm": 1.0, "sp": 1.9, "r": 1.35, "st": "m", "rate": 1.5, "fr": [8, 6, 4], "gore": "b", "rad": 0.42, "h": 58},
	{"n": "Bone Hunter", "hp": 0.8, "dm": 0.9, "sp": 1.8, "r": 7.0, "st": "a", "rate": 2.1, "fr": [6, 6, 4], "gore": "o", "rad": 0.36, "h": 58},
	{"n": "Dire Wolf", "hp": 0.85, "dm": 0.85, "sp": 3.5, "r": 1.4, "st": "m", "rate": 1.15, "fr": [8, 6, 4], "gore": "b", "rad": 0.45, "h": 34},
	{"n": "Grave Shaman", "hp": 0.9, "dm": 1.2, "sp": 1.6, "r": 6.5, "st": "c", "rate": 2.4, "fr": [6, 6, 4], "gore": "b", "rad": 0.4, "h": 64},
	{"n": "Troll", "hp": 3.6, "dm": 2.0, "sp": 1.7, "r": 1.8, "st": "h", "rate": 2.3, "fr": [6, 6, 4], "gore": "b", "rad": 0.7, "h": 74},
	{"n": "Crypt Spider", "hp": 0.7, "dm": 0.75, "sp": 2.9, "r": 1.35, "st": "m", "rate": 1.2, "fr": [6, 6, 4], "gore": "v", "rad": 0.5, "h": 26},
	{"n": "Barrow Wight", "hp": 1.0, "dm": 1.1, "sp": 2.2, "r": 1.5, "st": "m", "rate": 1.6, "fr": [6, 6, 4], "gore": "o", "rad": 0.4, "h": 56},
	{"n": "Nisse", "hp": 0.42, "dm": 0.6, "sp": 2.9, "r": 1.2, "st": "m", "rate": 1.1, "fr": [6, 6, 4], "gore": "b", "rad": 0.3, "h": 38},
	{"n": "Ratatosk", "hp": 6.5, "dm": 0.0, "sp": 4.3, "r": 0.0, "st": "f", "rate": 9.0, "fr": [6, 6, 4], "gore": "b", "rad": 0.42, "h": 40}]
const BOSSES := [
	{"n": "Halvard, the Drowned Jarl", "hp": 37.5, "dm": 1.30, "sp": 1.85, "r": 2.4, "rad": 1.0, "h": 126, "gore": "b", "el": 6, "say": "The tide took my hall. It will take you too."},
	{"n": "Grimulda, Mother of Broods", "hp": 38.0, "dm": 1.60, "sp": 2.3, "r": 2.6, "rad": 1.6, "h": 125, "gore": "v", "el": 6, "say": "The eggs above you stir."},
	{"n": "Thrymgar, Who Holds the Winter", "hp": 34.0, "dm": 1.75, "sp": 1.7, "r": 2.8, "rad": 1.1, "h": 118, "gore": "b", "el": 3, "say": "Small. Warm. Not for long."},
	{"n": "Hel's Regent", "hp": 36.0, "dm": 1.95, "sp": 1.7, "r": 7.0, "rad": 0.9, "h": 104, "gore": "o", "el": 5, "say": "You are early. The dead do not mind."},
	{"n": "Surtr's Last Son", "hp": 34.0, "dm": 1.90, "sp": 2.0, "r": 3.1, "rad": 1.35, "h": 154, "gore": "b", "el": 2, "say": "Everything you love is kindling."}]
const RAT := 8
## things that happen out there. name, what to do, what the button says, its colour
const HAPPEN := [["The singing stone", "Stand inside the ring until it is done", "Wake it", 4], ["Cursed chest", "Kill them before the curse closes", "Open it", 5], ["An open grave", "He was the best of them. Prove it", "Challenge", 3], ["Pedlar under attack", "Save what is left of him", "", 2]]
## hidden places. name, stone, floor, light, tint, who lives there, the mouth of it
const HOLLOW := [["Wolf Den", 1, 7, [0.20, 0.19, 0.15], "e0d8c0", [2, 2, 2], "cavern"], ["Spider Hole", 1, 7, [0.15, 0.21, 0.10], "d8e8b8", [5, 5], "cavern"], ["Forgotten Barrow", 0, 6, [0.15, 0.20, 0.22], "c8d8e0", [0, 1, 0], "barrow"], ["Bone Cellar", 0, 6, [0.24, 0.18, 0.12], "ecd8b8", [1, 0, 3], "barrow"], ["Nisse Warren", 1, 7, [0.26, 0.17, 0.09], "f0d0a0", [7, 7, 7], "cavern"], ["Shaman's Pit", 1, 7, [0.26, 0.10, 0.09], "f0c0b0", [3, 0, 7], "cavern"], ["Troll Cellar", 1, 7, [0.16, 0.20, 0.13], "d0e0c0", [4, 7, 4], "cavern"], ["Wight Crypt", 0, 6, [0.13, 0.17, 0.27], "c0d0f0", [6, 6, 1], "barrow"], ["Drowned Chapel", 0, 6, [0.10, 0.23, 0.21], "b8e8dc", [6, 0, 5], "barrow"], ["Ratatosk's Larder", 1, 7, [0.28, 0.22, 0.11], "ffe0b0", [7, 2], "cavern"]]
const FIRE := {0: "Burnt Oathman", 3: "Kindler", 4: "Slag Brute", 7: "Cinder Imp"} # what the old names have become in the south
const BSET := [["The tide rises", "One gap in every wave"], ["The brood closes in", "One lane stays open"], ["Winter breathes", "Run with it"], ["Every stone a grave", "Then the other stones"], ["The floor burns", "Stand in the gold"]]
const ELITE := {"swift": ["Fleetfoot", 4], "ember": ["Emberblood", 2], "ward": ["Spellwarded", 7], "leech": ["Bloodfed", 1], "storm": ["Stormtouched", 4], "frost": ["Rimebound", 3], "plague": ["Pestilent", 6], "brute": ["Oxen-strong", 0]}
const ENAME := ["Skarde", "Ulfgrim", "Ragnfast", "Hakon", "Bloodgutter", "Ysolf", "Knut the Grey", "Brynhollow", "Gorm", "Svart", "Eitri", "Vidkun", "Thralla", "Old Asbjorn", "Kettil", "Hrafnkel"]
const EEPI := ["Bonechewer", "the Unburied", "Oathless", "Childless", "Eye-Eater", "the Patient", "Hollowheart", "Ninefingers", "the Late", "Marrowlick", "Kin-Eater", "the Loud"]
const AREAS := [
	{"n": "Skarnmoor", "lv": [1, 8], "base": 0, "alt": 7, "amb": [0.50, 0.50, 0.58], "trees": ["dead1", "dead2", "dead4", "dead5", "moor1", "fir1", "fir2"], "rocks": ["rock1", "rock2", "rock3"], "rune": "rune", "mobs": [0, 7, 2, 1], "tint": "ffffff", "zones": ["Gallows Heath", "The Weeping Stones", "Barrow Down"], "seed": 11, "elder": "elder", "who": "Hrolf Ashbeard", "hub": "Skarnholt", "talk": "The barrow is open and the Jarl walks. Pull your weight on the moor first. Pick your work, any of it, and then we talk about the door.", "dun": {"n": "Barrow of the Drowned Jarl", "lv": 9, "st": 0, "fl": 6, "boss": 0, "mobs": [0, 1, 6, 7], "ent": "barrow", "amb": [0.13, 0.20, 0.20], "tint": "c8d8c8", "seed": 101}},
	{"n": "Hrafnwood", "lv": [10, 18], "base": 2, "alt": 0, "amb": [0.52, 0.45, 0.40], "trees": ["aut1", "aut2", "aut3", "dead3", "dead4"], "rocks": ["rock1", "rock2", "rock3"], "rune": "rune", "mobs": [2, 5, 3, 0, 4], "tint": "ffe8d0", "zones": ["Crowfall", "The Red Eaves", "Widow's Hollow"], "seed": 27, "elder": "elder2", "who": "Sigurd Crow-Friend", "hub": "Hrafnholt", "talk": "Something has been spinning in these woods since the first frost. Thin it out. Then find the hollow and end what laid it.", "dun": {"n": "The Broodhollow", "lv": 20, "st": 1, "fl": 7, "boss": 1, "mobs": [5, 5, 7, 3], "ent": "cavern", "amb": [0.17, 0.21, 0.09], "tint": "d8e0b8", "seed": 102}},
	{"n": "Jotunfell", "lv": [20, 27], "base": 3, "alt": 7, "amb": [0.50, 0.55, 0.68], "trees": ["sfir1", "sfir2", "dead2", "dead5"], "rocks": ["srock1", "srock2"], "rune": "runef", "mobs": [2, 6, 4, 0, 1], "tint": "c8dcf4", "zones": ["The White Steps", "Trollgrave", "Breathless Pass"], "seed": 43, "elder": "elder3", "who": "Eyvind Frostlung", "hub": "Kaldrhus", "talk": "Talk little up here. It costs heat. The giants woke hungry. Do what you can on the slopes, then take the hall.", "dun": {"n": "Rimehall", "lv": 29, "st": 2, "fl": 9, "boss": 2, "mobs": [6, 4, 1, 2], "ent": "cavern", "amb": [0.24, 0.34, 0.46], "tint": "d8e8ff", "seed": 103}},
	{"n": "Muspel's Scar", "lv": [30, 37], "base": 4, "alt": 7, "amb": [0.50, 0.38, 0.34], "trees": ["char1", "char2"], "rocks": ["arock1", "arock2"], "rune": "runea", "mobs": [7, 4, 3, 6, 0], "tint": "ffb89c", "zones": ["Cinder March", "The Bone Kilns", "Throat of the World"], "seed": 59, "elder": "elder4", "who": "Torgar Cinderhand", "hub": "Askheim", "talk": "End of the road. Past here there's fire and the thing that lights it. Earn the way in, same as everyone.", "dun": {"n": "The Cinder Throne", "lv": 37, "st": 0, "fl": 4, "boss": 4, "mobs": [3, 4, 0, 7], "ent": "barrow", "amb": [0.32, 0.13, 0.07], "tint": "ffc0a0", "seed": 104}, "dun2": {"n": "Hel's Undercroft", "lv": 34, "st": 0, "fl": 6, "boss": 3, "mobs": [6, 3, 0, 1], "ent": "barrow", "amb": [0.20, 0.11, 0.28], "tint": "d0b8e8", "seed": 105}}]
## tasks per area. choose any five, then the dungeon. t: kill (mob), elite, zone, shrine, chest, item (drops from mob), bounty, any
## the sky over each country: how the light moves, its colour in each of the three zones, and the sun behind it
const SKY := [ # real daylight, a different one over every country. day: how far the sun lifts it all
	{"m": 1, "day": [1.94, 1.80, 1.70], "z": [Color(0.84, 0.84, 0.75), Color(0.72, 0.79, 0.84), Color(0.79, 0.69, 0.69)], "sun": [Color(1.10, 1.04, 0.86), Color(0.91, 0.98, 1.02), Color(1.06, 0.89, 0.77)], "air": "mote"},
	{"m": 2, "day": [1.86, 1.79, 1.70], "z": [Color(0.84, 0.75, 0.62), Color(0.84, 0.68, 0.56), Color(0.66, 0.74, 0.60)], "sun": [Color(1.28, 1.12, 0.86), Color(1.26, 0.98, 0.77), Color(1.00, 1.06, 0.79)], "air": "leaf"},
	{"m": 3, "day": [1.12, 1.21, 1.27], "z": [Color(0.67, 0.69, 0.74), Color(0.60, 0.63, 0.67), Color(0.59, 0.58, 0.62)], "sun": [Color(0.44, 0.88, 0.69), Color(0.48, 0.76, 0.93), Color(0.70, 0.56, 0.84)], "air": "snow"},
	{"m": 4, "day": [1.76, 1.74, 1.74], "z": [Color(0.66, 0.67, 0.74), Color(0.62, 0.68, 0.76), Color(0.68, 0.63, 0.70)], "sun": [Color(1.11, 0.64, 0.37), Color(0.99, 0.73, 0.52), Color(1.15, 0.61, 0.34)], "air": "ember"}]
const TASKS := [ # what kind, which one, how many, its name, what they say about it
	[["kill", 0, 12, "Lay the draugr down", "They get up. Put them back."], ["ev", 3, 2, "The pedlars' road", "They carry salt and gossip. We need both."], ["burst", 5, 3, "Two birds, one axe", "My father could drop five with one swing. So he said."], ["quick", 0, 4, "Before they know it", "Eight seconds. After that they start shouting for their cousins."], ["shrine", 0, 5, "Quiet the stones", "The runestones hum at night. Break the hum."], ["hollow", 0, 2, "Under the hill", "Two of the hidden places. Go down, come back up."], ["pot", 0, 15, "Leave them nothing", "Every urn on the moor is somebody's dinner. Not theirs."], ["bounty", 0, 1, "Bounty: Ulfgrim Bonechewer", "He has my brother's axe. And some of my brother."]],
	[["kill", 5, 15, "Burn out the nests", "Spiders. Boots on."], ["ev", 0, 3, "Songs for the stones", "They only sing if someone stays to listen."], ["streak", 40, 2, "Do not stop", "The wood counts. Make it lose count."], ["quick", 0, 6, "No time to scream", "The wood carries sound. Do not let it."], ["shrine", 0, 6, "Topple the rune circle", "Mind the last one."], ["hollow", 0, 3, "What sleeps in the roots", "Three hidden places. Wake whatever is in them."], ["dodge", 0, 15, "Light on your feet", "She strikes where you were. Be somewhere else."], ["bounty", 1, 1, "Bounty: Brynhollow the Patient", "She waits by the hollow tree. Do not make her wait."]],
	[["kill", 6, 15, "Unhaunt the pass", "Wights. They were climbers once."], ["ev", 2, 3, "Old quarrels", "Open graves, up on the slope. Each one wants a fight before it will close."], ["burst", 8, 5, "Avalanche", "Eight at once. The mountain does it before breakfast."], ["quick", 0, 8, "Faster than the cold", "Whoever stands still up here stays."], ["shrine", 0, 7, "Wake the beacons", "Rime stones, dark too long."], ["hollow", 0, 3, "Lost sledges", "The drivers went to ground. Find the holes they crawled into."], ["sober", 0, 4, "Cold water only", "Four champions, one after another, and not a sip between them."], ["bounty", 2, 1, "Bounty: Kettil Ninefingers", "He sold the pass. Get the price back."]],
	[["kill", 7, 18, "Ash vermin", "They breed in the vents."], ["ev", 1, 3, "Cursed iron", "Chests that bite. Open them anyway."], ["burst", 12, 4, "Kindling", "Twelve at once. The fire keeps score, and so do I."], ["quick", 0, 10, "Outrun the fire", "It is already moving. So should you be."], ["shrine", 0, 7, "Crack the fire-runes", "They hold the gate shut."], ["pillar", 0, 1, "Let him break his own house", "When a lord charges, stand where he will hit something solid."], ["hollow", 0, 4, "Down the throat", "Four vents, and something living in every one."], ["bounty", 3, 1, "Bounty: Svart Kin-Eater", "The last of the old jarls. Be quick, he will not be."]]]
const TASK2 := [{1: 32, 2: 9, 6: 2}, {1: 28, 2: 24, 6: 3}, {1: 30, 2: 30, 6: 4}, {1: 30, 2: 24, 5: 5}] # what these places on the board asked for before, for heroes who had begun them
## the road through it: [what kind of step, which one, what to do in plain words, what is said when it is done, and why it mattered]
const QUEST := [
	[["talk", 0, "Speak to Hrolf Ashbeard", "", ""], ["reach", 0, "Find the Weeping King", "The Weeping King", "The Jarl took his crown. The stone never got over it."], ["slay", 0, "Kill Grimnir Gravethief at the gallows", "The Gravethief is dead", "He wore the barrow key around his neck. Now you do."],
		["event", 1, "Beat the clock on a cursed chest", "The lid bites back", "Inside was a ring of keys, all of them wet. The Jarl locked his own men in before the tide came."], ["hollow", 0, "Clear one hidden dungeon", "One less hole in the hill", "Scratched on its wall: the Jarl only drowns those who stand still."], ["boss", 0, "Kill the Drowned Jarl in his barrow", "", ""], ["go", 1, "Travel to Hrafnwood", "", ""]],
	[["talk", 0, "Speak to Sigurd Crow-Friend", "", ""], ["event", 0, "Hold the ring at a singing stone", "The stone remembers you", "For thirty breaths nothing in the wood could hear her."], ["reach", 0, "Find the Spider's Larder", "The Larder", "Five of them were Sigurd's sons. She is saving them for later."],
		["hollow", 0, "Clear one hidden dungeon", "The way under the roots", "Somebody dug toward her nest, and stopped digging."], ["slay", 0, "Kill Skarde Crowfeeder at the raven tree", "The Crowfeeder is dead", "He was the one who led them to her, for silver."], ["event", 3, "Save a pedlar under attack", "The pedlar lives", "He sold her lamp oil for years. He says fire is the one thing she runs from."], ["boss", 1, "Kill Grimulda in the Broodhollow", "", ""], ["go", 2, "Travel to Jotunfell", "", ""]],
	[["talk", 0, "Speak to Eyvind Frostlung", "", ""], ["event", 1, "Beat the clock on a cursed chest", "The ice lets go", "Inside was a frozen map with one ship marked on it."], ["slay", 0, "Kill Hrimgerd at the frozen ship", "Hrimgerd is dead", "She burned the ships so that nobody could leave the winter."],
		["hollow", 0, "Clear one hidden dungeon", "Warm hands", "Somebody left dry wood and a map of Rimehall."], ["reach", 0, "Find the Fallen Giant", "He sat down to rest", "Even giants came here to beg. Thrymgar let him wait."], ["event", 2, "Win a duel at an open grave", "He can sleep now", "He told you which door of the hall does not creak."], ["boss", 2, "Kill Thrymgar in Rimehall", "", ""], ["go", 3, "Travel to Muspel's Scar", "", ""]],
	[["talk", 0, "Speak to Torgar Cinderhand", "", ""], ["hollow", 0, "Clear one hidden dungeon", "The last cool place", "Drink. There is no more water after this."], ["event", 0, "Hold the ring at a singing stone", "It still knows the old song", "The fire stayed outside the ring. It listened too."],
		["slay", 0, "Kill Brand Ashmouth at the iron idol", "Brand Ashmouth is dead", "The idol has nobody left to feed it."], ["reach", 0, "Find the Bone Kiln", "The Kiln", "This is where the armies went. It never went out."], ["boss2", 3, "Kill Hel's Regent in the Undercroft", "The Regent is dead twice over", "He was not guarding the dead. He was keeping them out of the fire."], ["event", 2, "Win a duel at an open grave", "The last king of men", "He gave you the key to the throne. He had been guarding it from himself."], ["boss", 4, "Kill Surtr's Last Son on the Cinder Throne", "", ""], ["end", 0, "Go under the world, through the waygate", "", ""]]]
const QCHAMP := ["Grimnir Gravethief", "Skarde Crowfeeder", "Hrimgerd", "Brand Ashmouth"]
const GIANT := ["weeper", "larder", "fallen", "kiln"]
const QMARK := ["gallows", "roost", "prow", "idol"]
const QUP := [0.75, 0.62, 0.58, 0.60] # the main road alone does not make you strong enough for what is at the end of it. the hidden dungeons do
const HOLLOWXP := 0.42 # of a level, for clearing one that is your size
static func gap(foe: int, you: int) -> int: return maxi(0, foe - you - 1) # levels you are short. the first one is free
const QXP := {"talk": 0.12, "reach": 0.45, "event": 0.6, "slay": 0.7, "hollow": 0.6, "boss": 1.0, "boss2": 0.9, "go": 0.15, "end": 0.0}
const MANY := ["draugr", "bone hunters", "dire wolves", "grave shamans", "trolls", "crypt spiders", "barrow wights", "nisse"]
## Helgrind, the gate under every camp: the same few halls, never the same rules. [name, what it does]
const DEEP := {
	"swift": ["The Hurried Dead", "Everything down here moves a quarter faster."],
	"thick": ["Old Bone", "The dead have half again as much life."],
	"crowd": ["Standing Room", "The packs are half as big again."],
	"burst": ["Bad Air", "Whatever dies bursts a moment later. Do not stand over your work."],
	"banner": ["Every Banner", "Most packs are led by a champion."],
	"dark": ["No Torches", "You see what is near you, and nothing else."],
	"frost": ["The Breath", "Every few seconds the cold finds where you stand."],
	"dry": ["Bitter Flask", "Your flask gives half of what it should."],
	"warded": ["Oath-Warded", "Champions raise their wards twice as often, and the dead hit harder."]}
static func deep_mods(d: int, s: int) -> Array: # the same depth on the same night is the same for everyone in the party
	var rg := RandomNumberGenerator.new(); rg.seed = s * 131 + d * 7; var k := DEEP.keys(); var o: Array = []; var n := 0 if d < 2 else 1 if d < 6 else 2 if d < 13 else 3 if d < 22 else 4
	while o.size() < n: var q: String = k[rg.randi() % k.size()]; if not o.has(q): o.append(q)
	return o
static func deep_find(d: int, mods: Array) -> float: return d * 2.0 + mods.size() * 14.0
static func hp_at(l: int) -> float: return (11.0 * pow(1.162, l - 1) + 4.2 * l) * (lerpf(1.15, 2.0, clampf((l - 1) / 9.0, 0.0, 1.0)) if l < 10 else lerpf(2.0, 1.8, (l - 10) / 6.0) if l < 16 else lerpf(1.8, 2.7, (l - 16) / 9.0) if l < 25 else lerpf(2.7, 2.2, clampf((l - 25) / 12.0, 0.0, 1.0)))
static func mass(l: int) -> float: # early on every one of them is a fight. later they come in crowds, and a crowd is made of small pieces
	return lerpf(1.0, 0.52, clampf((l - 7) / 26.0, 0.0, 1.0)) if l <= 33 else lerpf(0.52, 0.36, clampf((l - 33) / 12.0, 0.0, 1.0))
const BOON := [["Might", "25% more damage"], ["Haste", "15% faster"], ["Plenty", "60% more magic find"], ["Mending", "your wounds close"]] # what a standing stone lets go of when it breaks, for a minute. the rune on it says which
const FLOOR := {1: "A rune ring on the floor: champions hold this room", 3: "A blood trail: a big pack is near", 4: "A stolen rug: somebody keeps his treasure here", 7: "Gold underfoot: there is treasure in here"} # floors mean something. said once each
const RUSH := [[200, 0.35], [100, 0.27], [50, 0.20], [25, 0.14], [10, 0.08]] # kills without stopping, and how much quicker they make you
static func rush(n: int) -> float:
	for e in RUSH: if n >= int(e[0]): return e[1]
	return 0.0
const STEP := [5, 10, 15, 20] # when a weapon has been in your hand long enough to do something new
const FEAT := { # and what it does
	"s": ["Your swings reach further", "Your swings cut far wider", "Every third swing throws a wave ahead of you", "Every swing throws a wave ahead of you"], "a": ["Your swings reach further", "Your swings cut all the way around you", "Every third swing throws a wave ahead of you", "Every swing throws a wave ahead of you"],
	"d": ["Your stabs reach further", "Your stabs catch everyone in front of you", "Every third stab throws a wave ahead of you", "Every stab throws a wave ahead of you"], "c": ["Your claws reach further", "Your claws catch everyone in front of you", "Every third swipe throws a wave ahead of you", "Every swipe throws a wave ahead of you"],
	"b": ["Arrows go through one more enemy", "You loose two arrows at once", "You loose three arrows at once", "You loose five arrows at once"], "x": ["Bolts go through one more enemy", "You fire two bolts at once", "You fire three bolts at once", "You fire five bolts at once"],
	"t": ["Your fire bursts wider", "You throw two fires at once", "You throw three fires at once", "You throw five fires at once"], "n": ["Your sparks go through one enemy", "You throw two sparks at once", "You throw three sparks at once", "You throw five sparks at once"]}
static func step_at(ml: int) -> int: return 4 if ml >= 20 else 3 if ml >= 15 else 2 if ml >= 10 else 1 if ml >= 5 else 0
static func dm_at(l: int) -> float: return (6.4 * pow(1.112, l - 1) + 1.7 * l) * lerpf(0.55, 1.0, clampf((l - 1) / 14.0, 0.0, 1.0)) * (1.0 + 0.08 * clampf((l - 19) / 12.0, 0.0, 1.0)) # kind at first
static func wd_at(l: int) -> float: return 6.2 * pow(1.118, l - 1) + 1.1 * l
static func xp_at(l: int) -> float: return 7.0 * pow(1.115, l - 1) + 3.0 * l
static func need(l: int) -> int: return int((1.0 - 0.30 * clampf((l - 10) / 3.0, 0.0, 1.0) * clampf((21 - l) / 3.0, 0.0, 1.0)) * xp_at(l) * (4.0 + 9.0 * pow(l, 1.52)) * (lerpf(1.0, 0.95, (l - 5) / 13.0) if l < 18 else lerpf(0.95, 1.06, clampf((l - 18) / 10.0, 0.0, 1.0))))
static func wneed(l: int) -> int: return int(24 + 20.0 * pow(l, 1.4))
static func num(v: float) -> String:
	if v >= 1e6: return "%.1fm" % (v / 1e6)
	if v >= 1e4: return "%.1fk" % (v / 1e3)
	return str(int(round(v)))
