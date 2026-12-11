# OpenModelica MOC Pipe

Modelica 유동해석용 1D Pipe 컴포넌트 개발. Method of Characteristics(MOC)로 surge(water hammer) 압력 wave 전달을 모사한다.

## 확정된 결정
- 유체는 밀도 일정한 약압축성 액체. 압축성과 관 탄성은 **Bulk Modulus K** 및 관 물성으로 파속 `a`에 반영한다 (완전 비압축 아님: a→∞면 wave 없음).
- MOC는 Courant=1 구조(Δt=Δx/a)를 쓰고, Modelica의 `delay()`로 구현한다 (Phase 1은 양단 delay 모델, 이후 N-reach 확장).
- 솔버 스텝은 모델 언어로 직접 제어 불가. 재검증 결과: `delay()` 이력은 기본 모드에서 출력 격자점에만 쌓여 `-maxStepSize`가 무효, `Interval`이 정확도를 좌우하며 파면 보존에는 스텝 ≪ τ 필요. `when sample` 트릭은 스텝 폭증으로 보류. 다음 후보: Pipe 내부 직접 이력 버퍼 (docs/PLAN.md 참조).
- 개발 환경: OpenModelica 1.27.1 (`C:\Program Files\OpenModelica1.27.1-64bit\bin\omc.exe`, PATH에는 없음). 프로토타입은 `proto/`.
- `a`는 K와 관 물성으로 계산하되 사용자가 직접 override할 수 있게 한다 (공기 혼입 민감도 때문).

## 문서
- 진행 계획과 미결 사항: @docs/PLAN.md
- 이론, 수식, 스텝/솔버 설계: @docs/MOC_DESIGN.md

## 작업 규칙
- 결정이 바뀌거나 새로 확정되면 이 파일과 docs/ 를 함께 갱신한다.
- 검증 기준은 Joukowsky 해 (ΔH = a·ΔV/g)와 해석 해/기존 MOC 결과 비교.
