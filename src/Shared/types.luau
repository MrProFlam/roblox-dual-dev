-- FROZEN CONTRACT - integrator-owned. Do not edit from a /pc1 or /pc2 run.

export type HeroId = "AegisPrime" | "Velocity" | "Inferno" | "Techstriker"
export type AbilitySlot = "Punch" | "Slot1" | "Slot2" | "Ultimate"
export type Phase = "HeroSelect" | "Prep" | "Wave" | "Dead"
export type UpgradeCategory = "Base" | "Powers"

export type PlayerData = {
	hero: HeroId?,
	cash: number,
	heroLevel: number,
	baseUpgrades: { [string]: number },
	powerRanks: { [string]: number },
	unlockedSlots: number,
	highestWave: number,
}

export type GameState = {
	phase: Phase,
	wave: number,
	secondsRemaining: number,
	cash: number,
	hero: HeroId?,
	heroLevel: number,
	powerRanks: { [string]: number },
	unlockedSlots: number,
	baseUpgrades: { [string]: number },
	health: number,
	maxHealth: number,
}

export type AbilityIntent = {
	slot: AbilitySlot,
	target: Vector3?,
	aim: Vector3?,
}

export type UpgradeRequest = {
	category: UpgradeCategory,
	key: string,
}

export type HitFeedback = {
	target: string,
	amount: number,
	critical: boolean,
	position: Vector3,
	kind: string,
}

export type Announcement = {
	kind: string, -- waveIncoming | waveCleared | powerUnlocked | boss | info
	text: string,
	duration: number,
}

export type EnemySnapshot = {
	id: number,
	kind: string,
	position: Vector3,
	health: number,
	maxHealth: number,
}

return {}
