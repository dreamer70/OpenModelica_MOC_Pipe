# 진행 계획

## 목표
Surge 해석이 가능한 1D Pipe Modelica 컴포넌트 (MOC 기반, 약압축성 액체).

## 로드맵
| Phase | 내용 | 검증 |
|---|---|---|
| 1 | 양단 delay 모델(TLM), 마찰 없음. Reservoir–Pipe–Valve 급폐쇄 테스트 모델 | Joukowsky 해 비교, 스텝 크기 vs 첨두 압력 오차 스캔 |
| 2 | 마찰(양단 분배), 정상상태 초기화, 역류/Q\|Q\| 처리 | 정상 압력강하, 감쇠 거동 |
| 3 | N-reach(내부 노드 delay), 경사 관 | N 수렴성, 계산 시간 |
| 4 | 비정상 마찰(Brunone/Vítkovský), cavitation(DVCM), 분기/펌프 트립 | 문헌/실험 사례 |

## 사전 검증 항목 (Phase 1 초기)
1. OpenModelica 버전 확인, `delay()` 동작 확인 (고정 τ, 초기 이력, 이벤트와의 상호작용).
2. 솔버 스텝 제어 3가지 비교: (a) 제한 없음, (b) maxStepSize 플래그, (c) sample 트릭. DASSL이 오차 추정만으로 스텝을 키워 파면을 건너뛰는지 확인.
3. 커넥터 선택: `Modelica.Fluid` FluidPort(p, m_flow) vs 단순 (H, Q) 커넥터.

## 사전 검증 결과 (OpenModelica 1.27.1, `proto/DelayTest.mo`, 2026-12-12)
테스트: 저수지(H₀=100 m) – 무마찰 양단 delay 관(L=1000, D=0.5, K=2.2GPa, e=10mm, E=200GPa → a=1191 m/s, τ=0.839 s) – 유량 지정 밸브(0.05 s 선형 폐쇄, Q₀=0.1 m³/s).

- **delay() 동작 OK**: 하류단 첨두 161.85 m = H₀ + B·Q₀ (Joukowsky 값과 일치). 반사 시점(2τ, 4τ)과 부호 반전도 이론과 일치, 수치 감쇠 없음 (무마찰 사각파 유지).
- **솔버 스텝 vs τ**: 출력 간격 1.0 s (> τ)에서는 파형이 완전히 깨짐 (min 60 m, 이론 38 m, 파가 번지고 감쇠). 0.2 s (≈τ/4) 이하에서는 정확 (max 161.85, min 38.15). → **스텝 < τ 규칙 확인됨**.
- **이 모델은 연속 상태가 없는 순수 대수식**이라 solver 스텝이 출력 간격(`numberOfIntervals`)을 그대로 따르고, `-maxStepSize`는 효과가 없었다 (2000 steps 동일). 밸브/펌프 등 상태가 있는 모델을 붙이면 달라질 수 있어 재확인 필요.
- **`when sample(0, dtMax)` 트릭은 부작용 큼**: 시간 이벤트 48회에 스텝이 50,537개로 증가 (원인 미확인). 설계 노트의 "기본 채택"을 철회하고 재검토.
- 초기화 경고: "initial conditions over specified" (Q1, H2 초기식 중복). Phase 1 본 모델에서 정리 필요.
- `-maxStepSize`, `-initialStepSize`, `-s=` (dassl/ida/cvode/gbode/euler/rungekutta 등) 플래그 존재 확인.

## 결정 사항
- Bulk Modulus 사용 OK (사용자 확인).
- 방식 A(양단 delay)로 시작해 B(N-reach)로 확장. 방식 C(Clocked 이산)는 호환성 리스크로 보류.

## 미결 사항
- OpenModelica 버전, 사용할 커넥터.
- 시뮬레이션 대상 규모(관 길이, 밸브/펌프 종류)와 요구 정확도.
- cavitation/column separation을 1차 범위에 넣을지 (현재는 제외).
