const pptxgen = require('pptxgenjs');
const pres = new pptxgen();
pres.layout = 'LAYOUT_16x9';
pres.title = '문헌 검토 대비 작업 타당성 평가';
const F = 'Malgun Gothic';
const DK='0B3C49', MID='1F6F78', LT='E8F1F2', AC='F2A541', RED='C0392B', GRN='2E8B57', YEL='D9A400', TX='1B2A2F', MUT='5B6B70';

pres.defineSlideMaster({ title:'CONTENT', background:{color:'FFFFFF'},
  objects:[{placeholder:{options:{name:'title',type:'title',x:0.5,y:0.3,w:9,h:0.8,fontFace:F,fontSize:26,bold:true,color:DK,align:'left',valign:'middle',margin:0},text:''}}],
  slideNumber:{x:9.2,y:5.25,fontFace:F,fontSize:10,color:MUT}});
pres.defineSlideMaster({ title:'DARK', background:{color:DK}});

function slide(title, notes){ const s=pres.addSlide({masterName:'CONTENT'}); s.addText(title,{placeholder:'title'}); if(notes) s.addNotes(notes); return s; }
function tag(s,x,y,w,label,color){ s.addShape(pres.ShapeType.roundRect,{x,y,w,h:0.34,fill:{color},rectRadius:0.08,line:{color,width:0}}); s.addText(label,{x,y,w,h:0.34,fontFace:F,fontSize:12,bold:true,color:'FFFFFF',align:'center',valign:'middle',margin:0,isTextBox:true}); }

// 1 title
let s=pres.addSlide({masterName:'DARK'});
s.addText('지금까지의 작업은 타당한가',{x:0.6,y:1.4,w:8.8,h:1.0,fontFace:F,fontSize:40,bold:true,color:'FFFFFF',margin:0,isTextBox:true});
s.addText('Transients.Flow 자료 검토와 MOC Pipe 프로토타입 비교',{x:0.6,y:2.5,w:8.8,h:0.5,fontFace:F,fontSize:20,color:'CADCE0',margin:0,isTextBox:true});
s.addText('OpenModelica 1D Pipe (MOC, 서지 · 공동) | 2026-12-12',{x:0.6,y:4.5,w:8.8,h:0.4,fontFace:F,fontSize:14,color:AC,margin:0,isTextBox:true});

// 2 bottom line
s=slide('결론: 방향은 맞고, 정량 검증이 남아 있다','핵심 메시지: 엉뚱한 방향이 아님. 다만 실험 대비 정량 검증은 아직 부족.');
const cards=[
 ['일치',GRN,'핵심 설계 선택(Cr=1 이산 MOC, 연속 경계, 직접 버퍼, staggered grid, DGCM ψ=1·α0≈1e-7)이 문헌 권고와 같다.'],
 ['일치',GRN,'수렴이 안 되는 현상은 우리 버그가 아니라 DVCM 계열의 알려진 성질이다.'],
 ['부족',YEL,'실험 기준과는 아직 맞지 않는다. 같은 조건에서 측정 최대 95.6 m, 우리 모델은 약 70 m.'],
 ['미구현',RED,'비정상 마찰, 열효과, 다중 파이프 시간 간격 처리는 문헌이 필수로 꼽지만 아직 없다.']];
cards.forEach((c,i)=>{ const y=1.3+i*0.95;
  s.addShape(pres.ShapeType.roundRect,{x:0.5,y,w:9,h:0.82,fill:{color:LT},line:{color:LT,width:0},rectRadius:0.08});
  tag(s,0.65,y+0.24,0.95,c[0],c[1]);
  s.addText(c[2],{x:1.8,y,w:7.5,h:0.82,fontFace:F,fontSize:14,color:TX,valign:'middle',margin:0,isTextBox:true}); });

// 3 reviewed material
s=slide('검토한 자료: 35개 파일, 중복 제외 약 30건','중복: Ghidaoui 리뷰 2건, Pal 리뷰 2건, Sharp 2건, Mambretti 2건. Parmakian 책은 스캔본이라 텍스트 추출 불가.');
const rows=[
 [{text:'분류',options:{bold:true,color:'FFFFFF',fill:{color:DK}}},{text:'대표 자료',options:{bold:true,color:'FFFFFF',fill:{color:DK}}},{text:'관련도',options:{bold:true,color:'FFFFFF',fill:{color:DK}}}],
 ['공동·수주분리','Bergant·Simpson·Tijsseling 리뷰, Bergant·Tijsseling 2001','핵심'],
 ['Modelica 구현','Pérez·Dormido 2022, Velut·Tummescheit 2011, Sjölund 2010','핵심'],
 ['MOC 수치기법','Ghidaoui 리뷰, Pal·Karney 2021, Twyman, Mambretti 책','높음'],
 ['실험·응용','Barten 2008, Carlsson 2016, Tawfik, Suárez','중간'],
 ['TLM 이론','Krus, Braun, Johnston, van der Buhs, Shu','참고'],
 ['개론·실무서','Sharp, KSB, Bratland, Flowmaster, 서지탱크','참고'],
 ['무관','가스터빈, ThermoSysPro, 엔진 모델','제외']];
s.addTable(rows,{x:0.5,y:1.3,w:9,colW:[1.9,5.6,1.5],fontFace:F,fontSize:13,color:TX,border:{type:'solid',color:'C9D6D8',pt:0.75},rowH:0.46,valign:'middle'});
s.addText('깊이 읽은 것은 핵심·높음 분류. 나머지는 목차와 키워드로 확인했다.',{x:0.5,y:5.0,w:8.5,h:0.3,fontFace:F,fontSize:11,color:MUT,margin:0,isTextBox:true});

// 4 comparison 1
function cmp(title,items,notes){ const s=slide(title,notes);
  items.forEach((it,i)=>{ const y=1.25+i*1.0;
    s.addShape(pres.ShapeType.roundRect,{x:0.5,y,w:9,h:0.9,fill:{color:LT},line:{color:LT,width:0},rectRadius:0.08});
    s.addText(it[0],{x:0.65,y:y+0.05,w:2.4,h:0.8,fontFace:F,fontSize:14,bold:true,color:DK,valign:'middle',margin:0,isTextBox:true});
    s.addText(it[1],{x:3.1,y:y+0.05,w:5.2,h:0.8,fontFace:F,fontSize:13,color:TX,valign:'middle',margin:0,isTextBox:true});
    tag(s,8.4,y+0.28,0.95,it[2],it[3]); }); return s; }
cmp('우리 선택과 문헌 (1): 구조',[
 ['이산 MOC + 연속 경계','Pérez·Dormido: 내부 노드는 sample 이벤트, 경계는 연속식. 같은 구조로 상용 코드와 비슷한 정확도.','일치',GRN],
 ['Cr=1 고정','Pal: Cr=1이면 가장 정확, 보간은 비물리적 감쇠를 만든다.','일치',GRN],
 ['delay() 기각','Sjölund: DASSL은 delay에서 스텝을 제한하지 않는다. 우리가 본 Interval 의존과 같은 현상.','일치',GRN],
 ['sample 비용','Sjölund: sample은 delay보다 약 28배 느림(3.65 s 대 0.13 s). 우리는 시간 이벤트 120회로 무난했다.','주의',YEL]],
 'Sjölund는 2010년 OpenModelica 기준이라 현재 버전에서 달라졌을 수 있음.');
cmp('우리 선택과 문헌 (2): 공동 모델',[
 ['DVCM 스파이크','문헌: 분포 공동에서 비물리적 스파이크가 DVCM의 주된 결함. 우리 후반 스파이크와 같다.','일치',GRN],
 ['DGCM, ψ=1, α0≈1e-7','문헌의 권장 설정 그대로. staggered grid와 2Δt 적분도 권고와 같다.','일치',GRN],
 ['N 수렴 안 됨','Simpson·Bergant: DVCM은 수렴하지 않아 격자 수를 제한해야 한다. Liou는 DGCM이 파속 기준으로 수렴한다고 보고.','일치',GRN],
 ['α0 의존','문헌도 α0는 선택 변수. 우리는 408 m(1e-7)와 245 m(1e-5)로 크게 갈렸다.','확인필요',YEL]]);
cmp('우리 선택과 문헌 (3): 빠진 것',[
 ['마찰 모델','문헌: 준정상 마찰은 감쇠와 공동 주기 예측이 부정확. Brunone 등 비정상 마찰이 표준 보강. 우리는 준정상만.','미구현',RED],
 ['다중 파이프 시간 간격','Pérez: 모든 파이프에 공통 Δt를 쓰면 이벤트 수가 파이프 수와 무관. 짧은 관은 Karney 음해법.','미구현',RED],
 ['열·상변화','Barten: 고온·고과냉각 사례는 응축 속도가 첫 첨두를 좌우. 등온 DGCM으로는 불가.','범위밖',MUT],
 ['FSI·점탄성','Carlsson, Tawfik: 관 거동과 FSI가 파형에 영향.','범위밖',MUT]]);

// 7 benchmark chart
s=slide('실험 기준과 비교: 고전 부분은 맞고 공동 첨두는 낮다','Bergant·Tijsseling 2001의 장치(L=37.2 m, D=22 mm, a=1319 m/s, V0=0.3 m/s, 탱크 22 m, 폐쇄 0.009 s, N=32)를 우리 코드로 재현. 마찰계수 0.0245는 2차 요약에서 가져온 값이라 원문 확인 필요. 측정 곡선은 이미지라 최대값만 비교.');
s.addChart(pres.charts.BAR,[{name:'밸브 최대 수두 (m)',labels:['고전(문헌)','고전(우리)','DVCM(우리 ψ=1)','DGCM(우리 α0=1e-7)','DVCM(우리 ψ=0.5)','측정','DVCM(문헌)'],values:[62.3,62.1,68.5,70.5,86.9,95.6,102.7]}],
 {x:0.5,y:1.2,w:5.9,h:3.9,barDir:'bar',chartColors:[MID],showTitle:false,showLegend:false,showValue:true,dataLabelPosition:'outEnd',dataLabelFormatCode:'0.0',dataLabelFontFace:F,dataLabelFontSize:11,dataLabelColor:TX,catAxisLabelFontFace:F,catAxisLabelFontSize:11,catAxisLabelColor:TX,valAxisLabelFontFace:F,valAxisLabelFontSize:10,valAxisLabelColor:MUT,valGridLine:{color:'D9E2E4',size:0.5},catGridLine:{style:'none'},catAxisOrientation:'maxMin',valAxisMinVal:0,valAxisMaxVal:120});
s.addText([
 {text:'고전 수격(공동 없음)',options:{bold:true,color:DK,breakLine:true}},
 {text:'우리 62.1 m, 문헌 62.3 m로 일치.',options:{breakLine:true}},
 {text:' ',options:{breakLine:true}},
 {text:'공동 후 최대 수두',options:{bold:true,color:DK,breakLine:true}},
 {text:'측정 95.6 m 대비 우리는 69~87 m. 약 10~30% 낮다. 문헌 DVCM(102.7 m)과도 차이가 있다.',options:{breakLine:true}},
 {text:' ',options:{breakLine:true}},
 {text:'가능한 원인: 밸브단 경계 처리, 마찰계수, 장치 경사. 아직 분리하지 못했다.',options:{color:MUT}}],
 {x:6.6,y:1.3,w:2.95,h:3.7,fontFace:F,fontSize:13,color:TX,valign:'top',margin:0,isTextBox:true});

// 8 N sensitivity
s=slide('같은 벤치마크에서는 격자 수에 둔감하다','N=8~128, DGCM ψ=1, α0=1e-7. 1000 m 시스템에서는 비수렴이었지만 이 짧은 장치에서는 70~74 m로 안정.');
s.addChart(pres.charts.LINE,[{name:'최대 수두 (m)',labels:['8','16','32','64','128'],values:[69.8,74.4,70.5,71.9,72.2]}],
 {x:0.5,y:1.2,w:5.6,h:3.9,chartColors:[MID],lineSize:3,lineDataSymbolSize:8,showTitle:false,showLegend:false,showValue:true,dataLabelPosition:'t',dataLabelFormatCode:'0.0',dataLabelFontFace:F,dataLabelFontSize:11,dataLabelColor:TX,catAxisLabelFontFace:F,catAxisLabelFontSize:11,catAxisLabelColor:TX,valAxisLabelFontFace:F,valAxisLabelFontSize:10,valAxisLabelColor:MUT,valGridLine:{color:'D9E2E4',size:0.5},catGridLine:{style:'none'},valAxisMinVal:50,valAxisMaxVal:90,showCatAxisTitle:true,catAxisTitle:'격자 수 N',catAxisTitleFontFace:F,catAxisTitleFontSize:11,catAxisTitleColor:MUT});
s.addText([
 {text:'1000 m 사례: 비수렴',options:{bold:true,color:DK,breakLine:true}},
 {text:'공동이 8~37개 노드로 퍼져 다중 공동 붕괴가 일어난다.',options:{breakLine:true}},
 {text:' ',options:{breakLine:true}},
 {text:'37 m 사례: 수렴에 가깝다',options:{bold:true,color:DK,breakLine:true}},
 {text:'공동이 밸브단에 모인다. 문헌의 "단일 공동은 DVCM이 잘 맞는다"와 일치한다.',options:{breakLine:true}},
 {text:' ',options:{breakLine:true}},
 {text:'비수렴은 시스템의 공동 양상에 달린 문제로 보인다.',options:{color:MUT}}],
 {x:6.3,y:1.3,w:3.25,h:3.7,fontFace:F,fontSize:13,color:TX,valign:'top',margin:0,isTextBox:true});

// 9 new knowledge
s=slide('자료에서 새로 얻은 것: 설계에 반영할 만한 4가지');
const nk=[
 ['공통 Δt','모든 파이프가 한 Δt를 쓰면 이벤트 수가 파이프 수와 무관하다 (Pérez). 네트워크 확장 시 필수.'],
 ['짧은 관 처리','Cr=1을 못 맞추는 짧은 관은 Karney 음해법 또는 길이·파속 조정 (Pérez, Pal).'],
 ['비정상 마찰','Brunone/Vítkovský 형식이 공동 주기 예측에 도움 (Bergant). 우리 구조에 직접 넣을 수 있다.'],
 ['공동 후 감쇠','Mambretti: 공동 후 첨두 과대는 추가 감쇠 계수로 보정. 우리 α0 보정과 같은 성격.']];
nk.forEach((it,i)=>{ const x=0.5+(i%2)*4.6, y=1.3+Math.floor(i/2)*1.95;
  s.addShape(pres.ShapeType.roundRect,{x,y,w:4.4,h:1.8,fill:{color:LT},line:{color:LT,width:0},rectRadius:0.1});
  s.addShape(pres.ShapeType.ellipse,{x:x+0.2,y:y+0.2,w:0.5,h:0.5,fill:{color:DK},line:{color:DK,width:0}});
  s.addText(String(i+1),{x:x+0.2,y:y+0.2,w:0.5,h:0.5,fontFace:F,fontSize:16,bold:true,color:'FFFFFF',align:'center',valign:'middle',margin:0,isTextBox:true});
  s.addText(it[0],{x:x+0.85,y:y+0.2,w:3.4,h:0.5,fontFace:F,fontSize:16,bold:true,color:DK,valign:'middle',margin:0,isTextBox:true});
  s.addText(it[1],{x:x+0.2,y:y+0.85,w:4.0,h:0.9,fontFace:F,fontSize:13,color:TX,valign:'top',margin:0,isTextBox:true}); });

// 10 verdict
s=slide('판정 요약');
const vr=[
 [{text:'영역',options:{bold:true,color:'FFFFFF',fill:{color:DK}}},{text:'판정',options:{bold:true,color:'FFFFFF',fill:{color:DK}}},{text:'근거',options:{bold:true,color:'FFFFFF',fill:{color:DK}}}],
 ['MOC 구조와 Modelica 구현',{text:'타당',options:{bold:true,color:GRN}},'Pérez·Dormido와 동일 구조, Joukowsky 일치'],
 ['delay() 기각',{text:'타당',options:{bold:true,color:GRN}},'Sjölund가 같은 한계를 보고'],
 ['DGCM·staggered·ψ=1',{text:'타당',options:{bold:true,color:GRN}},'Bergant 리뷰의 권고와 같음'],
 ['수렴 문제 해석',{text:'타당',options:{bold:true,color:GRN}},'DVCM 비수렴은 문헌에 알려진 성질'],
 ['공동 첨두의 정량 정확도',{text:'미확정',options:{bold:true,color:YEL}},'측정 대비 10~30% 낮음'],
 ['α0·ψ 기본값',{text:'미확정',options:{bold:true,color:YEL}},'α0에 따라 결과가 크게 달라짐'],
 ['비정상 마찰·다중 파이프',{text:'미구현',options:{bold:true,color:RED}},'문헌상 실용에 필요']];
s.addTable(vr,{x:0.5,y:1.25,w:9,colW:[3.2,1.3,4.5],fontFace:F,fontSize:13,color:TX,border:{type:'solid',color:'C9D6D8',pt:0.75},rowH:0.46,valign:'middle'});

// 11 next
s=slide('다음 단계 제안');
const nx=[
 ['1','벤치마크 원인 분리','밸브단 경계, 마찰계수, 경사를 하나씩 바꿔 측정 95.6 m과의 차이를 설명한다. Bergant 원문에서 마찰계수와 곡선 수치를 확인한다.'],
 ['2','비정상 마찰 추가','Brunone/Vítkovský를 staggered 격자에 넣고 공동 주기와 후반 감쇠를 비교한다.'],
 ['3','α0 보정 기준 확립','같은 장치의 측정으로 α0를 정하고 1000 m 사례에 적용 가능한지 본다.'],
 ['4','컴포넌트화','Modelica.Fluid 커넥터와 공통 Δt 구조로 다중 파이프를 구성한다.']];
nx.forEach((it,i)=>{ const y=1.25+i*1.0;
  s.addShape(pres.ShapeType.ellipse,{x:0.55,y:y+0.15,w:0.6,h:0.6,fill:{color:AC},line:{color:AC,width:0}});
  s.addText(it[0],{x:0.55,y:y+0.15,w:0.6,h:0.6,fontFace:F,fontSize:18,bold:true,color:DK,align:'center',valign:'middle',margin:0,isTextBox:true});
  s.addText(it[1],{x:1.4,y,w:2.5,h:0.9,fontFace:F,fontSize:15,bold:true,color:DK,valign:'middle',margin:0,isTextBox:true});
  s.addText(it[2],{x:3.9,y,w:5.6,h:0.9,fontFace:F,fontSize:13,color:TX,valign:'middle',margin:0,isTextBox:true}); });

// 12 limits
s=slide('검토의 한계');
s.addText([
 {text:'Parmakian 책은 스캔본이라 텍스트를 읽지 못했다.',options:{bullet:true,breakLine:true}},
 {text:'Bratland, Sharp, KSB, Flowmaster 등 대형 자료는 목차와 키워드 위주로 확인했다.',options:{bullet:true,breakLine:true}},
 {text:'논문의 측정 곡선은 이미지여서 최대값만 비교했다.',options:{bullet:true,breakLine:true}},
 {text:'벤치마크의 마찰계수 0.0245는 2차 요약에서 가져와 원문 확인이 필요하다.',options:{bullet:true,breakLine:true}},
 {text:'지난 대화에서 받은 Drive 폴더 ID는 접근되지 않아 "MOC" 폴더를 읽었고, 이번 로컬 폴더가 그 자료를 포함한다.',options:{bullet:true}}],
 {x:0.6,y:1.3,w:8.8,h:3.6,fontFace:F,fontSize:15,color:TX,valign:'top',paraSpaceAfter:10,margin:0,isTextBox:true});

pres.writeFile({fileName:'MOC_review_vs_literature.pptx'}).then(()=>console.log('ok'));
