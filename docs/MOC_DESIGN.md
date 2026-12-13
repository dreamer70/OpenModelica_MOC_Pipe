# MOC 설계 노트

## 1. 물리 가정
완전 비압축·강체 관이면 a→∞로 wave가 없다(rigid column). Surge 모사를 위해 약압축성 액체와 탄성 관을 쓰고, 이를 파속 하나로 흡수한다.

a = sqrt( (K/ρ) / (1 + K·D·c₁/(E·e)) )

(K: bulk modulus, E: 관 탄성계수, e: 벽 두께, D: 내경, c₁: 관 지지 조건 계수)

## 2. 지배방정식과 특성선
- 연속: ∂H/∂t + (a²/gA)·∂Q/∂x = 0
- 운동량: ∂Q/∂t + gA·∂H/∂x + f·Q|Q|/(2DA) = 0

Δt = Δx/a (Courant=1)에서:
- C⁺: H_P = C_P − B·Q_P, C_P = H_A + B·Q_A − R·Q_A|Q_A|
- C⁻: H_P = C_M + B·Q_P, C_M = H_B − B·Q_B + R·Q_B|Q_B|

B = a/(gA), R = f·Δx/(2gDA²). 양단 식이 Thevenin 형태라 밸브/펌프/탱크와 acausal 연결이 자연스럽다.

## 3. Modelica 구현 방식
| 방식 | 내용 | 비고 |
|---|---|---|
| A | 관 전체 1 reach, 양단 `H = Z·Q + c(t−τ)`, τ=L/a | 시작점. 마찰이 양단에 집중됨 |
| B | N-reach, 내부 노드에 `delay(·, Δt)` | A 이후 확장. Cr=1이므로 보간 불필요 |
| C | `when sample`/Clock 이산 MOC | 연속 부품과 인터페이스 번거로움, 보류 |

## 4. 시간 간격(스텝) 규칙
사슬: K, ρ, D, e, E → a → τ=L/(N·a) → 허용 솔버 스텝.

- 공간 분해능: Δt ≲ T_c/10 (T_c: 밸브 폐쇄 시간) → N ≳ 10·L/(a·T_c).
- 솔버 최대 스텝 ≤ τ, 권장 τ/2~τ/5 (delay가 같은 스텝 내 미계산 값을 요구하지 않게).
- 예시: 물, K=2.2GPa, D=0.5m, e=10mm, E=200GPa, L=1000m → a≈1190 m/s, τ(N=10)≈0.084 s, 솔버 스텝 ≈0.02~0.04 s.
- 불확실성: 용존 공기/기포는 유효 K를 크게 낮춰 a가 급락(수백 m/s). `a` override 옵션 필요. 비선형 마찰/밸브는 Newton 수렴과 이벤트 빈도가 스텝을 좌우하므로 시뮬레이션으로 확인.

## 5. 솔버 스텝 제어
Modelica 언어에는 솔버 스텝 지정 문법이 없다 (툴 영역).
1. 실험 설정: `experiment(Interval, Tolerance)`는 표준이나 Interval은 출력 간격. OpenModelica는 `__OpenModelica_simulationFlags` 또는 `simflags`로 maxStepSize 등을 지정 (플래그 이름은 설치 버전에서 `--help=simulation`으로 확인 필요). 이식성 없음.
2. 모델 내부 트릭 (기본 채택): parameter dtMax에 대해 `when sample(0, dtMax)`로 시간 이벤트를 강제해 스텝 상한 확보. 이식성 좋음, 이벤트 재초기화 비용이 단점.
3. 고정 스텝 솔버(euler, rungekutta): 스텝 예측은 쉬우나 비선형 안정성/정확도 우려.
4. Clock 파티션: MOC 격자를 정확히 제어하지만 OpenModelica Synchronous 지원 제한.

## 6. 주요 리스크
1. `delay()` 지원 수준 (고정 τ 권장, 이벤트와의 상호작용).
2. 초기조건: t<0 구간 delay 값은 정상상태(H₀, Q₀)와 일치해야 함.
3. Courant≠1 시 보간과 수치 감쇠 (delay 방식은 구조적으로 Cr=1).
4. 역류와 Q|Q| 마찰의 미분 불연속 (regularization/noEvent).
5. Cavitation/column separation (이후 DVCM).
6. 준정상 마찰은 감쇠를 과소평가 (이후 비정상 마찰).

## 7. 인터페이스 초안
- 커넥터: `Modelica.Fluid.Interfaces.FluidPort` 후보, 내부에서 H = p/(ρg) + z 변환.
- 파라미터: L, D, e, E, K, ρ, f, Δz, a(override 가능), N.
- 출력/진단: tau = L/(N·a) 읽기 전용, 해상도 부족 시 assert 경고.

## 8. 구현에서 확인된 안정 조건 (2026-12-13, `proto/DgcmPipeSF.mo`)
아래는 3~5절의 초기 검토(delay 방식, sample 트릭)를 대체한다. 현재 구현은 내부 직접 이력(`sample` + `pre`)의 staggered 격자, Δt=L/(N·a), 노드 갱신 간격 2Δt이다.
- 공동/기체 적분 가중 ψ ∈ [0.75, 1] (0.7 미만 발산).
- 명시적 Brunone 항: k ≤ 0.3 및 k·N ≤ 8.
- 밸브단 연속 경계의 상태는 기체 부피(1/절대수두). 수두를 상태로 두면 진공에서 고착된다.
- 솔버: 가변 스텝 암시적. 허용오차 1e-3~1e-10에서 첨두 변화 0.1% 이내.
