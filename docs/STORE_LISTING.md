# Connect IQ Store 제출 메타데이터

가민 Connect IQ 개발자 포털 (https://apps.garmin.com/developer) 제출 양식에 그대로 복사하세요. 영문이 1차 언어이고 한국어는 보조로 등록 가능합니다.

---

## App Name (제목)

`HyroxSim` (`resources/strings/strings.xml`의 `AppName`).

---

## Short Description (한 줄 요약)

스토어 카드에 노출됩니다. 80자 내외로 짧게.

**EN**
> HYROX race simulator with real-time pace deltas, custom templates, and iOS sync.

**KO**
> HYROX 레이스 시뮬레이터 — 실시간 페이스 델타, 커스텀 템플릿, iOS 동기화.

---

## Long Description (상세 설명)

**EN**

```
Run HYROX with the same precision as race day — directly on your Garmin.

HyroxSim is a 31-segment race simulator covering all 9 official divisions
(Men's / Women's, Open / Pro, Singles / Doubles, plus Mixed Doubles).
Press SELECT to advance through Run, ROX zones, and stations. The screen
shows segment time, total elapsed, heart rate, GPS pace on Run segments,
and a live delta against your target finish time.

Key features
• 9 HYROX divisions with the official station order
  (SkiErg → Sled Push → Sled Pull → Burpee Broad Jumps → Rowing →
   Farmer's Carry → Sandbag Lunges → Wall Balls)
• Optional ROX zone toggle — run the standard 31-segment HYROX format
  or strip transitions for a 16-segment training variant
• Real-time pace delta vs your target — green when ahead, red when behind
• Multi-GNSS (GPS + GLONASS + Galileo) for fast cold-start outdoors
• Heart rate, GPS pace, segment & total time on a single screen
• FIT activity recording — runs appear in Garmin Connect like any
  other workout
• Touch input fully blocked during a workout to prevent accidental
  segment advances from sweat or wrist contact

Companion iOS app (separate, free)
• Build custom workout templates and push them to the watch
• Pace planner: set a target finish time and per-segment goals sync
  to the watch automatically
• View completed runs in phone history with full segment breakdowns

Pairing
After installing both apps, pair the watch with Garmin Connect Mobile,
then pair the watch from inside the iOS app. Workouts run untethered;
results sync back to the phone when in Bluetooth range.

Supported devices
• Forerunner 265 / 965
• fenix 7 / fenix 8 47mm
• vívoactive 5

This app is not affiliated with or endorsed by HYROX GmbH. HYROX is a
trademark of its respective owner; this app is an independent training
tool.
```

**KO**

```
경기 당일과 같은 정확도로 HYROX를 — 가민 워치 단독으로.

HyroxSim은 9개 공식 디비전 (Men's / Women's, Open / Pro, Singles /
Doubles, Mixed Doubles)을 모두 지원하는 31세그먼트 레이스 시뮬레이터입니다.
SELECT 버튼으로 Run · ROX zone · station을 차례로 진행하면, 한 화면에
세그먼트 시간, 총 누적 시간, 심박, Run 구간 GPS 페이스, 그리고 목표
완주 시간 대비 실시간 델타가 함께 표시됩니다.

주요 기능
• 공식 station 순서를 따르는 9개 HYROX 디비전
  (SkiErg → Sled Push → Sled Pull → Burpee Broad Jumps → Rowing →
   Farmer's Carry → Sandbag Lunges → Wall Balls)
• ROX zone ON / OFF 토글 — 표준 31세그먼트 또는 16세그먼트 훈련 변형
• 목표 시간 대비 실시간 페이스 델타 (앞서면 초록, 뒤처지면 빨강)
• 다중 GNSS (GPS + GLONASS + Galileo) — 야외 cold-start 단축
• 심박 · GPS 페이스 · 세그먼트/총 시간 통합 뷰
• FIT 활동 기록 — Garmin Connect에 일반 운동처럼 자동 업로드
• 운동 중 화면 터치 완전 차단 — 땀/손목 접촉으로 인한 우발 advance 방지

iOS 동반 앱 (별도 무료 다운로드)
• 커스텀 워크아웃 템플릿 빌더 → 워치로 자동 push
• 페이스 플래너로 목표 완주 시간 설정 → 세그먼트별 목표가 워치 동기화
• 완료된 운동을 폰 히스토리에서 세그먼트 단위로 조회

페어링 절차
두 앱 설치 후, Garmin Connect Mobile에서 워치 페어링 → iOS 앱 내
페어링 화면에서 워치 등록. 운동은 워치 단독으로 진행 가능하며,
Bluetooth 범위 안에 들어오면 결과가 폰으로 자동 전송됩니다.

지원 기기
• Forerunner 265 / 965
• fenix 7 / fenix 8 47mm
• vívoactive 5

본 앱은 HYROX GmbH의 공식 인증·후원 앱이 아닙니다. HYROX는 해당 권리자의
상표이며, 본 앱은 독립 훈련 보조 도구입니다.
```

---

## What's New (2.1.1)

```
Native Garmin AMOLED UI & Typography Overhaul + Season 8–9 Benchmarks.
• Native Bionic Sports Typography: Tall, upright condensed digits with strict
  tabular widths for zero clock jitter on Forerunner, fenix, and vivoactive.
• Modern AMOLED Card & Capsule HUD: Elevated dark focus cards, semantic phase
  capsules (Run Cyan / Station Gold / RoxZone Coral), tinted goal delta pills,
  and subtle hardware button arc ticks replacing legacy white blocks.
• On-Wrist Season 8–9 Goal Tiers: Pick Median, Top 25%, Top 10%, or Seoul Avg
  right on the watch, plus full Run / RoxZone / Station post-race breakdown.
```

또는 한국어로:

```
네이티브 가민 AMOLED UI·타이포그래피 전면 개편 및 시즌 8–9 벤치마크 반영.
• 네이티브 스포츠 타이포그래피: 가로로 퍼져 보이던 폰트를 가민 네이티브
  세로형 Bionic 폰트와 고정폭(Tabular) 숫자로 교체해 시계 떨림을 제거했습니다.
• 모던 AMOLED 카드 & 캡슐 HUD: 라운드 포커스 카드, 구간별 시맨틱 캡슐
  (Run 시안 · Station 골드 · RoxZone 코랄), 델타 필, 베젤 버튼 아크 틱 적용.
• 워치 내 시즌 8–9 목표 티어 선택기 및 Run/Rox/Station 완주 분석 지원.
```

이전: 2.0.0 — APEX CARBON 2.0 디자인 개편. 1.0.0 — 첫 출시.

---

## Tags / Keywords

`hyrox`, `fitness`, `race`, `training`, `hybrid`, `conditioning`,
`interval`, `pace planner`, `gym`, `crossfit`, `competition`

---

## Category

**Activities** > **Health & Fitness** (스토어 카테고리 트리에서 가장
가까운 옵션 선택)

---

## URLs & Contact

| 필드 | 값 |
|---|---|
| Privacy Policy URL | https://hyroxsim-ios.web.app/privacy.html |
| Support URL (1차) | https://hyroxsim-ios.web.app |
| Support Email (2차) | della.kimko@gmail.com |

---

## Required Asset Checklist

| 파일 | 위치 | 사이즈 |
|---|---|---|
| `.iq` 패키지 | `bin/HyroxSim.iq` | — |
| 스토어 마케팅 아이콘 | `assets/store_icon.png` | 500×500 PNG |
| 스크린샷 | `assets/screenshots/fr965/` | 454×454 |

---

## 스크린샷 캡처 가이드

스토어용 `assets/screenshots/fr965/` 5장은 시뮬레이터 캡처로 만든다. 운동 중 화면은
버튼을 누르지 않고도 볼 수 있도록 디버그 빌드에 화면 바로가기가 들어 있다
(`source/Debug/DebugLaunch.mc`, 릴리스 빌드에서는 빠진다).

```bash
# 한 화면으로 바로 시작하는 빌드
tools/screenshots/shoot.sh station fr965 bin/shot.prg
"$SDK_PATH/bin/monkeydo" bin/shot.prg fr965

# 모든 화면을 4초씩 차례로 보여 주는 빌드 (화면이 바뀔 때마다 "SHOT <이름>" 출력)
tools/screenshots/shoot.sh tour fr965 bin/tour.prg
```

시뮬레이터 창을 캡처한 뒤 화면 영역만 잘라 454×454 로 저장한다.

| 파일명 | 화면 (`shoot.sh` 이름) |
|---|---|
| `01_home.png` | 홈, 폰 연결됨 (`home`) |
| `02_division.png` | 디비전 선택 (`division`) |
| `03_rox_onoff.png` | ROX ZONE 선택 (`roxzone`) |
| `04_workout.png` | 운동 중 스테이션 (`station`) |
| `05_finish.png` | 결과 요약 (`result`) |

기기별 전체 화면 캡처는 `docs/screenshots/2.1/` 에 있다.

---

## 주의

- HYROX 상표 사용에 대한 법적 리스크 인지 — 가민 검수팀이 단어
  사용 자체를 문제 삼는다면 그 시점에 대응. 일단 그대로 제출.
- iOS 동반 앱이 App Store에 먼저 등록돼야 사용자 흐름이 자연스럽습니다.
- Privacy Policy URL이 살아있는 페이지여야 검수 통과됩니다 — 제출 전
  https://hyroxsim-ios.web.app/privacy.html 에 실제 정책 페이지가
  올라와 있는지 한 번 확인.
