import {readClassroom, renderClassroomSlide} from './classroom_layout.mjs';

export async function addSlides({presentation,input}) {
  const {slides,panels}=await readClassroom();
  const ids=[];
  for(const spec of input.slides){
    const i=slides.findIndex(s=>s.title===spec.title);
    if(i<0)throw new Error('Unknown course slide: '+spec.title);
    const slide=presentation.slides.add({width:1280,height:720});
    renderClassroomSlide(slide,i+2,spec,panels[i+2]);
    ids.push(slide.id);
  }
  return {count:presentation.slides.items.length,added:ids};
}
