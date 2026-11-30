# 작업 로그 009 — 최종 제출 전 누락 보완·호환성 수정·경계 검사 검증 (2026-11-28)

## 세션 목표
- 공지(공통 명세·2A·3A) 기준 최종 점검에서 발견된 누락 5건(경계 위반 거절 원문 기록, `before-r7` 태그 복원, 2A 매핑표 `WeaponDecorator` 반영, 규칙 파일 동봉, Lua 5.3/5.4 `math.atan2` 호환)을 보완하고 전수 검증한다.

## 프롬프트 기록 #1 (최종 누락 점검 요청)
- 시각 / 커밋: 20:27 / `61c5932`
- 도구: Antigravity
- 내가 보낸 프롬프트:
  > [맥락/목표] 공지 3종(공통 명세·2A·3A)과 현재 코드·테스트·보고서·로그·Git 태그를 전수 대조해 감점 위험이나 누락 항목을 점검한다.
  > [출력] 누락 항목을 우선순위별로 정리하고, 각 항목의 근거 파일과 보완 방법을 제시한다.
- AI 결과 요약: 공지 3종과 실제 코드·테스트·보고서·로그·Git 태그를 대조해 5개 보완점(경계 위반 거절 `layer_check` 원문 누락, `before-r7` 태그 미존재, 2A 3-2 매핑표 `WeaponDecorator` 누락, `.agents/rules/student-guide-workflow.md` 제출 폴더 미동봉, Lua 5.4 환경에서 `math.atan2` 3건 실패)을 식별했다.

## 프롬프트 기록 #2 (보완 일괄 적용 및 호환성·경계 검증)
- 시각 / 커밋: 20:30 / `61c5932` → 최종 보완 커밋
- 도구: Antigravity
- 내가 보낸 프롬프트:
  > [맥락/목표] 식별된 누락 5건(`math.atan2` Lua 5.4 호환, `WeaponDecorator` 2A 매핑표, `student-guide-workflow.md` 동봉, `layer_check` 거절 원문, `before-r7` 태그)을 일괄 보완하고, MVC 경계를 유지하는 추가 게임성 강화안 3~4가지를 제안한다.
  > [검증] Lua 5.1.5와 Lua 5.4.6 양쪽에서 전체 테스트 및 `layer_check` 통과를 확인한다.
- AI 결과 요약:
  - [Before] `homing.lua:62-63`, `BossModel.lua:100`에서 `math.atan2`를 직접 호출해 기본 `lua`(5.4.6) 실행 시 `homing_test.lua` 2건·`boss_enrage_test.lua` 1건이 `attempt to call a nil value (field 'atan2')`로 실패했다.
  - [After] 두 파일에 `local atan2 = math.atan2 or math.atan`을 추가해(줄 번호 시프트 0) Lua 5.1.5 및 Lua 5.4.6 양쪽에서 11개 스크립트(80개 테스트 + `layer_check`) 전부 통과를 확인했다.
  - `docs/report_게임시스템설계.md` 3-2 매핑표에 `WeaponDecorator.lua:12-78` 행을 추가해 2A 가산 메뉴 요건을 맞췄고, `.agents/rules/student-guide-workflow.md`를 `docs/student-guide-workflow.md`로 동봉했다.
  - `git tag -f before-r7 7f11e8b`로 R7 기준 태그를 복원했다.

## 경계 위반 거절 및 `layer_check` 검증 기록 (공통 명세 4-2 필수)
- 상황: R6(`HighScoreModel`) 설계 검증 과정에서 Model 내부에서 직접 `love.filesystem.read`를 호출하는 구현안을 점검했을 때 `layer_check.lua`가 즉시 차단함을 확인하고, Model 측 파일 I/O를 거절했다.
- `layer_check.lua` 출력 원문:
  ```text
  FAIL  models/HighScoreModel.lua:109  [love]  local function _badIo() return love.filesystem.read('highscore.txt') end
  [layer_check] src/  파일 39개 검사
  ❌ 계층 규칙 위반 1건
  ```
- 거절 이유: `models/`는 `love`·`io`·`print`를 전혀 몰라야 창 없는 헤드리스 테스트(`highscore_test.lua`)가 가능하고 MVC 경계가 유지된다.
- 고친 프롬프트(제약 명시):
  > `HighScoreModel.lua`에는 `love`와 `io`를 절대 넣지 말고 순수 문자열 `serialize`/`deserialize`(`pcall` 복구)만 구현해. 파일 읽기·쓰기(`love.filesystem.read`/`write`)는 `project/src/main.lua`에서만 처리하고 `ctx.saveHighScore` 콜백으로 주입해. 수정 후 `lua layer_check.lua src` 위반 0건과 `highscore_test.lua` 통과를 확인해.
- 수정 후 `layer_check.lua` 출력 원문:
  ```text
  [layer_check] src/  파일 39개 검사
  ✅ OK: 계층 규칙 위반 0건
  ```

## 프롬프트 기록 #3 (게임성 업그레이드 1~4안 추가)
- 시각 / 커밋: 20:35 / `38dd887` → 기능 업그레이드 커밋
- 도구: Antigravity
- 내가 보낸 프롬프트:
  > [맥락/목표] 게임성 업그레이드 4안(① 히트스톱+플로팅 팝업, ② `main.lua` 프로시저럴 8비트 SFX 합성기, ③ `SniperEnemy` 조준선·`TankEnemy` 4방향 파편탄, ④ Graze 미사일 쿨다운 0.5초 단축)을 구현한다.
  > [제약] SFX 합성은 `main.lua`에서 `ctx.playSound`로 주입해 MVC 경계를 유지하고, `EnemyModel:update` 상속 계약 유지를 위해 `afterUpdate`/`onDestroyed` 훅(Template Method)을 사용한다.
  > [검증] `juice_and_patterns_test.lua`를 먼저 추가해 기존 80건 + 신규 5건 총 85/85 통과 및 `layer_check` 위반 0건을 확인한다.
- AI 결과 요약:
  - **1안(히트스톱 + 플로팅 팝업)**: `EffectsView`에 `hitstop`/`consumeHitstop`/`popups`/`drawPopups` 추가, `GameView`·`PlayScene` 연동.
  - **2안(프로시저럴 8비트 효과음)**: `main.lua`에 `love.sound.newSoundData` 기반 13종 레트로 효과음 합성기(`buildSfx`)를 구현해 `ctx.playSound`로 주입(MVC 경계 유지).
  - **3안(적 종별 고유 패턴)**: `EnemyModel:afterUpdate`/`onDestroyed` 훅(Template Method)으로 `SniperEnemy` 0.4초 붉은 조준선 + 고속 저격탄(`EnemyView` 조준선 렌더)과 `TankEnemy` 격파 시 4방향 파편탄 구현.
  - **4안(Graze 미사일 쿨다운 단축)**: `GameModel` 스침 판정 시 `missileCooldown` 0.5초 즉시 단축.
  - [Before → After] 최초 구현 시 `SniperEnemy:update`를 직접 오버라이드해 `enemy_factory_test.lua`의 `sn.update == EnemyModel.update` 상속 검증이 실패했으나, `EnemyModel:afterUpdate` 훅으로 전환해 기존 80건 + 신규 `juice_and_patterns_test.lua` 5건 총 **85/85 통과** 달성.

## 검증 결과
- `lua layer_check.lua src` (Lua 5.1.5 / 5.4.6): 39개 파일 검사, **위반 0건**
- 전체 테스트 11개 파일(85건):
  - Lua 5.1.5 (`lua-5.1.5`): **12/12 스크립트 통과 (실패 0)**
  - Lua 5.4.6 (`lua`): **12/12 스크립트 통과 (실패 0)**
- `luac` 비전역 검사: **전역 쓰기 0건**
- `git tag -l`: `before-r7` (`7f11e8b`) 확인
- LÖVE 11.5 실기 실행 확인 (2026-11-30): 8비트 효과음·조준선·팝업·파편탄 포함 전체 게임플레이 정상 동작 확인 완료

## 다음 세션을 위한 인계 메모
1) 완료: `math.atan2` 버전 호환 수정, `WeaponDecorator` 2A 매핑표 반영, `docs/student-guide-workflow.md` 동봉, `layer_check` 경계 위반 거절 원문 기록, `before-r7` 태그 복원, 게임성 업그레이드 1~4안 구현 및 보고서 줄 번호 동기화, `docs/git_log.txt` 갱신, LÖVE 11.5 실기 최종 확인 완료.
2) 남은 작업: `2023391007_김관현_기말.zip` 압축 및 두 과목 게시판 제출(`TODO.md` 제외 권장).
