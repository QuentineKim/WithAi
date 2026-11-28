-- TankEnemy.lua
-- 중장갑 적 클래스. 체력이 2이며 크기가 크고 격파 점수가 높다.

local class = require("class")
local EnemyModel = require("EnemyModel")
local BulletModel = require("BulletModel")

local TankEnemy = class(EnemyModel)
local SHRAPNEL_SPEED = 155
local SHRAPNEL_ANGLES = {
  math.pi * 0.25,
  math.pi * 0.75,
  -math.pi * 0.25,
  -math.pi * 0.75,
}

function TankEnemy:init(x, y)
  EnemyModel.init(self, x, y, "tank")
  self.w = 42
  self.h = 32
  self.hp = 2
  self.maxHp = 2
  self.scoreValue = 250
  self.diveSpeed = 140
end

--- 격파 시 대각선 4방향 소형 파편탄을 방출한다.
function TankEnemy:onDestroyed(enemyBullets)
  if not enemyBullets then
    return
  end
  local cx, cy = self:centerX(), self:centerY()
  for i = 1, #SHRAPNEL_ANGLES do
    local a = SHRAPNEL_ANGLES[i]
    enemyBullets[#enemyBullets + 1] = BulletModel(
      cx - 2,
      cy - 2,
      math.cos(a) * SHRAPNEL_SPEED,
      math.sin(a) * SHRAPNEL_SPEED,
      5,
      5,
      "enemy"
    )
  end
end

return TankEnemy
