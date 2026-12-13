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
- **현재 기준 모델: `proto/DgcmPipeSF.mo`** (staggered DGCM + 준정상 마찰 + 명시적 Brunone-Vítkovský, 밸브단은 기체 부피 상태). 밸브 폐쇄는 선형(지수 감쇠 금지). 안정 조건은 모델 assert로 강제: ψ∈[0.75,1], k≤0.3 및 k·N≤8, α0∈[1e-12,0.1]. 솔버는 가변 스텝 암시적(dassl/ida/cvode/gbode), 고정 스텝 euler/rk는 발산. 점검 도구는 `proto/stab/`, 결과는 docs/PLAN.md. 앞의 DvcmPipe/DgcmPipe 항목은 이력이다.
- **컴포넌트: 루트의 `MOCPipe.mo`** (`MOCPipe.Pipe` + `MOCPipe.Examples`). 커넥터는 `Modelica.Fluid` FluidPort. 증기압은 `p_vapour`(기본 1000 Pa = 0.01 bar 절대압, 추후 변경 가능하게). 수치부를 고치면 `proto/DgcmPipeSF.mo`와의 회귀(93.750 m)를 확인한다.
- N 홀짝 차이는 작은 N에서만 큼 → 코멘트만 남김 (기본 N=40).
- 우선순위 (2026-12-13 사용자): 수치 모델의 안정성·타당성 먼저, 실험값 일치(상수 보정)는 나중.

## 문서
- 진행 계획과 미결 사항: @docs/PLAN.md
- 이론, 수식, 스텝/솔버 설계: @docs/MOC_DESIGN.md

## 작업 규칙
- 결정이 바뀌거나 새로 확정되면 이 파일과 docs/ 를 함께 갱신한다.
- 검증 기준은 Joukowsky 해 (ΔH = a·ΔV/g)와 해석 해/기존 MOC 결과 비교.
