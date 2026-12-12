const pptxgen = require('pptxgenjs');
const pres = new pptxgen();
pres.layout = 'LAYOUT_16x9';
pres.title = '수격(서지) 해석: 이론·모델·수치기법 정리';
const F='Malgun Gothic', EQ='Cambria Math';
const DK='0B3C49', MID='1F6F78', LT='E8F1F2', AC='F2A541', RED='C0392B', GRN='2E8B57', YEL='D9A400', TX='1B2A2F', MUT='5B6B70', GRY='5B6B70';
pres.defineSlideMaster({title:'CONTENT',background:{color:'FFFFFF'},
 objects:[{placeholder:{options:{name:'title',type:'title',x:0.5,y:0.25,w:9,h:0.75,fontFace:F,fontSize:24,bold:true,color:DK,align:'left',valign:'middle',margin:0},text:''}}],
 slideNumber:{x:9.2,y:5.25,fontFace:F,fontSize:10,color:MUT}});
pres.defineSlideMaster({title:'DARK',background:{color:DK}});
let secCount=0;
function slide(t,n){const s=pres.addSlide({masterName:'CONTENT'});s.addText(t,{placeholder:'title'});if(n)s.addNotes(n);return s;}
function tag(s,x,y,w,label,color,h=0.32){s.addShape(pres.ShapeType.roundRect,{x,y,w,h,fill:{color},rectRadius:0.08,line:{color,width:0}});s.addText(label,{x,y,w,h,fontFace:F,fontSize:11,bold:true,color:'FFFFFF',align:'center',valign:'middle',margin:0,isTextBox:true});}
function card(s,x,y,w,h,head,body,opt={}){s.addShape(pres.ShapeType.roundRect,{x,y,w,h,fill:{color:opt.fill||LT},line:{color:opt.fill||LT,width:0},rectRadius:0.08});
 s.addText(head,{x:x+0.15,y:y+0.08,w:w-0.3,h:0.38,fontFace:F,fontSize:opt.hs||14,bold:true,color:DK,valign:'middle',margin:0,isTextBox:true});
 s.addText(body,{x:x+0.15,y:y+0.48,w:w-0.3,h:h-0.55,fontFace:F,fontSize:opt.bs||12,color:TX,valign:'top',margin:0,isTextBox:true});}
function eq(s,x,y,w,h,lines,fs=14){s.addShape(pres.ShapeType.roundRect,{x,y,w,h,fill:{color:'F4F7F8'},line:{color:'C9D6D8',width:0.75},rectRadius:0.06});
 s.addText(lines.map((l,i)=>({text:l,options:{breakLine:i<lines.length-1}})),{x:x+0.15,y,w:w-0.3,h,fontFace:EQ,fontSize:fs,color:DK,valign:'middle',margin:0,isTextBox:true,paraSpaceAfter:3});}
const H=(t)=>({text:t,options:{bold:true,color:'FFFFFF',fill:{color:DK}}});
function table(s,rows,y,colW,fs=12,rowH=0.42){s.addTable(rows,{x:0.5,y,w:colW.reduce((a,b)=>a+b,0),colW,fontFace:F,fontSize:fs,color:TX,border:{type:'solid',color:'C9D6D8',pt:0.75},rowH,valign:'middle'});}
function divider(num,title,sub){const s=pres.addSlide({masterName:'DARK'});
 s.addText(num,{x:0.6,y:1.5,w:2,h:1,fontFace:F,fontSize:54,bold:true,color:AC,margin:0,isTextBox:true});
 s.addText(title,{x:0.6,y:2.5,w:8.8,h:0.8,fontFace:F,fontSize:34,bold:true,color:'FFFFFF',margin:0,isTextBox:true});
 s.addText(sub,{x:0.6,y:3.35,w:8.8,h:0.6,fontFace:F,fontSize:16,color:'CADCE0',margin:0,isTextBox:true});}

// 1 title
let s=pres.addSlide({masterName:'DARK'});
s.addText('수격(서지) 해석 정리',{x:0.6,y:1.3,w:8.8,h:0.9,fontFace:F,fontSize:42,bold:true,color:'FFFFFF',margin:0,isTextBox:true});
s.addText('이론 → 모델 → 수치기법 → Modelica 구현',{x:0.6,y:2.3,w:8.8,h:0.5,fontFace:F,fontSize:22,color:'CADCE0',margin:0,isTextBox:true});
s.addText('Transients.Flow 자료 35건 분석 | OpenModelica MOC Pipe 프로젝트 | 2026-12-12',{x:0.6,y:4.5,w:8.8,h:0.4,fontFace:F,fontSize:13,color:AC,margin:0,isTextBox:true});

// 2 map
s=slide('전체 지도: 문제를 4개 층으로 나눈다','수격 문제는 이론(방정식) → 모델(물리 보강) → 수치기법 → 구현 환경의 4층으로 나뉜다. 이후 슬라이드는 이 순서를 따른다.');
const layers=[['A 이론','1D 연속·운동량식\n파속(Korteweg)\nJoukowsky',DK],['B 모델','마찰(준정상·비정상)\n경계조건\n공동(DVCM·DGCM)\nFSI·점탄성',MID],['C 수치기법','MOC(Cr=1, 보간)\nFVM·Lax-Wendroff\nTLM',  '3B7F86'],['D 구현','Modelica·OOMS\n상용 코드\n성능·정확도','5E9CA2']];
layers.forEach((l,i)=>{const x=0.5+i*2.3;
 s.addShape(pres.ShapeType.roundRect,{x,y:1.3,w:2.1,h:0.6,fill:{color:l[2]},line:{color:l[2],width:0},rectRadius:0.08});
 s.addText(l[0],{x,y:1.3,w:2.1,h:0.6,fontFace:F,fontSize:16,bold:true,color:'FFFFFF',align:'center',valign:'middle',margin:0,isTextBox:true});
 s.addShape(pres.ShapeType.roundRect,{x,y:2.0,w:2.1,h:2.0,fill:{color:LT},line:{color:LT,width:0},rectRadius:0.08});
 s.addText(l[1],{x:x+0.12,y:2.05,w:1.86,h:1.9,fontFace:F,fontSize:13,color:TX,valign:'middle',margin:0,isTextBox:true});
 if(i<3) s.addText('▶',{x:x+2.1,y:2.7,w:0.2,h:0.5,fontFace:F,fontSize:14,color:AC,align:'center',margin:0,isTextBox:true});});
s.addText('각 층의 선택이 아래 층의 제약이 된다. 예: 공동 모델을 넣으면 Cr=1 격자와 노드별 상태가 필요하다.',{x:0.5,y:4.3,w:9,h:0.5,fontFace:F,fontSize:14,color:TX,margin:0,isTextBox:true});

// 3 source map
s=slide('자료 지도: 어느 자료가 어느 층을 다루는가');
table(s,[[H('층'),H('핵심 자료'),H('보조 자료')],
 ['A 이론','Ghidaoui 리뷰(2005), Bratland Pipe Flow 1 (7장 MOC)','Mambretti 책, Sharp, KSB, Parmakian(스캔)'],
 ['B 마찰','Ghidaoui §4, Bergant·Tijsseling 2001','Urbanowicz 2017, Suárez(2005), Johnston 2014'],
 ['B 공동','Bergant·Simpson·Tijsseling 리뷰, Mambretti 8~9장','Barten 2008, Bratland Pipe Flow 2'],
 ['B 기타물리','Tawfik(점탄성), Carlsson(FSI·실험)','Shu(Galerkin 주파수 마찰)'],
 ['C 수치기법','Pal·Karney 2021, Twyman 2018, Ghidaoui §5','Mambretti 5장, Lagrangian vs Eulerian'],
 ['C·D TLM','Krus 튜토리얼, Braun 박사논문, Velut 2011','Sjölund 2010, van der Buhs 2017, Johnston'],
 ['D 구현','Pérez·Dormido 2022(LiqHammer)','Flowmaster, ThermoSysPro']],1.15,[1.3,4.4,3.3],12,0.5);

divider('A','이론','방정식, 파속, 특성선');

// 5 equations
s=slide('1D 수격식: 7가지 가정 위에서 성립한다','가정은 Bergant·Tijsseling 2001 §2의 목록. 지배식은 Ghidaoui §2, Allievi가 대류항 무시를 보임.');
eq(s,0.5,1.2,5.4,1.55,['연속:  ∂H/∂t + (a²/gA) ∂Q/∂x = 0','운동량: ∂Q/∂t + gA ∂H/∂x + (f/2DA) Q|Q| = 0','Joukowsky:  ΔH = −(a/g) ΔV'],15);
s.addText('대류항 V∂V/∂x, V∂H/∂x는 Mach 수가 작아 생략(Allievi). 마찰항 f Q|Q|가 준정상 가정이다.',{x:0.5,y:2.9,w:5.4,h:0.8,fontFace:F,fontSize:13,color:TX,margin:0,isTextBox:true});
card(s,6.1,1.2,3.4,3.7,'성립 가정',
 [{text:'1D, 단면 평균',options:{bullet:true,breakLine:true}},{text:'마찰은 준정상',options:{bullet:true,breakLine:true}},{text:'관이 가득 참',options:{bullet:true,breakLine:true}},{text:'공동 없음(p > p_v)',options:{bullet:true,breakLine:true}},{text:'자유기체 미량 → a 일정',options:{bullet:true,breakLine:true}},{text:'관·유체 선형 탄성',options:{bullet:true,breakLine:true}},{text:'구조 연성 약함',options:{bullet:true}}],{bs:13});
s.addText('우리 프로토타입: 같은 식, Q|Q| 마찰, 가정 4·5는 DGCM으로 완화.',{x:0.5,y:3.8,w:5.4,h:0.9,fontFace:F,fontSize:13,bold:true,color:MID,margin:0,isTextBox:true});

// 6 wave speed
s=slide('파속 a: 유체 압축성과 관 탄성이 결정한다','Korteweg 식은 Ghidaoui §3 (식 26, 27). c1은 지지 조건. 수치 예는 우리 프로토타입 값.');
eq(s,0.5,1.2,5.6,1.0,['a² = (K/ρ) / (1 + c₁ · K D / (E e))'],18);
table(s,[[H('지지 조건'),H('c₁')],['신축이음 있음 (Korteweg)','1'],['상류단만 고정','1 − ν/2'],['전 구간 고정','1 − ν²']],2.4,[3.4,2.2],12,0.4);
card(s,6.3,1.2,3.2,3.7,'값이 흔들리는 요인',
 [{text:'용존·자유기체: 유효 K가 크게 낮아져 a가 수백 m/s로 떨어진다',options:{bullet:true,breakLine:true}},{text:'점탄성 관(PE, PP): 크리프로 감쇠 증가',options:{bullet:true,breakLine:true}},{text:'FSI: 관 축방향 응력이 선행파를 만든다',options:{bullet:true,breakLine:true}},{text:'a는 측정이 가장 확실(Bergant)',options:{bullet:true}}],{bs:12});
s.addText('예: K=2.2 GPa, D=0.5 m, e=10 mm, E=200 GPa → a≈1191 m/s. 실험 장치(D=22 mm, e=1.6 mm)는 a=1319 m/s.',{x:0.5,y:4.05,w:5.6,h:0.8,fontFace:F,fontSize:12,color:MUT,margin:0,isTextBox:true});

// 7 characteristics
s=slide('특성선과 MOC: PDE를 특성선 위의 ODE로 바꾼다','Ghidaoui §11.1 식 63~66. x-t 격자는 Δx = aΔt로 잡는다.');
// x-t diagram
const gx=0.7, gy=1.35, gw=3.6, gh=3.2;
s.addShape(pres.ShapeType.rect,{x:gx,y:gy,w:gw,h:gh,fill:{color:'F4F7F8'},line:{color:'C9D6D8',width:0.75}});
[[0.2,0.9],[1.8,0.9],[3.4,0.9]].forEach(p=>{s.addShape(pres.ShapeType.ellipse,{x:gx+p[0]-0.06,y:gy+gh-p[1]-0.06+0.3,w:0.12,h:0.12,fill:{color:MID},line:{color:MID,width:0}});});
s.addShape(pres.ShapeType.ellipse,{x:gx+1.8-0.08,y:gy+0.55-0.08,w:0.16,h:0.16,fill:{color:AC},line:{color:AC,width:0}});
s.addShape(pres.ShapeType.line,{x:gx+0.2,y:gy+0.55,w:1.6,h:gh-0.9-0.55+0.3,flipV:true,line:{color:MID,width:1.5}});
s.addShape(pres.ShapeType.line,{x:gx+1.8,y:gy+0.55,w:1.6,h:gh-0.9-0.55+0.3,line:{color:MID,width:1.5}});
s.addText('P',{x:gx+1.95,y:gy+0.35,w:0.4,h:0.3,fontFace:F,fontSize:13,bold:true,color:DK,margin:0,isTextBox:true});
s.addText('A',{x:gx+0.05,y:gy+gh-0.55,w:0.3,h:0.3,fontFace:F,fontSize:12,color:DK,margin:0,isTextBox:true});
s.addText('B',{x:gx+3.45,y:gy+gh-0.55,w:0.3,h:0.3,fontFace:F,fontSize:12,color:DK,margin:0,isTextBox:true});
s.addText('C⁺',{x:gx+0.7,y:gy+1.2,w:0.5,h:0.3,fontFace:F,fontSize:12,color:MID,bold:true,margin:0,isTextBox:true});
s.addText('C⁻',{x:gx+2.7,y:gy+1.2,w:0.5,h:0.3,fontFace:F,fontSize:12,color:MID,bold:true,margin:0,isTextBox:true});
s.addText('x →',{x:gx+gw-0.6,y:gy+gh-0.3,w:0.5,h:0.25,fontFace:F,fontSize:10,color:MUT,margin:0,isTextBox:true});
s.addText('t ↑',{x:gx+0.05,y:gy+0.03,w:0.5,h:0.25,fontFace:F,fontSize:10,color:MUT,margin:0,isTextBox:true});
eq(s,4.6,1.25,4.9,1.9,['C⁺: H_P = C_P − B Q_P','      C_P = H_A + B Q_A − R Q_A|Q_A|','C⁻: H_P = C_M + B Q_P','      C_M = H_B − B Q_B + R Q_B|Q_B|','B = a/(gA),  R = f Δx /(2 g D A²)'],13);
s.addText([{text:'Cr = aΔt/Δx = 1',options:{bold:true,color:DK,breakLine:true}},{text:'특성선이 격자점을 지나므로 보간이 없고 오차가 가장 작다. 양단 경계는 C⁺ 또는 C⁻ 한 식에 경계 조건을 더해 푼다(Thevenin 형태).',options:{}}],{x:4.6,y:3.3,w:4.9,h:1.5,fontFace:F,fontSize:13,color:TX,margin:0,isTextBox:true,valign:'top'});

divider('B','모델','마찰, 경계조건, 공동, 추가 물리');

// 9 friction
s=slide('마찰 모델: 준정상에서 비정상으로','Ghidaoui §4; Brunone 계수는 Bergant·Tijsseling 2001 식 (7)(8); Urbanowicz 2017은 효과적 가중함수.');
table(s,[[H('계층'),H('형태'),H('특징')],
 ['준정상','τ_w = f ρ V|V| / 8','느린 과도에만 적합. 급폐쇄 후반 감쇠 과소, 주기 어긋남'],
 ['순간 가속도형','Brunone: J_u = (k/g)(∂V/∂t + a sign(V) ∂V/∂x)','단순·저비용, 가장 널리 사용. k = √C*/2 (Vardy·Brown)'],
 ['가중함수형','Zielke: 과거 ∂V/∂t의 가중 합성곱','정확하나 이력 저장 비용. 2~3항 지수 근사로 가속 가능(Urbanowicz)'],
 ['TLM 필터형','주파수 의존 마찰을 선형 필터로 근사','Johnston 2014, Velut 2011. 층류 중심'],
 ['2D 모델','단면 속도 분포를 직접 계산','가장 정확, 계산 시간 수 시간 (Mambretti)']],1.1,[1.6,3.7,3.7],12,0.55);
s.addText('우리: 준정상만 구현. Brunone형은 Cr=1 격자에 바로 얹을 수 있다.',{x:0.5,y:4.85,w:9,h:0.35,fontFace:F,fontSize:13,bold:true,color:MID,margin:0,isTextBox:true});

// 10 BC
s=slide('경계조건: 특성선 한 식 + 장치 식','Bratland Pipe Flow 1 §7.3, Ghidaoui §11. 모두 Thevenin 형태 H = c ± Z Q로 쓴다.');
const bc=[['저수조·탱크','H 고정 또는 수위 상태. 상류단 C⁻ 식과 결합'],['밸브','Q = Cv·x·√ΔH. 폐쇄 곡선이 첨두를 결정. 선형 폐쇄는 연속 해'],['펌프','특성곡선 H(Q, N). 정지 시 회전 관성 식이 필요'],['분기·합류','절점 질량 보존 + 압력 연속. 연결 관마다 C 식'],['서지탱크·공기실','부피 상태식(폴리트로픽 기체). 공동 모델과 유사'],['막힘·역지밸브','역류 차단, 이벤트 처리']];
bc.forEach((b,i)=>{const x=0.5+(i%2)*4.6,y=1.2+Math.floor(i/2)*1.2;card(s,x,y,4.4,1.1,b[0],b[1],{bs:12});});
s.addText('Modelica에서는 이 식들이 acausal 커넥터로 직접 연결된다(Pérez: 경계는 연속식으로 풀 것을 권고).',{x:0.5,y:4.9,w:9,h:0.4,fontFace:F,fontSize:12,color:MUT,margin:0,isTextBox:true});

// 11 cavitation models
s=slide('공동 모델: 압력이 증기압 아래로 내려갈 때','Bergant 리뷰 §3.4~3.11, Bergant·Tijsseling 2001 §4. 식 (10)은 staggered 격자의 2Δt 적분.');
eq(s,0.5,1.2,5.3,2.05,['DVCM:  H = H_v 이고 공동 부피 V 증가','dV/dt = Q_d − Q_u','V_t = V_{t−2Δt} + [ψ(Q−Q_u)_t','       + (1−ψ)(Q−Q_u)_{t−2Δt}]·2Δt','V ≤ 0 이면 공동 붕괴, 일반 MOC로 복귀'],13);
eq(s,0.5,3.4,5.3,1.2,['DGCM:  V_g (H + H_a − h_v) = C   (등온)','C = α₀ A Δx (H_a − h_v)','α₀: 기준 자유기체 체적분율 ≈ 1e-7'],13);
card(s,6.0,1.2,3.5,3.4,'세 모델의 위치',
 [{text:'DVCM: 증기 공동만. 가장 단순, 다중 공동 붕괴 시 스파이크',options:{bullet:true,breakLine:true}},{text:'DGCM: 미량 기체로 스파이크 억제. 상용 코드 권장',options:{bullet:true,breakLine:true}},{text:'GIVCM: 계면을 추적하는 연구용. 복잡하고 느림',options:{bullet:true}}],{bs:12});
s.addText('공동 길이 조건 l/Δx < 0.1 (공동 부피 < reach 부피의 10%).',{x:0.5,y:4.7,w:9,h:0.4,fontFace:F,fontSize:12,color:MUT,margin:0,isTextBox:true});

// 12 cavitation comparison
s=slide('공동 모델 비교와 문헌의 권고');
table(s,[[H(''),H('DVCM'),H('DGCM'),H('GIVCM')],
 ['물리','증기 공동만','증기·자유기체 공동','계면 추적, 분포 공동 포함'],
 ['구현 난이도','낮음','낮음','높음'],
 ['스파이크','다중 공동 붕괴 시 발생','α₀, ψ로 억제','적음'],
 ['격자 의존','수렴 안 됨, N을 제한','Liou: 파속 기준 수렴','수렴 양호'],
 ['사용처','대부분 상용 코드','상용 코드 권장','연구용']],1.15,[1.5,2.4,2.6,2.5],12,0.5);
s.addText([{text:'권고 설정  ',options:{bold:true,color:DK}},{text:'staggered grid, ψ = 1.0, α₀ ≈ 1e-7, 최대 공동 < reach 부피의 10%. 마찰 모델은 비정상 마찰이 공동 간격 예측을 개선한다.',options:{}}],{x:0.5,y:4.3,w:9,h:0.7,fontFace:F,fontSize:13,color:TX,margin:0,isTextBox:true});

// 13 other physics
s=slide('추가 물리: 파형을 바꾸는 네 가지 효과','FSI: Bergant·Tijsseling 2001 §5, Carlsson. 점탄성: Tawfik. 열: Barten 2008.');
const op=[['FSI','Poisson 연성(관 축응력)과 junction 연성(굽힘, 밸브). 4식 연립(유체 2 + 관 2). 선행파가 생김.'],['점탄성 관','크리프 함수 J(t)를 Kelvin-Voigt 요소로 근사. 감쇠·주기 변화. Tawfik: Cr=1에서 실험과 가장 잘 맞음.'],['열·상변화','고온·과냉각 시 응축 속도가 첫 첨두를 지배(Barten). 등온 모델로는 불가.'],['2D·난류','Ghidaoui §8~10. 속도 분포와 난류 응답. 정확하나 비용이 큼.']];
op.forEach((o,i)=>{const x=0.5+(i%2)*4.6,y=1.2+Math.floor(i/2)*1.8;card(s,x,y,4.4,1.65,o[0],o[1],{bs:12});});

divider('C','수치기법','MOC 변형, FVM, Lax-Wendroff, TLM');

// 15 MOC variants
s=slide('MOC의 선택지: Cr = 1 또는 보간','Pal·Karney 2021 §3, Ghidaoui §5, Twyman 2018, Tawfik.');
table(s,[[H('방식'),H('내용'),H('장단점')],
 ['고정 격자 Cr=1','Δt = Δx/a, 특성선이 격자점을 통과','가장 정확, 단순. 관마다 Δt가 같아야 함'],
 ['공간선 보간','Cr<1, 이전 시각 인접점 사이를 보간','임의 Δt. 수치 감쇠·분산, 질량·운동량 보존 불확실'],
 ['시간선 보간','Goldberg·Wylie. 이전 시간 해로 보간','공간선보다 정확하나 감쇠 존재'],
 ['파속·길이 조정','a 또는 L을 살짝 바꿔 Cr=1','간단. 오차가 파형에 반영됨'],
 ['5점 2차 MOC','Twyman: 인공 점성과 5점 보간','넓은 Cr 범위에서 정확. 구현 복잡']],1.1,[1.9,3.5,3.6],12,0.55);
s.addText('결론: 파속이 일정하면 Cr=1이 최선이다. Tawfik도 Cr=1에서 실험과 가장 잘 맞는다고 보고.',{x:0.5,y:4.85,w:9,h:0.35,fontFace:F,fontSize:13,bold:true,color:MID,margin:0,isTextBox:true});

// 16 alternatives
s=slide('대안 기법: FVM, Lax-Wendroff, Lagrangian, TLM','Pal·Karney §4~6, Mambretti 5장, Numerical Methods (Lagrangian vs Eulerian), Krus.');
table(s,[[H('기법'),H('핵심'),H('비고')],
 ['FVM (Godunov)','Riemann 해로 셀 경계 플럭스','1차는 MOC와 정확도·속도가 비슷. 대류항과 공동에 유연'],
 ['Lax-Wendroff','CFL ≤ 1, 2차 정확도','분산 진동. Cr이 낮으면 확산(Mambretti 그림)'],
 ['Lagrangian 파 추적','파 이동을 추적, 변화 시점에만 갱신','대형 네트워크에서 계산 효율적, 정확도는 비슷'],
 ['TLM (전송선)','파동 변수 c로 양단을 분리','MOC와 수학적으로 동일. 병렬·분산 시뮬레이션에 유리'],
 ['주파수 영역·Galerkin','전달 행렬, 모드 합','Shu 1997: 주파수 의존 마찰, 선형 문제 위주']],1.15,[1.9,3.2,3.9],12,0.62);

// 17 TLM
s=slide('TLM은 MOC의 다른 표현이다','Krus 튜토리얼, Sjölund 2010 식 (1)~(6), Braun 2015, Velut 2011.');
eq(s,0.5,1.2,5.2,2.2,['p₁(t) = c₁ + Z_c q₁(t)','p₂(t) = c₂ + Z_c q₂(t)','c₁(t) = p₂(t−T) + Z_c q₂(t−T)','c₂(t) = p₁(t−T) + Z_c q₁(t−T)','Z_c = ρ a / A,   T = L / a'],15);
card(s,5.9,1.2,3.6,3.7,'MOC와의 대응',
 [{text:'Z_c = B, T = Δt (한 reach)',options:{bullet:true,breakLine:true}},{text:'c는 C_P, C_M과 같은 역할',options:{bullet:true,breakLine:true}},{text:'양단이 시간 지연으로 분리 → 각 부품이 독립된 로컬 솔버를 쓸 수 있다',options:{bullet:true,breakLine:true}},{text:'Velut: 집중 TLM + 동적 마찰, MSL 50분할보다 빠름 (압력 사례 8.6초 대 100초)',options:{bullet:true}}],{bs:12});
s.addText('우리의 "양단 delay" 방식 A가 TLM이다. N-reach 확장은 MOC 격자와 같다.',{x:0.5,y:3.6,w:5.2,h:0.9,fontFace:F,fontSize:13,bold:true,color:MID,margin:0,isTextBox:true});

divider('D','구현 환경','Modelica·OOMS, 성능, 실무 코드');

// 19 implementations
s=slide('구현 사례: 같은 MOC를 어떻게 올렸나','Pérez·Dormido 2022, Sjölund 2010, Velut 2011, Braun 2015.');
table(s,[[H('사례'),H('도구'),H('방식'),H('교훈')],
 ['LiqHammer (Pérez)','EcosimPro (Modelica 유사)','내부 sample 이벤트 + 연속 경계, 공통 Δt, 약 1,500줄','상용 MOC와 동등한 정확도·속도'],
 ['Sjölund 2010','OpenModelica','delay, sample, der() 비교','DASSL이 delay에서 스텝 제한 안 함. sample 느림(3.65 s)'],
 ['Velut 2011','Dymola','집중 TLM + 동적 마찰 필터','연속 솔버와 잘 맞고 빠름(층류 위주)'],
 ['Hopsan (Braun)','C++ 전용','TLM + 고정 스텝 로컬 솔버','분산·병렬 시뮬레이션'],
 ['MSL 관 모델','Modelica.Fluid','FVM, staggered grid','파동 해상에 많은 분할 필요']],1.15,[1.7,1.7,3.0,2.6],11,0.62);

// 20 chart
s=slide('성능: 이산 MOC가 준이산(FVM) 방식보다 정확하다','Pérez·Dormido 2022 표 1. 사례 1 밸브 최대 수두의 오차(%). 기준은 같은 문제의 해.');
s.addChart(pres.charts.LINE,[{name:'LiqHammer (이산 MOC)',labels:['4','8','20','40','80','100'],values:[0.58,0.47,0.49,0.33,0.06,0.13]},{name:'PipeliqTran (준이산)',labels:['4','8','20','40','80','100'],values:[21.74,17.84,10.86,7.57,5.00,4.19]}],
 {x:0.5,y:1.2,w:6.0,h:3.8,chartColors:[MID,AC],lineSize:3,lineDataSymbolSize:7,showTitle:false,showLegend:true,legendPos:'b',legendFontFace:F,legendFontSize:11,legendColor:TX,showValue:false,catAxisLabelFontFace:F,catAxisLabelFontSize:11,catAxisLabelColor:TX,valAxisLabelFontFace:F,valAxisLabelFontSize:10,valAxisLabelColor:MUT,valGridLine:{color:'D9E2E4',size:0.5},catGridLine:{style:'none'},showCatAxisTitle:true,catAxisTitle:'관의 reach 수',catAxisTitleFontFace:F,catAxisTitleFontSize:11,catAxisTitleColor:MUT,showValAxisTitle:true,valAxisTitle:'오차 (%)',valAxisTitleFontFace:F,valAxisTitleFontSize:11,valAxisTitleColor:MUT});
s.addText([{text:'읽는 법',options:{bold:true,color:DK,breakLine:true}},{text:'이산 MOC는 4 reach에서도 오차 0.6%. 준이산 방식은 100 reach에서도 4%.',options:{breakLine:true}},{text:' ',options:{breakLine:true}},{text:'CPU 시간: 4 reach 0.14 s, 100 reach 3.03 s (LiqHammer). 준이산은 100 reach에서 55 s.',options:{}}],{x:6.7,y:1.3,w:2.8,h:3.6,fontFace:F,fontSize:12,color:TX,margin:0,isTextBox:true,valign:'top'});

// 21 practice
s=slide('실무 코드와 현실적 정확도');
table(s,[[H('자료'),H('핵심 내용')],
 ['Ghidaoui 리뷰 §12','Pipenet, Hytran, Flowmaster 등. 모두 MOC 기반, 공동은 DVCM/DGCM이 보통'],
 ['KSB (Water Hammer)','MOC 해석의 수치 정확도는 입력(마찰, 관 변형)의 불확실성보다 훨씬 높다'],
 ['Bratland Pipe Flow 1 §7','MOC 경계조건, 정상상태 초기화, 비선형 안정성, 장단점 정리'],
 ['Sharp (Practical Solutions)','서지 완화 장치와 설계 지침. 공동 분리는 해석 코드가 다루지 못하는 경우도 언급'],
 ['Carlsson 2016','MOC 코드가 RELAP5보다 첫 압력 구배를 정확히 예측. FSI·비정상 마찰은 후속 과제']],1.15,[2.6,6.4],12,0.65);

divider('E','우리 프로젝트와의 대응','무엇을 골랐고 무엇이 남았나');

// 23 mapping
s=slide('이론 → 모델 → 우리의 선택 → 문헌 근거');
table(s,[[H('층'),H('우리의 선택'),H('문헌 근거'),H('상태')],
 ['방정식','1D, Q|Q| 마찰, 대류항 무시','Ghidaoui, Allievi',{text:'일치',options:{bold:true,color:GRN}}],
 ['파속','K와 관 물성으로 계산, 사용자 override','Korteweg, 자유기체 민감',{text:'일치',options:{bold:true,color:GRN}}],
 ['격자','Cr=1, staggered, 공통 Δt 가능 구조','Pal, Tawfik, Pérez',{text:'일치',options:{bold:true,color:GRN}}],
 ['경계','연속 Thevenin 경계 + 이산 내부 노드','Pérez, Krus',{text:'일치',options:{bold:true,color:GRN}}],
 ['공동','DGCM ψ=1 α₀≈1e-7, DVCM 옵션','Bergant 리뷰',{text:'일치',options:{bold:true,color:GRN}}],
 ['마찰','준정상만','Brunone, Zielke',{text:'미구현',options:{bold:true,color:RED}}],
 ['다중 관·펌프','없음','Pérez(공통 Δt, Karney 음해법)',{text:'미구현',options:{bold:true,color:RED}}],
 ['FSI·점탄성·열','없음','Tawfik, Carlsson, Barten',{text:'범위밖',options:{bold:true,color:GRY}}]],1.1,[1.5,3.3,2.9,1.3],12,0.45);

// 24 our equations
s=slide('우리 프로토타입의 노드 방정식 (DGCM, staggered)','proto/DgcmPipeS.mo. 내부 노드는 격tick으로 갱신, 양단은 연속 Thevenin.');
eq(s,0.5,1.2,5.6,2.9,['Q_u = (C_P − H)/B,   Q_d = (H − C_M)/B','C_P = H_A + B Q_A − R Q_A|Q_A|','C_M = H_B − B Q_B + R Q_B|Q_B|','V_g (H + H_a) = C_g','V_g = V_g,old + 2Δt [ψ(Q_d−Q_u) + (1−ψ)(Q_d−Q_u)_old]','→ H에 대한 이차식, 닫힌 형태 해'],13);
card(s,6.3,1.2,3.2,2.9,'양단 경계',
 [{text:'밸브단: 수두 H_b를 상태로',options:{bullet:true,breakLine:true}},{text:'dH_b/dt = −(H_b+H_a)²/C_e · (Q_b − Q_p)',options:{bullet:true,breakLine:true}},{text:'부피를 상태로 두면 음수로 넘어가 붕괴함',options:{bullet:true}}],{bs:12});
s.addText('벤치마크 결과: 고전 첨두는 문헌과 일치(62.1 대 62.3 m), 공동 후 첨두는 측정 95.6 m보다 약 10~30% 낮음.',{x:0.5,y:4.25,w:9,h:0.6,fontFace:F,fontSize:13,bold:true,color:MID,margin:0,isTextBox:true});

// 25 next
s=slide('남은 과제와 근거 자료');
table(s,[[H('과제'),H('방법'),H('근거 자료')],
 ['벤치마크 편차 분리','밸브단 경계, 마찰계수, 경사 변경','Bergant·Tijsseling 2001'],
 ['비정상 마찰','Brunone/Vítkovský를 staggered 격자에 추가','Ghidaoui §4, Bergant 리뷰'],
 ['α₀ 보정','같은 장치의 측정으로 정함','Bergant 리뷰, Mambretti 9장'],
 ['다중 관 구조','공통 Δt, 짧은 관은 Karney 음해법','Pérez·Dormido'],
 ['컴포넌트화','Modelica.Fluid 커넥터와 단순 (H,Q) 커넥터 비교','Sjölund, Velut'],
 ['점탄성·FSI','관 물성 옵션으로 추가 검토','Tawfik, Carlsson']],1.15,[2.4,3.9,2.7],12,0.55);

// 26 limits
s=slide('읽은 범위와 한계');
s.addText([
 {text:'깊이 읽음: Bergant 리뷰, Bergant·Tijsseling 2001, Ghidaoui, Pal·Karney, Pérez·Dormido, Sjölund, Velut, Barten, Carlsson.',options:{bullet:true,breakLine:true}},
 {text:'장(章)과 핵심 절만 확인: Mambretti, Tawfik, Suárez, Urbanowicz, Twyman, Krus, Braun, Bratland.',options:{bullet:true,breakLine:true}},
 {text:'목차·키워드 수준: Sharp, KSB, Flowmaster, Johnston, van der Buhs, Shu.',options:{bullet:true,breakLine:true}},
 {text:'읽지 못함: Parmakian(스캔본). 무관: 가스터빈, ThermoSysPro, 엔진 모델.',options:{bullet:true,breakLine:true}},
 {text:'식은 PDF 텍스트에서 읽은 것을 정리했고, 일부는 표기가 깨져 표준 형태로 다시 썼다. 인용 전에 원문 대조가 필요하다.',options:{bullet:true}}],
 {x:0.6,y:1.3,w:8.8,h:3.6,fontFace:F,fontSize:15,color:TX,valign:'top',paraSpaceAfter:10,margin:0,isTextBox:true});

pres.writeFile({fileName:'Surge_theory_and_models.pptx'}).then(()=>console.log('ok'));
