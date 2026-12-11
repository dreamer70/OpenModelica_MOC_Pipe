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

## 결정 사항
- Bulk Modulus 사용 OK (사용자 확인).
- 방식 A(양단 delay)로 시작해 B(N-reach)로 확장. 방식 C(Clocked 이산)는 호환성 리스크로 보류.

## 미결 사항
- OpenModelica 버전, 사용할 커넥터.
- 시뮬레이션 대상 규모(관 길이, 밸브/펌프 종류)와 요구 정확도.
- cavitation/column separation을 1차 범위에 넣을지 (현재는 제외).
