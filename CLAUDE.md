# OpenModelica MOC Pipe

Modelica 유동해석용 1D Pipe 컴포넌트 개발. Method of Characteristics(MOC)로 surge(water hammer) 압력 wave 전달을 모사한다.

## 확정된 결정
- 유체는 밀도 일정한 약압축성 액체. 압축성과 관 탄성은 **Bulk Modulus K** 및 관 물성으로 파속 `a`에 반영한다 (완전 비압축 아님: a→∞면 wave 없음).
- MOC는 Courant=1 구조(Δt=Δx/a). **구현은 `delay()`가 아니라 Pipe 내부 직접 이력 버퍼(`when sample(0,dt)` + `pre()` 배열)로 간다** (delay는 출력 간격 의존과 파면 번짐 때문에 기각, 비교 결과는 docs/PLAN.md). 다음: 연속 경계 + 이산 내부 노드 하이브리드.
- 솔버 스텝은 모델 언어로 직접 제어 불가. delay() 방식은 `-maxStepSize` 무효, `Interval` 의존으로 기각. 직접 버퍼(MocGrid)는 솔버/출력 설정에 독립적임을 확인 (Interval 1.0과 0.005에서 동일 파형).
- 개발 환경: OpenModelica 1.27.1 (`C:\Program Files\OpenModelica1.27.1-64bit\bin\omc.exe`, PATH에는 없음). 프로토타입은 `proto/`.
- Cavitation: DVCM(proto/DvcmPipe.mo)은 첫 공동 사건만 N 수렴·해석해 일치, 후반 스파이크는 N 증가 시 비수렴. DGCM(proto/DgcmPipe.mo)은 ψ=1.0 + 자유기체 α0≳1e-5에서만 N 수렴 (α0는 보정 파라미터). 기본값 후보: ψ=1.0, α0=1e-5. 실험 기준 비교는 미완 (docs/PLAN.md).
- 수렴 문제 문헌조사 결과(docs/PLAN.md): rectangular grid는 chessboard instability 위험 → **staggered grid(노드 격tick 갱신, 공동 부피 2Δt 적분)** 사용. 컴포넌트 기본은 **DGCM, ψ=1.0, α0≈1e-7** (staggered에서 ψ=0.5는 발산). 단 수렴값이 α0에 의존하므로 실험 기준 비교로 보정 필요. DVCM은 옵션.
- `a`는 K와 관 물성으로 계산하되 사용자가 직접 override할 수 있게 한다 (공기 혼입 민감도 때문).

## 문서
- 진행 계획과 미결 사항: @docs/PLAN.md
- 이론, 수식, 스텝/솔버 설계: @docs/MOC_DESIGN.md

## 작업 규칙
- 결정이 바뀌거나 새로 확정되면 이 파일과 docs/ 를 함께 갱신한다.
- 검증 기준은 Joukowsky 해 (ΔH = a·ΔV/g)와 해석 해/기존 MOC 결과 비교.
