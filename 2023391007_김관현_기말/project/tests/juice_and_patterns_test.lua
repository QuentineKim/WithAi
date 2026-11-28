-- juice_and_patterns_test.lua
-- 기능 1~4 검증: 히트스톱/팝업 텍스트, 사운드 콜백 주입, SniperEnemy 조준선·저격탄, TankEnemy 4방향 파편탄, Graze 미사일 쿨다운 단축.
-- 실행: cd project/tests && lua juice_and_patterns_test.lua [src]

local helper = require("helper")
local app = arg[1] or "src"
helper.setup(app)

local GameModel = require("GameModel")
local BulletModel = require("BulletModel")
local EnemyFactory = require("EnemyFactory")
local EnemyView = require("EnemyView")
local EffectsView = require("EffectsView")
local PlayScene = require("PlayScene")

print(string.format("[juice_and_patterns_test] %s/", app))

helper.test("1. EffectsView: 돌격 격파 시 DIVE x2 팝업과 히트스톱이 발생하고 drawPopups 로 그려진다", function()
  local fx = EffectsView(helper.fixedRand(), 600, 800)
  fx:onEvent({ type = "enemy_destroyed", x = 200, y = 300, pts = 200, isDive = true })
  local hasPopup = (#fx.popups == 1) and (fx.popups[1].text == "DIVE x2! +200")
  local stopped = fx:consumeHitstop(0.016) == true
  local gfx = helper.fakeGfx()
  fx:drawPopups(gfx)
  local drew = helper.count(gfx, "printf") == 1
  fx:update(1.0)
  return hasPopup and stopped and drew and (#fx.popups == 0)
end)

helper.test("2. PlayScene: 일반 발사(fire)·유도 미사일(missile) 이벤트가 ctx.playSound 로 전달된다", function()
  local ctx = helper.fakeCtx()
  local played = {}
  ctx.playSound = function(name)
    played[#played + 1] = name
  end
  local scene = PlayScene(ctx)
  ctx.held["space"] = true
  ctx.held["x"] = true
  scene:update(1 / 60)
  local sawFire, sawMissile = false, false
  for i = 1, #played do
    if played[i] == "fire" then sawFire = true end
    if played[i] == "missile" then sawMissile = true end
  end
  return sawFire and sawMissile
end)

helper.test("3. SniperEnemy: 돌격 진입 시 0.4초 붉은 조준선을 그린 뒤 고속 저격탄 1발을 발사한다", function()
  local sniper = EnemyFactory.create("sniper", 200, 100)
  sniper.aiState = "dive"
  sniper.diveVx, sniper.diveVy = 0, 100
  local bullets, events = {}, {}
  local ctx = {
    playerX = 300,
    playerY = 700,
    height = 800,
    enemyBullets = bullets,
    emit = function(ev) events[#events + 1] = ev end,
  }
  sniper:update(0.1, ctx)
  local aiming = (sniper.aimTimer > 0) and (sniper.aimX == 300)
  local gfx = helper.fakeGfx()
  EnemyView.draw(gfx, { sniper })
  local drewLine = helper.count(gfx, "line") == 1

  -- 0.4초 경과 후 저격탄 1발 + sniper_shot 이벤트
  sniper:update(0.45, ctx)
  local firedOnce = (#bullets == 1) and (#events == 1) and (events[1].type == "sniper_shot")
  sniper:update(0.5, ctx)
  local noDuplicate = (#bullets == 1)
  return aiming and drewLine and firedOnce and noDuplicate
end)

helper.test("4. TankEnemy: 격파 시 4방향 대각선 파편탄이 enemyBullets 에 생성된다", function()
  local g = GameModel({ width = 600, height = 800, seed = 11 })
  local tank = EnemyFactory.create("tank", 200, 200)
  tank.hp = 1
  g.enemies = { tank }
  g.enemyBullets = {}
  g.bullets = { BulletModel(210, 210, 0, -400, 4, 12, "player") }
  g:update(1 / 60, { move = 0, fire = false })
  return (not tank.alive) and (#g.enemyBullets == 4)
end)

helper.test("5. Graze: 적 탄환 스침 시 미사일 쿨다운이 0.5초 즉시 단축된다", function()
  local g = GameModel({ width = 600, height = 800, seed = 13 })
  g.enemies = {}
  g.missileCooldown = 0.6
  -- 플레이어 바로 바깥(10px) 위치에 적 탄환 배치 → GRAZE_MARGIN(18px) 이내 스침
  g.enemyBullets = { BulletModel(g.player.x - 10, g.player.y + 5, 0, 0, 4, 4, "enemy") }
  g:update(1 / 60, { move = 0, fire = false })
  return g.missileCooldown < 0.15
end)

helper.finish()
