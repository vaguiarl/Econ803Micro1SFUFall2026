import path from 'node:path';
import {fileURLToPath} from 'node:url';
const DIR=path.dirname(fileURLToPath(import.meta.url));
const INK='#17384D', TEAL='#007F7C', MUTED='#53626B';

export async function addSlides({presentation,input}){
  function text(s,value,x,y,w,h,size='23pt',color=INK,bold=false,font='Aptos'){
    const box=s.shapes.add({geometry:'textbox',position:{left:x,top:y,width:w,height:h},fill:'none',line:{fill:'none',width:0}});
    box.text=value;box.text.style={fontFamily:font,fontSize:size,color,bold};
    return box;
  }
  function formula(s,key,top,height,width=1110,left=82){
    s.images.add({path:path.join(DIR,'formulas',key+'.svg'),position:{left,top,width,height},fit:'contain'});
  }
  const ids=[];
  for(const d of input.slides){
    const s=presentation.slides.add({width:1280,height:720});s.background.fill='#FFFFFF';
    text(s,d.title,72,50,1136,88,'32pt',INK,true);
    const number=presentation.slides.items.length;
    text(s,String(number),1166,674,52,25,'12pt',MUTED);
    s.speakerNotes.text=d.notes??'';
    if(d.kind==='screen'){
      s.images.add({path:path.join(DIR,'lean_screens',d.image),alt:d.caption,position:{left:72,top:148,width:1136,height:450},fit:'contain'});
    }else if(d.kind==='chart'){
      formula(s,d.formula,148,75,1090,85);
      const q=[0.5,1,1.5,2,2.5,3];
      s.charts.add('scatter',{position:{left:80,top:270,width:790,height:350},series:[
        {name:'Support at date 0',xValues:q,values:q.map(x=>x-2),line:{fill:'#A8B7C2',width:2},marker:{symbol:'none'}},
        {name:'Support at date 1',xValues:q,values:q.map(x=>2*x-3),line:{fill:'#B38263',width:2},marker:{symbol:'none'}},
        {name:'Utility envelope',xValues:q,values:q.map(x=>Math.min(x-2,2*x-3)),line:{fill:TEAL,width:4},marker:{symbol:'circle',size:4,fill:TEAL}},
      ],scatterOptions:{style:'line'},hasLegend:true,legend:{position:'bottom',overlay:false,textStyle:{fontSize:15}},xAxis:{title:'q, with the second good fixed at 1',textStyle:{fontSize:15},minimumScale:0,maximumScale:3},yAxis:{title:'Utility / affine support',textStyle:{fontSize:15},majorGridlines:{fill:'#E7ECEE',width:1}},chartFill:'#FFFFFF',plotAreaFill:'#FFFFFF'});
      text(s,'The utility is the\nminimum of the\naffine supports.',905,298,295,140,'23pt',INK);
      text(s,'u(q, 1) = min\n{q − 2, 2q − 3}',905,480,295,112,'20pt',TEAL);
    }else if(d.kind==='table'){
      const widths=d.values[0].length===6?[92,220,233,233,173,173]:[360,382,382];
      const table=s.tables.add({rows:d.values.length,columns:d.values[0].length,left:78,top:190,width:1124,height:218,values:d.values,columnWidths:widths});
      table.borders.assign({fill:'#DDE5E8',width:1});
      for(let r=0;r<d.values.length;r++)for(let c=0;c<d.values[0].length;c++){
        const cell=table.getCell(r,c);cell.fill=r===0?'#EEF4F3':'#FFFFFF';cell.text.style={fontFamily:'Aptos',fontSize:'19pt',color:INK,bold:r===0};
      }
      let y=450;for(const v of d.items){text(s,v,84,y,1115,65,'22pt');y+=67;}
    }else if(d.kind==='prompt'){
      text(s,d.text,86,175,1100,445,'22pt',INK,false,'Aptos');
    }else{
      if(d.code){text(s,d.code,84,175,1120,d.title==='Reusing our Afriat theorem'?325:255,'18pt',INK,false,'Consolas');}
      if(d.formula)formula(s,d.formula,d.formulaTop??200,d.formulaHeight??120);
      if(d.secondFormula)formula(s,d.secondFormula,d.secondFormulaTop??370,d.secondFormulaHeight??120);
      if(d.items){
        let top=d.itemsTop??(d.code?465:175);
        const step=d.code?84:(d.formula&&top<300?75:85);
        for(const line of d.items){text(s,line,84,top,1110,step-7,'23pt');top+=step;}
      }
    }
    if(d.caption)text(s,d.caption,84,622,1104,47,'17pt',TEAL);
    ids.push(s.id);
  }
  return {count:presentation.slides.items.length,added:ids};
}
