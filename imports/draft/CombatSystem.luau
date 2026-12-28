--!strict
-- imports/draft/CombatSystem.luau
-- Draft sistem combat melee kartun (Pedang, Palu, Tongkat) vs 3 mutan & Bos Beruang 3 fase (AG-D27).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local ServerValidation = if ServerFolder and ServerFolder:FindFirstChild("ServerValidation") then require((ServerScriptService :: any).SeedHunt.ServerValidation) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { ServerValidation, RemoteRegistry }
-- [/AG-T8]

export type WeaponId = "Pedang" | "Palu" | "Tongkat"
export type EnemyType = "SerigalaMutan" | "LabaLabaMutan" | "UlarMutan" | "BosBeruang"

export type WeaponSpec = {
	id: WeaponId,
	damage: number,
	cooldownSeconds: number,
	rangeStuds: number,
	aoeRadiusStuds: number,
	slowFactor: number?,
	slowDurationSeconds: number?,
}

export type EnemyEntity = {
	id: string,
	enemyType: EnemyType,
	hp: number,
	maxHp: number,
	phase: number,
	attackCooldown: number,
	slowUntil: number,
	defeated: boolean,
}

export type LootDrop = {
	coins: number,
	seeds: { [string]: number }?,
	rareItem: string?,
}

local CombatSystem = {}

CombatSystem.Weapons = {
	Pedang = { id = "Pedang", damage = 18, cooldownSeconds = 0.45, rangeStuds = 7, aoeRadiusStuds = 0 },
	Palu = { id = "Palu", damage = 32, cooldownSeconds = 1.1, rangeStuds = 8, aoeRadiusStuds = 7 },
	Tongkat = { id = "Tongkat", damage = 22, cooldownSeconds = 0.75, rangeStuds = 10, aoeRadiusStuds = 0, slowFactor = 0.55, slowDurationSeconds = 3 },
} :: { [WeaponId]: WeaponSpec }

CombatSystem.EnemyStats = {
	SerigalaMutan = { maxHp = 80, lootCoins = 45, lootSeed = "Stroberi" },
	LabaLabaMutan = { maxHp = 110, lootCoins = 65, lootSeed = "Labu" },
	UlarMutan = { maxHp = 95, lootCoins = 55, lootSeed = "Labu" },
	BosBeruang = { maxHp = 600, lootCoins = 500, lootSeed = "Cabai", rareItem = "TrofiBeruang" },
}

local lastAttackAt: { [number]: number } = {}

function CombatSystem.createEnemy(id: string, enemyType: EnemyType): EnemyEntity
	local spec = CombatSystem.EnemyStats[enemyType]
	return {
		id = id,
		enemyType = enemyType,
		hp = spec.maxHp,
		maxHp = spec.maxHp,
		phase = 1,
		attackCooldown = if enemyType == "BosBeruang" then 1.6 else 1.2,
		slowUntil = 0,
		defeated = false,
	}
end

local function updateBossPhase(entity: EnemyEntity): ()
	if entity.enemyType ~= "BosBeruang" or entity.defeated then
		return
	end
	local ratio = entity.hp / entity.maxHp
	if ratio <= 0.33 then
		entity.phase = 3
		entity.attackCooldown = 0.9
	elseif ratio <= 0.66 then
		entity.phase = 2
		entity.attackCooldown = 1.2
	else
		entity.phase = 1
	end
end

function CombatSystem.defeatEntity(entity: EnemyEntity): LootDrop
	entity.defeated = true
	entity.hp = 0
	local spec = CombatSystem.EnemyStats[entity.enemyType]
	local seeds: { [string]: number } = {}
	seeds[spec.lootSeed] = 1
	return {
		coins = spec.lootCoins,
		seeds = seeds,
		rareItem = spec.rareItem,
	}
end

function CombatSystem.takeDamage(entity: EnemyEntity, amount: number): (boolean, LootDrop?)
	if entity.defeated or amount <= 0 then
		return entity.defeated, nil
	end
	entity.hp = math.max(0, entity.hp - math.floor(amount))
	if entity.hp == 0 then
		return true, CombatSystem.defeatEntity(entity)
	end
	updateBossPhase(entity)
	return false, nil
end

function CombatSystem.attack(
	attackerUserId: number,
	weaponId: WeaponId,
	targets: { EnemyEntity },
	now: number?
): (boolean, { LootDrop }, string?)
	local weapon = CombatSystem.Weapons[weaponId]
	if not weapon then
		return false, {}, "invalid_weapon"
	end
	local ts = now or os.clock()
	local prev = lastAttackAt[attackerUserId]
	if prev and (ts - prev) < weapon.cooldownSeconds then
		return false, {}, "attack_cooldown"
	end
	lastAttackAt[attackerUserId] = ts

	local drops: { LootDrop } = {}
	local hitCount = if weapon.aoeRadiusStuds > 0 then #targets else math.min(1, #targets)
	for i = 1, hitCount do
		local enemy = targets[i]
		if not enemy.defeated then
			if weapon.slowDurationSeconds then
				enemy.slowUntil = ts + weapon.slowDurationSeconds
			end
			local died, loot = CombatSystem.takeDamage(enemy, weapon.damage)
			if died and loot then
				table.insert(drops, loot)
			end
		end
	end

	return true, drops, nil
end

do
	local boss = CombatSystem.createEnemy("boss_1", "BosBeruang")
	CombatSystem.takeDamage(boss, 250)
	assert(boss.phase == 2, "Boss must transition to phase 2 below 66% HP")
	CombatSystem.takeDamage(boss, 200)
	assert(boss.phase == 3, "Boss must transition to phase 3 below 33% HP")

	local wolf = CombatSystem.createEnemy("w1", "SerigalaMutan")
	local okHit, drops = CombatSystem.attack(99, "Palu", { wolf }, 1000)
	assert(okHit and #drops == 0 and wolf.hp == 48, "Hammer damage failed")
end

return CombatSystem
