-- main.lua
-- 조립(composition root). love 를 아는 유일한 파일.
-- 씬들이 love 를 모르도록 필요한 것(gfx, isDown, 시드, 종료, 씬 목록)을 ctx 하나로 묶어 넘긴다.
-- 조작: 타이틀 Enter/Space 시작, H 도움말, Esc 종료 · 플레이 ←/→(A/D) 이동, Space 발사, X 미사일, P/Esc 일시정지
--       도움말 H/Esc/Enter 복귀 · 일시정지 P/Esc 재개, Q 타이틀 · 결과 R 재도전, Enter 타이틀

love.filesystem.setRequirePath("?.lua;?/init.lua;models/?.lua;views/?.lua;controllers/?.lua;scenes/?.lua")

local SceneStack = require("SceneStack")
local WaveParser = require("WaveParser")
local HighScoreModel = require("HighScoreModel")

local HIGHSCORE_FILE = "highscore.txt"

local stack
local games = 0

local function loadHighScore()
  local ok, data = pcall(love.filesystem.read, HIGHSCORE_FILE)
  if ok then
    return data
  end
  return nil
end

local function saveHighScore(text)
  pcall(love.filesystem.write, HIGHSCORE_FILE, text)
end

-- 외부 오디오 파일 없이 SoundData 로 8비트 레트로 효과음을 합성한다(love 의존은 main.lua 에만 격리).
local function makeTone(duration, fn, volume)
  local rate = 44100
  local count = math.floor(rate * duration)
  local sd = love.sound.newSoundData(count, rate, 16, 1)
  local vol = volume or 0.25
  for i = 0, count - 1 do
    local t = i / rate
    local progress = i / count
    local sample = fn(t, progress) * (1 - progress) * vol
    if sample > 1 then sample = 1 elseif sample < -1 then sample = -1 end
    sd:setSample(i, sample)
  end
  return love.audio.newSource(sd, "static")
end

local function buildSfx()
  local ok, bank = pcall(function()
    local PI2 = math.pi * 2
    local sq = function(p) return math.sin(p) >= 0 and 1 or -1 end
    local lcg = 12345
    local noise = function()
      lcg = (lcg * 1103515245 + 12345) % 2147483648
      return (lcg / 1073741824) - 1
    end
    return {
      fire = makeTone(0.06, function(t, p) return sq(PI2 * (880 - 440 * p) * t) end, 0.16),
      missile = makeTone(0.14, function(t, p) return sq(PI2 * (260 + 460 * p) * t) * 0.6 + noise() * 0.4 end, 0.22),
      enemy_destroyed = makeTone(0.14, function(t, p) return noise() * 0.7 + sq(PI2 * (180 - 110 * p) * t) * 0.3 end, 0.24),
      graze = makeTone(0.04, function(t, p) return math.sin(PI2 * (1400 + 400 * p) * t) end, 0.18),
      powerup_picked = makeTone(0.16, function(t, p)
        local freq = (p < 0.5) and 523 or 784
        return sq(PI2 * freq * t)
      end, 0.2),
      overdrive_started = makeTone(0.26, function(t, p)
        local freq = (p < 0.33) and 523 or ((p < 0.66) and 659 or 1046)
        return sq(PI2 * freq * t)
      end, 0.24),
      player_hit = makeTone(0.22, function(t, p) return sq(PI2 * (220 - 150 * p) * t) * 0.6 + noise() * 0.4 end, 0.28),
      shield_broken = makeTone(0.18, function(t, p) return math.sin(PI2 * (600 - 420 * p) * t) end, 0.25),
      boss_appeared = makeTone(0.35, function(t, p)
        local freq = (math.floor(p * 6) % 2 == 0) and 140 or 210
        return sq(PI2 * freq * t)
      end, 0.26),
      boss_enraged = makeTone(0.35, function(t, p)
        local freq = (math.floor(p * 8) % 2 == 0) and 180 or 280
        return sq(PI2 * freq * t)
      end, 0.28),
      boss_destroyed = makeTone(0.45, function(t, p) return noise() * 0.75 + sq(PI2 * (110 - 60 * p) * t) * 0.25 end, 0.3),
      achievement_unlocked = makeTone(0.32, function(t, p)
        local freq = (p < 0.33) and 523 or ((p < 0.66) and 659 or 1046)
        return math.sin(PI2 * freq * t)
      end, 0.24),
      sniper_shot = makeTone(0.10, function(t, p) return sq(PI2 * (1600 - 1100 * p) * t) end, 0.2),
    }
  end)
  if not ok then
    return nil
  end
  return bank
end

-- os.time 은 초 단위라 1초 안에 재도전하면 같은 시드(= 똑같은 판)가 나온다. 판 번호를 섞는다.
local function newSeed()
  games = games + 1
  return os.time() * 1000 + games
end

function love.load()
  love.graphics.setBackgroundColor(0.02, 0.02, 0.06)

  local waveText, readErr = love.filesystem.read("waves.txt")
  if not waveText then
    error("waves.txt 를 읽을 수 없습니다: " .. tostring(readErr))
  end
  local waves = WaveParser.parse(waveText)
  local sfxBank = buildSfx()
  local function playSound(name)
    if not sfxBank then
      return
    end
    local src = sfxBank[name]
    if src then
      pcall(function()
        local clone = src:clone()
        clone:play()
      end)
    end
  end

  -- 씬끼리 서로 require 하면 순환이 생긴다(Title→Play→Result→Title). 목록을 여기서 한 번 주입한다.
  local ctx = {
    width = 600,
    height = 800,
    isDown = love.keyboard.isDown,
    seed = newSeed,
    quit = love.event.quit,
    waves = waves,
    highScore = HighScoreModel(loadHighScore()),
    saveHighScore = saveHighScore,
    playSound = playSound,
    scenes = {
      Title = require("TitleScene"),
      Help = require("HelpScene"),
      Play = require("PlayScene"),
      Pause = require("PauseScene"),
      Result = require("ResultScene"),
    },
  }

  stack = SceneStack()
  stack:push(ctx.scenes.Title(ctx))
end

function love.update(dt)
  stack:update(dt)
end

function love.draw()
  stack:draw(love.graphics)
end

function love.keypressed(key)
  stack:keypressed(key)
end
