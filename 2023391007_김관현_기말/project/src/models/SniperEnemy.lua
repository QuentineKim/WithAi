-- SniperEnemy.lua
-- R7 신규 적 클래스: 고속 직선 돌격형 저격수 (HP 1, 점수 200, 빠른 돌격 속도).

local class = require("class")
local EnemyModel = require("EnemyModel")
local BulletModel = require("BulletModel")

local SniperEnemy = class(EnemyModel)
local AIM_DURATION = 0.4
local SNIPER_BULLET_SPEED = 380

function SniperEnemy:init(x, y)
  EnemyModel.init(self, x, y, "sniper")
  self.w = 28
  self.h = 24
  self.hp = 1
  self.maxHp = 1
  self.scoreValue = 200
  self.diveSpeed = 340
  self.aimTimer = 0
  self.aimX = nil
  self.aimY = nil
  self.hasSniped = false
end

--- 돌격 진입 직후 0.4초간 플레이어 위치를 조준(붉은 예고선)한 뒤 고속 저격탄 1발을 발사한다.
function SniperEnemy:afterUpdate(dt, ctx)
  if self.aiState == "dive" and not self.hasSniped then
    if self.aimTimer <= 0 and not self.aimX then
      self.aimTimer = AIM_DURATION
      self.aimX = (ctx and ctx.playerX) or self:centerX()
      self.aimY = (ctx and ctx.playerY) or (self.y + 400)
    elseif self.aimTimer > 0 then
      self.aimTimer = self.aimTimer - dt
      if self.aimTimer <= 0 then
        self.aimTimer = 0
        self.hasSniped = true
        local cx, cy = self:centerX(), self:centerY()
        local dx = (self.aimX or cx) - cx
        local dy = (self.aimY or (cy + 400)) - cy
        local dist = math.sqrt(dx * dx + dy * dy)
        local vx, vy = 0, SNIPER_BULLET_SPEED
        if dist > 0 then
          vx = (dx / dist) * SNIPER_BULLET_SPEED
          vy = (dy / dist) * SNIPER_BULLET_SPEED
        end
        if ctx and ctx.enemyBullets then
          ctx.enemyBullets[#ctx.enemyBullets + 1] = BulletModel(cx - 2, cy, vx, vy, 5, 14, "enemy")
        end
        if ctx and ctx.emit then
          ctx.emit({ type = "sniper_shot", x = cx, y = cy })
        end
        self.aimX, self.aimY = nil, nil
      end
    end
  elseif self.aiState ~= "dive" then
    self.aimTimer = 0
    self.aimX, self.aimY = nil, nil
    self.hasSniped = false
  end
end

return SniperEnemy
