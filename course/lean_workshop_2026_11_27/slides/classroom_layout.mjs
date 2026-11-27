import path from 'node:path';
import fs from 'node:fs/promises';
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';

const DIR = path.dirname(fileURLToPath(import.meta.url));
const ink = '#152F33', teal = '#006B61', coral = '#AD4732', paper = '#F7F3E9';
const white = '#FFFFFF', muted = '#476468', rule = '#BBCAC5', pale = '#E2F0EA';
const none = {fill:'none',width:0};
const section = n => n <= 7 ? 'Learning Lean' : n <= 17 ? 'Revealed preference' :
  n <= 26 ? 'The collective household' : n <= 31 ? 'Matching' : 'Research appendix';

export async function readClassroom() {
  const read = async name => JSON.parse(await fs.readFile(path.join(DIR,name),'utf8'));
  const [slides,...parts] = await Promise.all(['content_research.json','classroom_lean.json','classroom_household.json','classroom_research.json'].map(read));
  return {slides,panels:Object.assign({},...parts)};
}

function block(s,x,y,w,h,fill) {
  return s.shapes.add({geometry:'rect',position:{left:x,top:y,width:w,height:h},fill,line:none});
}
function label(s,value,x,y,w,h,px=25,opts={}) {
  const el=s.shapes.add({geometry:'textbox',position:{left:x,top:y,width:w,height:h},fill:'none',line:none});
  el.text=value;
  el.text.style={typeface:opts.face || 'Arial',fontSize:px+'px',color:opts.color || ink,bold:!!opts.bold,
    alignment:opts.align || 'left',verticalAlignment:'top',insets:{left:0,right:0,top:0,bottom:0},wrap:opts.wrap || 'square'};
  return el;
}
function weightedLength(str) {
  let width=0;
  for(const c of str) width+= ' ilI.,:!|’'.includes(c)?0.27:'fjtr()[]'.includes(c)?0.37:'mwMW@%→⇔'.includes(c)?0.87:/[A-Z0-9]/.test(c)?0.64:0.55;
  return width;
}
function wrapText(text,width,px) {
  return text.split('\n').flatMap(para=>{
    const lines=[''];
    for(const word of para.split(' ')){
      const last=lines.length-1;
      const next=lines[last] ? lines[last]+' '+word : word;
      if(lines[last] && weightedLength(next)*px>width*.94)lines.push(word);
      else lines[last]=next;
    }
    return lines;
  });
}
function paragraphs(s,items,x,y,w,h,{size=25,min=21,color=ink,markers=false,gap=16}={}) {
  if(!items?.length)return;
  let f=size, wrapped;
  const offset=markers?22:0;
  const height=lines=>lines.reduce((a,b)=>a+b.length*f*1.22,0)+(lines.length-1)*gap;
  for(;;){
    wrapped=items.map(t=>wrapText(t,w-offset,f));
    if(height(wrapped)<=h||f<=min)break;
    f--;
  }
  let pos=y;
  for(const lines of wrapped){
    const ht=lines.length*f*1.22;
    if(markers)block(s,x,pos+f*.51,10,3,teal);
    label(s,lines.join('\n'),x+offset,pos,w-offset,ht+5,f,{color,wrap:'none'});
    pos+=ht+gap;
  }
}
function imageFile(s,subdir,name,x,y,w,h,alt){
  const filename=path.join(DIR,subdir,name);
  if(name.endsWith('.svg')){
    const svg=readFileSync(filename,'utf8');
    const view=svg.match(/viewBox=["']0\s+0\s+([\d.]+)\s+([\d.]+)["']/);
    if(view){
      const iw=Number(view[1]),ih=Number(view[2]);
      const scale=Math.min(w/iw,h/ih,subdir==='formulas'?3.65:Infinity);
      const width=iw*scale,height=ih*scale;
      x+=(w-width)/2;y+=(h-height)/2;w=width;h=height;
    }
  }
  const displayFile=name.endsWith('.svg')?path.join(DIR,'display_images',name.replace(/\.svg$/,'.png')):filename;
  s.images.add({blob:new Uint8Array(readFileSync(displayFile)),contentType:'image/png',
    position:{left:x,top:y,width:w,height:h},fit:'contain',alt:alt||name});
}
function table(s,values,x,y,w,h,options={}){
  const cols=values[0].length, rel=options.weights || Array(cols).fill(1);
  const sum=rel.reduce((a,b)=>a+b,0);
  const t=s.tables.add({rows:values.length,columns:cols,left:x,top:y,width:w,height:h,
    values,columnWidths:rel.map(n=>w*n/sum)});
  t.borders.assign({fill:'#C3D4CF',width:0.9});
  for(let r=0;r<values.length;r++)for(let c=0;c<cols;c++){
    const cell=t.getCell(r,c);cell.fill=r===0?teal:(r%2?white:'#F0F5F1');
    cell.text.style={typeface:'Arial',fontSize:(options.size||23)+'px',bold:r===0,color:r===0?white:ink,verticalAlignment:'middle'};
  }
}
function panelHeading(s,p,x,y,w,px=28){
  const lines=wrapText(p.heading,w,px);
  label(s,lines.join('\n'),x,y,w,lines.length*px*1.23+4,px,{face:'Georgia',color:teal,bold:true,wrap:'none'});
  return y+lines.length*px*1.23+15;
}
function annotation(s,p,x,y,w,h,opt={}){
  let top=panelHeading(s,p,x,y,w,opt.headingSize||28);
  paragraphs(s,p.lines,x,top,w,h-(top-y),{size:opt.size||24,min:20,gap:10});
}
function clearSlide(s){
  s.shapes.deleteAll();
  for(const set of [s.images,s.tables,s.charts])for(const el of set.items.slice())set.deleteById(el.id);
}
function header(s,n,d){
  s.background.fill=paper;
  label(s,section(n),52,27,700,24,17,{bold:true,color:teal});
  label(s,String(n).padStart(2,'0')+' / 52',1060,27,167,24,17,{align:'right',color:muted});
  block(s,52,57,1176,1.5,rule);
  const title=d.title.replace('Optional research: variation in bargaining weights','How much can bargaining weights vary?');
  const size=title.length>50?40:46;
  label(s,title,51,72,1180,64,size,{face:'Georgia',bold:true});
}
function footer(s,caption){
  if(!caption)return;
  block(s,52,647,1176,1,rule);
  label(s,caption,52,658,1176,54,19,{color:muted});
}
function cover(s){
  s.background.fill=ink;
  block(s,753,0,527,720,paper);
  label(s,'ECON 803   /   Graduate microeconomics',52,52,677,34,21,{bold:true,color:'#9CD9C3'});
  label(s,'Lean and the\ncollective\nhousehold',49,143,690,289,79,{face:'Georgia',color:white,bold:true});
  label(s,'Can one split of market prices explain the choices of both household members?',54,468,642,110,32,{color:white});
  label(s,'Victor Aguiar   ·   November 27, 2026',55,646,665,35,21,{color:'#B7D6D1'});
  label(s,'One hour of shared heat',803,163,430,100,39,{face:'Georgia',bold:true});
  label(s,'Market price',806,270,412,32,22,{color:muted});
  label(s,'$5',802,300,424,98,71,{bold:true});
  block(s,807,414,244,30,teal);block(s,1051,414,163,30,coral);
  label(s,'A pays $3',807,459,244,40,25,{bold:true,color:teal});
  label(s,'B pays $2',1049,459,177,40,25,{bold:true,color:coral});
  label(s,'Both enjoy the same hour.',806,533,411,73,27,{face:'Georgia'});
  s.speakerNotes.text='Open with the $5 heating bill. If both people enjoy the same hour, how would we tell whether the share each pays can explain their choices? The class will compute a candidate split, check its economic meaning and verify it in Lean. We finish with a matching market where application histories matter.';
}

const figures = {10:['afriat-budgets.svg','Budget lines at the two observed prices.'],22:['heat-envelope.svg','The member utility from heat bends at two hours for both members.'],25:['two-date-garp.svg','GARP fails in the nonpositive quadrant except at the origin.'],40:['open-endpoint.svg','Feasible bounds approach the excluded threshold from above.']};
const bodyEdits = {
  2:['Lean is a programming language and a proof assistant. You state a claim and give a proof.','The assumptions name the facts you may use. The goal is the claim you must derive.','Tactics build a proof. Lean’s kernel checks it. You decide whether its assumptions describe the economy.'],
  18:['A and B choose private consumption, c(A) and c(B), measured in dollars. Both enjoy the same number Q of heating hours.','With income M and price P per hour, their shared budget is c(A) + c(B) + PQ ≤ M.','An allocation is Pareto efficient if no affordable change benefits one member while protecting the other.'],
  19:['For an extra hour priced at $5, A values the heat at $3 and B at $2 at the chosen allocation.','Personal prices add up to the market price. Both people consume the same Q.','Assign each member the budget mᵢ = cᵢ + πᵢQ. Adding both budgets recovers household expenditure.'],
  21:['Each member faces prices (1, πᵢ) for the bundle (cᵢ, Q). Apply the individual Afriat inequalities to each member separately.','Use multipliers of one. From date 1 to date 2, private consumption stays fixed while shared heating rises by two hours.','Evaluate that change at both personal prices to bound the change in utility.'],
  22:['The Afriat envelope gives A utility c + min(3Q, Q + 4) and B utility c + min(2Q, Q + 2).','At an observed bundle the envelope equals observed utility. At any bundle, utility is at most that date’s support.','An extra hour at date 1 costs the household $5. A’s support values it at $3 and B’s at $2.'],
  23:['Compare any affordable alternative to the observed allocation. Both members experience the same change in heating, ΔQ.','Adding the support bounds gives Δu(A) + Δu(B) ≤ Δc(A) + Δc(B) + (π(A) + π(B))ΔQ.','The right side is the change in spending and is at most zero. A Pareto improvement would make the left side positive.'],
  25:['For each member and date, compute the cost of the alternative bundle minus the cost of the chosen bundle at that date’s prices.','A nonpositive gap means the alternative was affordable. A negative gap means it was strictly cheaper.','Two nonpositive gaps with at least one negative violate GARP. At the origin both comparisons permit a tie.'],
  26:['Enumerate positive personal prices in half units. For each candidate, compute B’s residual prices and evaluate both GARP conditions.','Save a passing split and its four signed gaps. Enter the two rational prices in LindahlSearchExercise.lean and run the submission check.','Does the witness you found determine a unique split?'],
  28:['With all nine pairs available, both A and B want X. X prefers B. C wants Z.','A continues to Y after X rejects A. Held offers become final when no applicant has another proposal to make.','Could A and X block? A would switch, but X prefers its current applicant.'],
  30:['Keep the final screens fixed. Compare a market that keeps A’s earlier application to X with one that erases it.','Which applicant loses an interview? Can B and X block on the final screen? Could they block if all pairs were available?'],
  32:['Collective Afriat and CARP characterize richer household models. Restricted bargaining weight tests also predate this exercise.','We study the smallest dispersion bound compatible with one dataset. Is that bound attained?','The explicit example has a checked proof. Its novelty in the literature remains under review.']
};
function screen(s,d,p,n){
  imageFile(s,'lean_screens',d.image,52,137,1176,378,d.caption);
  block(s,52,535,1176,2,rule);
  paragraphs(s,[d.caption],52,557,600,130,{size:26,min:24});
  let top=panelHeading(s,p,690,552,533,24);
  paragraphs(s,p.lines,690,top,533,708-top,{size:20,min:19,gap:2});
}
function codeSlide(s,d,p,items,n){
  const code=n===3?d.code.replace(' (cap : income ≤ limit)', '\n    (cap : income ≤ limit)'):d.code;
  const rows=code.split('\n').length, w=n===3?747:808,px=n===3?22:20;
  const codeH=rows*(px*1.32)+45;
  block(s,52,154,w,codeH,ink);
  label(s,code,72,170,w-34,codeH-22,px,{face:'Menlo',color:'#EAFBF2',wrap:'none'});
  if(items?.length)paragraphs(s,items,57,178+codeH,w-12,620-(178+codeH),{size:24,min:21,gap:14,markers:true});
  const x=w+91;
  annotation(s,p,x,169,1228-x,408,{size:23,headingSize:27});
  footer(s,d.caption);
}
function dataSlide(s,d,p,items,n){
  const top=146,h=d.values.length===3?167:205;
  const weights=d.values[0].length===6?(n===41?[.55,1.05,1.55,1.75,1.10,1.10]:[.65,1.66,1.34,1.15,.8,.8]):(n===27?[.9,1.18,1.65]:[1.27,1,1]);
  table(s,d.values,52,top,1176,h,{weights,size:24});
  const y=top+h+35,bt=d.caption?627:680;
  paragraphs(s,items,52,y,550,bt-y,{size:25,min:21,gap:16,markers:true});
  block(s,637,y,1.3,bt-y,rule);annotation(s,p,664,y-3,559,bt-y+4,{size:23,headingSize:26});
  footer(s,d.caption);
}
function chartSlide(s,d,p){
  imageFile(s,'formulas',d.formula+'.svg',61,140,1140,67,'Afriat utility is the pointwise minimum of the supports.');
  let q=[.5,1,1.5,2,2.5,3];
  s.charts.add('scatter',{position:{left:51,top:238,width:750,height:408},series:[
    {name:'Date 0 support',xValues:q,values:q.map(x=>x-2),line:{fill:coral,width:3},marker:{symbol:'none'}},
    {name:'Date 1 support',xValues:q,values:q.map(x=>2*x-3),line:{fill:'#526E9A',width:3},marker:{symbol:'none'}},
    {name:'Utility',xValues:q,values:q.map(x=>Math.min(x-2,2*x-3)),line:{fill:teal,width:4},marker:{symbol:'circle',size:5,fill:teal}}
  ],scatterOptions:{style:'line'},hasLegend:true,legend:{position:'bottom',overlay:false,textStyle:{fontSize:16}},xAxis:{minimumScale:.5,maximumScale:3,textStyle:{fontSize:16}},yAxis:{title:'Utility',majorGridlines:{fill:'#D9E5E1',width:1},textStyle:{fontSize:16}},chartFill:white,plotAreaFill:white});
  label(s,'Quantity of the first good, q. The second good is fixed at 1.',60,654,741,38,20,{color:muted});
  annotation(s,p,835,257,388,315,{size:22,headingSize:25});
  label(s,'u(q, 1) = min{q − 2, 2q − 3}',835,576,391,67,23,{bold:true,color:teal});
}
const blackboard={
  2:['For this purchase','7 ≤ 10     and     10 ≤ 12       ⇒       7 ≤ 12'],
  8:['The import used in class','import MathEconLib.RevealedPreference.Afriat'],
  14:['The finite data result','GARP    ⇔    Afriat inequalities are feasible    ⇔    a regular utility rationalizes the choices'],
  23:['In the worked example','Δu(A) + Δu(B)   ≤   change in household spending   ≤   0'],
  26:['Search over A’s prices','A pays (x, y).     B pays (5 − x, 7 − y).     Test both people with the same split.'],
  38:['At the proposed endpoint','Every R > 1 can pass for this dataset while R = 1 fails.'],
  52:['What spending alone reveals','Equal expenditure shares leave room for changes in relative welfare weights.']
};
function regular(s,d,p,n,items){
  const foot=d.caption?625:675;
  const band=blackboard[n],bottom=band?foot-105:foot;
  let y=153;
  if((d.formula||d.secondFormula)&&n!==10){
    const high=d.secondFormula?195:[37,42,43,45].includes(n)?139:102;
    block(s,52,y,1176,high,white);block(s,52,y,5,high,teal);
    const h=d.secondFormula?(high-23)/2:high-20;
    imageFile(s,'formulas',d.formula+'.svg',77,y+9,1124,h,d.formula);
    if(d.secondFormula)imageFile(s,'formulas',d.secondFormula+'.svg',77,y+13+h,1124,h,d.secondFormula);
    y+=high+24;
  }
  if(d.secondFormula&&!items.length){
    const top=panelHeading(s,p,57,y,1128,31);
    const space=(1150-52)/3;
    p.lines.forEach((line,i)=>{
      if(i)block(s,54+i*(space+17)-13,top+8,1.2,103,rule);
      const x=56+i*(space+17);paragraphs(s,[line],x,top+10,space-6,bottom-top-13,{size:25,min:23});
    });
    footer(s,d.caption);return;
  }
  const left=figures[n]?632:640,rx=left+80,rw=1228-rx;
  if(n===50)items=d.text.split('\n\n');
  let bodyY=y+7;
  if(n===10){
    block(s,52,y,left-7,92,white);block(s,52,y,5,92,teal);
    imageFile(s,'formulas',d.formula+'.svg',64,y+6,left-31,80,'The GARP price comparison at the final date.');
    bodyY+=110;
  }
  paragraphs(s,items,52,bodyY,left-6,bottom-bodyY-3,{size:26,min:21,gap:18,markers:items.length>1});
  block(s,rx-25,y+2,1.3,bottom-y-5,rule);
  if(figures[n]){
    const [name,alt]=figures[n],figureH=Math.min(254,(bottom-y)*.54);
    imageFile(s,'classroom_figures',name,rx,y,rw,figureH,alt);
    annotation(s,p,rx,y+figureH+11,rw,bottom-y-figureH-10,{headingSize:23,size:21});
  }else if(p.diagram){
    const values=[p.diagram.headers,...p.diagram.rows];
    let top=panelHeading(s,p,rx,y,rw,26);
    const h=values.length*(n===28?45:48);
    table(s,values,rx,top,rw,h,{size:n===28?20:19,weights:n===30?[1.6,1,1,1]:undefined});
    const lines=(n===28||n===30)?[p.lines.at(-1)]:p.lines.slice(-2);
    paragraphs(s,lines,rx,top+h+19,rw,bottom-top-h-18,{size:23,min:21,gap:8});
  }else{
    annotation(s,p,rx,y+3,rw,bottom-y-9,{size:25,headingSize:30});
  }
  if(band){
    block(s,52,bottom+11,1176,88,ink);
    label(s,band[0],71,bottom+22,1133,24,17,{bold:true,color:'#ACDAC9'});
    label(s,band[1],71,bottom+50,1134,42,n===14?24:26,{face:n===8?'Menlo':'Arial',color:white});
  }
  footer(s,d.caption);
}
export function renderClassroomSlide(s,n,d,p){
  clearSlide(s);
  if(n===1){cover(s);return;}
  header(s,n,d);
  const items=bodyEdits[n]||d.items||[];
  s.speakerNotes.text=[d.notes,bodyEdits[n]?'Original discussion:\n'+(d.items||[]).join('\n'):'',p.heading+'\n'+p.lines.join('\n')].filter(Boolean).join('\n\n');
  if(d.kind==='screen')return screen(s,d,p,n);
  if(d.kind==='table')return dataSlide(s,d,p,items,n);
  if(d.kind==='chart')return chartSlide(s,d,p);
  if(d.code)return codeSlide(s,d,p,items,n);
  regular(s,d,p,n,items);
}
