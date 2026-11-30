# 프롬프트 원문 vs. 6요소 개선 비교안 (`worklogs/001` ~ `009`)

> **목적**: 실제 작업 과정에서 보낸 프롬프트 원문(Before)은 `worklogs/`에 그대로 보존하면서, 이를 **6요소(맥락·목표·참조·제약·출력 형식·검증)** 기준으로 재구성한 비교안(After)과 나란히 대조해 프롬프트 품질 개선 과정을 정리한 참고 문서입니다.

---

## 001 — 기준선 세팅 및 R1 (도움말 씬)
- **원본 로그**: [`worklogs/001_2026-11-21_baseline_r1.md`](../worklogs/001_2026-11-21_baseline_r1.md)

### 001-#1 (이미 6요소 충족)
- **원문**: `[역할 및 목표] ... [작업 지시] ... [제약 사항] ...` (6요소 구조 준수)
- **개선 포인트**: 역할·목표·참조 파일·검증 명령·승인 대기가 이미 명시되어 있어 유지.

### 001-#2 (실행기·폴더 확정)
- **Before (원문)**:
  > 걍 lua로 하고 a방법으로 진행시켜
- **After (6요소 개선 비교안)**:
  > [맥락/목표] `luajit` 미설치 환경이므로 `lua`(5.1.5)를 실행기로 확정하고, 루트 `docs/`와 충돌하지 않는 전용 제출 폴더(`A안`)에 기준선(baseline)을 세팅한다.
  > [참조/범위] 출발 코드(`week05/examples/galaga_states`)와 테스트 4종(`helper.lua`, `layer_check.lua`, `phase_test.lua`, `scene_test.lua`)만 복사하고 `equivalence_test.lua`는 제외한다.
  > [제약] 기능 코드는 수정하지 않고 MVC 경계와 폴더 구조를 유지한다.
  > [검증] `lua layer_check.lua src`, `lua phase_test.lua src`, `lua scene_test.lua src` 실행 결과를 원문 그대로 보고한다.
- **핵심 개선 포인트**: 구두 합의 내용(`lua`, `A안`)의 범위·제외 파일·검증 명령을 명시.

### 001-#3 (R1 도움말 씬 구현)
- **Before (원문)**:
  > r1끝내봐
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 기준선이 통과했으므로 R1(`HelpScene` + `HelpView`)을 구현한다. 타이틀 화면에서 `H` 키로 도움말을 `push`하고 `Esc`/`H`/`Enter`로 `pop`해 복귀한다.
  > [참조/수정 허용] `scenes/HelpScene.lua`, `views/HelpView.lua` 신규 작성 및 `TitleScene.lua`, `TitleView.lua`, `main.lua`, `tests/helper.lua`, `tests/scene_test.lua`만 수정한다(`models/` 읽기 전용).
  > [제약] 씬 간 직접 `require` 금지(`ctx.scenes` 주입), `local`만 사용(`SETGLOBAL` 0건), Lua 5.1 문법 및 `layer_check` 준수.
  > [검증] `scene_test.lua`에 진입·복귀 테스트 3건을 먼저 추가해 실패 확인 후 구현하고, `layer_check`·`phase_test`·`scene_test`·`luac -l -p` 통과를 확인한다.
- **핵심 개선 포인트**: 1단어 지시에서 파일 경계·주입 방식·TDD 검증 절차를 구체화.

---

## 002 — R1 리뷰 보완 및 상시 워크플로 규칙 고정
- **원본 로그**: [`worklogs/002_2026-11-21_r1_review_fix.md`](../worklogs/002_2026-11-21_r1_review_fix.md)

### 002-#1 (가이드 기준 재점검)
- **Before (원문)**:
  > @[docs/ai/prompt-engineering-guide-student.md] 이거 참고해서 다시 작업해 앞으로 무조건 참조해
- **After (6요소 개선 비교안)**:
  > [맥락/목표] `docs/ai/prompt-engineering-guide-student.md` 기준으로 커밋 `4dd0049`의 R1 구현을 재점검하고, 상시 규칙(`.agents/rules/student-guide-workflow.md`)으로 고정한다.
  > [제약] 코드를 바로 수정하지 말고 `test-runner`·`lua-reviewer`로 먼저 진단한 뒤 수정 계획(수정 허용 파일, 먼저 쓸 테스트)을 보고하고 승인을 기다린다.
  > [검증] 인자 없는 `lua scene_test.lua` 실행 및 `HelpView` 문구·`layer_check` 규칙 누락 여부를 확인한다.
- **핵심 개선 포인트**: "다시 작업해" 대신 진단 → 계획 승인 → 수정의 순서를 강제.

### 002-#2 (계획 승인 및 실행)
- **Before (원문)**:
  > a방법으로 하고 규칙파일 만들어도 좋아 그리고 계획대로 진행해
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 보고한 A안대로 `.agents/rules/student-guide-workflow.md`를 생성하고 R1 리뷰 지적 4건을 TDD로 수정한다.
  > [검증] `scene_test.lua` 실패 확인 후 수정해 19/19 통과, 인자 없는 실행 통과, `layer_check` 0건을 확인한다.
- **핵심 개선 포인트**: 승인 범위와 완료 조건(19/19, 인자 없는 실행)을 명확히 고정.

---

## 003 — R2 웨이브 파서
- **원본 로그**: [`worklogs/003_2026-11-26_r2_wave_parser.md`](../worklogs/003_2026-11-26_r2_wave_parser.md)

### 003-#1 (2회차 범위 확인)
- **Before (원문)**:
  > 기말과제 2회차인데 뭐 해야함?
- **After (6요소 개선 비교안)**:
  > [맥락/목표] `git status`/`git log`와 `worklogs/002` 인계 메모를 확인해 2회차(R2: `docs/waves_format.md`, `waves.txt`, `WaveParser.lua`) 작업 범위와 구현 계획을 정리한다.
  > [출력] 문법 계약, 수정/읽기 전용 파일 목록, 정상·경계·오류 테스트 목록, 위험 요소를 표로 제시하고 승인을 기다린다.
- **핵심 개선 포인트**: 단순 질문을 "인계 메모 기반 계획 수립 요청"으로 구조화.

---

## 004 — R3 적 3종 상속 + Factory
- **원본 로그**: [`worklogs/004_2026-11-27_r3_enemy_factory.md`](../worklogs/004_2026-11-27_r3_enemy_factory.md)

### 004-#1 (3~4회차 계획 + TODO)
- **Before (원문)**:
  > 4회차까지 하고 일단 todo문서도 만들어
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 3회차(R3: `Basic`/`Scout`/`Tank` 상속 + `EnemyFactory`)와 4회차(R4: 적 AI 4상태 + `rng` 결정성)를 1세션 1커밋 단위로 진행할 계획을 수립하고, 전체 남은 일정을 정리한 `TODO.md`를 만든다.
  > [참조/제약] `class.lua`, `EnemyModel.lua`, `EnemyView.lua`, `phase_test.lua`의 금지어 계약(`takeDamage` 등)을 먼저 확인해 기존 테스트 호환을 깨지 않는다.
  > [검증] 각 회차마다 테스트(`enemy_factory_test.lua`, `enemy_ai_test.lua`)를 먼저 작성해 실패 확인 후 구현하고 `layer_check`·`luac`를 통과시킨다.
- **핵심 개선 포인트**: 두 회차 일괄 요청 시 커밋 단위 분리와 기존 정적 계약(`phase_test.lua`) 확인을 사전 제약으로 명시.

### 004-#2 (승인 후 실행)
- **Before (원문)**:
  > 좋아 수립된 계획대로 실행해보고 절차를 따라
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 승인된 R3 계획을 TDD 절차대로 실행한다(`enemy_factory_test.lua` 먼저 작성 → 실패 확인 → `EnemyFactory`/적 3종 구현 → `test-runner`·`lua-reviewer` 검증).
  > [제약] R4 코드는 이번 커밋에 섞지 않고 R3만 단독 커밋한다.
- **핵심 개선 포인트**: 커밋 경계(R3 단독)를 분명히 제한.

---

## 005 — R4 적 AI 4상태 + 결정성
- **원본 로그**: [`worklogs/005_2026-11-27_r4_enemy_ai.md`](../worklogs/005_2026-11-27_r4_enemy_ai.md)

### 005-#1 (R4 단독 커밋 실행)
- **Before (원문)**:
  > (직전 `004` 세션의 승인에 이어 R4 태스크 단독 커밋 단위로 실행)
- **After (6요소 개선 비교안)**:
  > [맥락/목표] `EnemyAI.lua`에 `enter → formation → dive → return` 4상태와 주입 `rng` 기반 결정적 동작을 구현한다.
  > [제약] 60Hz 업데이트 루프에서 매 스텝 테이블을 생성하지 않고(`_aiCtx` 재사용), 화면 상단 밖(`y < 0`) 복귀 중인 적은 사격 후보에서 제외한다.
  > [검증] `enemy_ai_test.lua` 5건 이상을 먼저 작성해 실패 확인 후 구현하고, 동일 시드 재현성·전체 테스트·`layer_check` 통과를 확인한다.
- **핵심 개선 포인트**: 성능 제약(GC 최소화)과 경계 조건(`y < 0` 사격 제외)을 사전에 명시.

---

## 006 — R5 특이 업적(Observer) + 통합 배너·폭죽 연출
- **원본 로그**: [`worklogs/006_2026-11-28_r5_achievements.md`](../worklogs/006_2026-11-28_r5_achievements.md)

### 006-#1 (계획 수립)
- **Before (원문)**:
  > 5회차 진행하기 전에 계획 세워봐
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 5회차 R5(업적 3종 + View 알림) 구현 전 계획을 수립한다. `GameModel.lua`를 수정하지 않고 `drainEvents()`만 구독하는 `AchievementModel`(Observer) 구조를 설계한다.
  > [출력] 수정 허용/읽기 전용 파일, TDD 테스트 목록, 배너 위치·동시 달성 큐 위험 대응, 확인 질문을 정리해 보고한다.
- **핵심 개선 포인트**: Observer 경계(`GameModel.lua` 무수정)를 계획 단계부터 핵심 제약으로 제시.

### 006-#2 (특이 업적 + 연출 확정)
- **Before (원문)**:
  > 추천 업적 좀 특이한걸로 변경해서 하고 게임 요소도 좀 요란한거 하나 추가해보자 그런 다음 알림 ui는 베너 영역에 통합하는게 좋을거 같긴해 좋아 이대로 진행시켜
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 특이 업적 3종(`trigger_happy`, `last_stand`, `clean_boss`)을 구현하고, 보스 경보·업적 달성 36발 폭죽·네온 점멸 알림을 기존 `EffectsView` 배너 영역에 통합한다.
  > [제약] `GameModel.lua`는 읽기 전용으로 유지하고 `PlayScene`에서만 구독을 연결한다. `EffectsView`는 `love`를 직접 참조하지 않고 주입 `gfx`/`rand`만 사용한다.
  > [검증] `achievement_test.lua`를 먼저 작성해 실패 확인 후 구현하고, `test-runner`·`lua-reviewer`·`luac` 검증까지 완료한다.
- **핵심 개선 포인트**: 연출 요구사항을 구체적 모듈 경계(`EffectsView` 무-`love` 원칙)와 연결.

---

## 007 — R6 하이스코어 + 게임플레이·연출 업그레이드 (Steps A~E)
- **원본 로그**: [`worklogs/007_2026-11-28_r6_and_gameplay_upgrade.md`](../worklogs/007_2026-11-28_r6_and_gameplay_upgrade.md)

### 007-#1 (재미 요소 탐색)
- **Before (원문)**:
  > 내 게임이 너무 정석적이고 지루하고 현학적이야 좀 더 재미요소나 차별점을 추가할 만한게 있을까?
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 현재 MVC 슈팅 게임의 기본 구조와 `layer_check` 경계를 해치지 않으면서 게임성과 시각적 차별점을 높일 수 있는 기능 후보 4~5가지를 제안받는다.
  > [출력] 각 후보별로 기대 효과, 적용 계층(`models`/`views`), 디자인 패턴 연계 가능성(Decorator 등)을 요약해 제시한다.
- **핵심 개선 포인트**: 아이디어 브레인스토밍에도 아키텍처 제약과 출력 형식을 부여.

### 007-#2 (유도탄 수학적 움직임 포함 설계)
- **Before (원문)**:
  > 다 넣어보고 싶고 추가적으로 유도탄을 좀 더 수학적으로 재밌는 움직임을 줄 수 있지 않을까? 이거 포함해서 설계해봐
- **After (6요소 개선 비교안)**:
  > [맥락/목표] R6(하이스코어 저장/복원)와 제안된 업그레이드(패럴랙스 배경, Graze/Overdrive/WeaponDecorator, 보스 광폭화·레이저)에 더해, 각속도 제한 + 감쇠 사인파 사행 트윈 유도탄(`homing.steerWave`)까지 포함한 단계별(Step A~F) 구현 계획을 설계한다.
  > [제약] `HighScoreModel`은 순수 문자열 직렬화/`pcall` 복구만 담당하고 파일 I/O는 `main.lua`로 격리한다.
- **핵심 개선 포인트**: 수학적 유도탄 요구와 R6 I/O 격리 제약을 설계 단계에서 함께 고정.

### 007-#3 (Step F 제외 실행)
- **Before (원문)**:
  > f 빼고 나머지 진행해봐
- **After (6요소 개선 비교안)**:
  > [맥락/목표] Step F(R7 새 적 추가 및 번짐 실측)는 다음 세션으로 분리하고, Step A~E(R6 + 업그레이드 4종)만 TDD로 구현한다.
  > [검증] 신규 테스트 4종(`highscore_test`, `homing_test`, `powerup_graze_test`, `boss_enrage_test`)을 먼저 작성해 실패 확인 후 구현하고, `test-runner`·`lua-reviewer`·`luac`를 통과시킨다.
- **핵심 개선 포인트**: 제외 범위와 검증 대상 테스트 4종을 명시.

---

## 008 — R7 번짐 실측 (`SniperEnemy`)
- **원본 로그**: [`worklogs/008_2026-11-28_r7_spread_measure.md`](../worklogs/008_2026-11-28_r7_spread_measure.md)

### 008-#1 (이미 6요소 충족)
- **원문**: `[맥락] ... [목표] ... [참조] ... [제약] ... [검증] ...` (6요소 명세 프롬프트 정식 적용)
- **개선 포인트**: R7 기준 태그(`before-r7`) 및 수정 허용 파일 경계, 번짐 실측 명령까지 완비되어 있어 모범 사례로 유지.

---

## 009 — 최종 보완 & 게임성 업그레이드 1~4안
- **원본 로그**: [`worklogs/009_2026-11-28_final_polish_and_checks.md`](../worklogs/009_2026-11-28_final_polish_and_checks.md)

### 009-#1 (최종 누락 점검)
- **Before (원문)**:
  > 이제 크게 할건 없어 보이는데 좀 더 보완할 부분 있을까?
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 공지 3종(공통 명세·2A·3A)과 현재 코드·테스트·보고서·로그·Git 태그를 전수 대조해 감점 위험이나 누락 항목을 점검한다.
  > [출력] 누락 항목을 우선순위별로 정리하고, 각 항목의 근거 파일과 보완 방법을 제시한다.
- **핵심 개선 포인트**: 점검 기준(공지 3종)과 출력 형식을 구체화.

### 009-#2 (누락 일괄 보완 + 추가 재미 요소)
- **Before (원문)**:
  > 다 손보고 다음에 게임적으로 좀 더 재밌게 할 수 있는 요소를 알려줘
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 식별된 누락 5건(`math.atan2` Lua 5.4 호환, `WeaponDecorator` 2A 매핑표, `student-guide-workflow.md` 동봉, `layer_check` 거절 원문, `before-r7` 태그)을 일괄 보완하고, MVC 경계를 유지하는 추가 게임성 강화안 3~4가지를 제안한다.
  > [검증] Lua 5.1.5와 Lua 5.4.6 양쪽에서 전체 테스트 및 `layer_check` 통과를 확인한다.
- **핵심 개선 포인트**: 양쪽 Lua 버전 호환 검증을 완료 조건으로 명시.

### 009-#3 (게임성 업그레이드 1~4안 구현)
- **Before (원문)**:
  > 1, 2, 3, 4 안 추가시켜
- **After (6요소 개선 비교안)**:
  > [맥락/목표] 게임성 업그레이드 4안(① 히트스톱+플로팅 팝업, ② `main.lua` 프로시저럴 8비트 SFX 합성기, ③ `SniperEnemy` 조준선·`TankEnemy` 4방향 파편탄, ④ Graze 미사일 쿨다운 0.5초 단축)을 구현한다.
  > [제약] SFX 합성은 `main.lua`에서 `ctx.playSound`로 주입해 MVC 경계를 유지하고, `EnemyModel:update` 상속 계약 유지를 위해 `afterUpdate`/`onDestroyed` 훅(Template Method)을 사용한다.
  > [검증] `juice_and_patterns_test.lua`를 먼저 추가해 기존 80건 + 신규 5건 총 85/85 통과 및 `layer_check` 위반 0건을 확인한다.
- **핵심 개선 포인트**: 4가지 기능의 경계 제약(Template Method 훅, `ctx.playSound` 주입)과 총 테스트 수(85/85)를 명확히 지정.

---

## 전체 비교 요약

| 구분 | 초기 짧은 프롬프트 (Before) | 6요소 개선 비교안 (After) |
|---|---|---|
| **범위 통제** | "r1끝내봐", "1, 2, 3, 4 안 추가시켜"처럼 범위가 암묵적 | 수정 허용/읽기 전용 파일과 제외 범위를 명시해 의도치 않은 수정 방지 |
| **아키텍처 보호** | MVC 경계·상속 계약을 AI 판단에 의존 | `GameModel` 무수정, `ctx` 주입, `afterUpdate` 훅 등 구조 제약을 선제 고정 |
| **검증 재현성** | 완료 기준이 생략됨 | TDD 실패 확인 → 전체 테스트 수 → `layer_check` → `luac` 통과까지 검증 명령 고정 |
