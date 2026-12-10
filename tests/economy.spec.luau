-- Unit tests for src/shared/Economy.luau. Run: lune run tests/economy.spec.luau
local Economy = require("../src/shared/Economy")

local passed, failed = 0, 0
local function check(name: string, cond: boolean)
	if cond then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. name)
	end
end

check("tier1 income is 1", Economy.incomeOfTier(1) == 1)
check("tier0 income is 0", Economy.incomeOfTier(0) == 0)
for t = 1, 34 do
	check("merging is profitable at tier " .. t, Economy.incomeOfTier(t + 1) > 2 * Economy.incomeOfTier(t))
end
check("board income sums", Economy.boardIncome({ ["1"] = 1, ["2"] = 2 }) == 1 + Economy.incomeOfTier(2))
check("spawn interval decreases", Economy.spawnInterval(5, false) < Economy.spawnInterval(0, false))
check("spawn interval floor", Economy.spawnInterval(100, true) >= Economy.SPAWN_MIN_INTERVAL)
check("vip faster", Economy.spawnInterval(0, true) < Economy.spawnInterval(0, false))
check("spawn upgrade max", Economy.spawnUpgradeCost(Economy.SPAWN_UPGRADE_MAX) == nil)
check("quality locked early", Economy.qualityUpgradeCost(0, 3, 35) == nil)
check("quality unlocks at best 6", Economy.qualityUpgradeCost(0, 6, 35) ~= nil)
check("quality capped by max tier", Economy.qualityUpgradeCost(34, 99, 35) == nil)
check("slot cost cap", Economy.slotCost(12, 12) == nil)
check("slot cost grows", (Economy.slotCost(1, 12) :: number) > (Economy.slotCost(0, 12) :: number))
check("multiplier base", Economy.multiplier(0, 1.8, false, false, 1) == 1)
check("multiplier stacks", math.abs(Economy.multiplier(2, 1.8, true, true, 3) - 1.8 * 1.8 * 2 * 1.25 * 3) < 1e-9)
check("offline cap", Economy.offlineEarnings(10, 1e9, 7200, 0.25) == 18000)
check("offline zero", Economy.offlineEarnings(10, -5, 7200, 0.25) == 0)
check("daily grows", Economy.dailyReward(2, 0) > Economy.dailyReward(1, 0))
check("daily wraps after 7", Economy.dailyReward(8, 0) == Economy.dailyReward(1, 0))
check("codex bonus", math.abs(Economy.multiplier(0, 1.8, false, false, 1, 11, 0.05) - 1.5) < 1e-9)
check("format small", Economy.format(999) == "999")
check("format K", Economy.format(1500) == "1.50K")
check("format M", Economy.format(12_345_678) == "12.3M")
check("format big", Economy.format(1e30) ~= "")
check("format nan", Economy.format(0 / 0) == "0")

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
