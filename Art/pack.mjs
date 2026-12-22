// Offline sprite packing for the three 2-column Gemini contact sheets and approved PULSE turn-around.
import {execFileSync} from 'node:child_process'
import {join} from 'node:path'
const root=process.argv[2]||'../CampaignArt'
function im(...args){return execFileSync('convert',args,{maxBuffer:8000000})}
for (const [sheet,names,size] of [['atlasA',['trace','arc','vector','probe'],512],
 ['atlasB',['feint','mirror','adapt','forecast'],512],['atlasC',['ascend','anomaly'],704]]) {
 for (let i=0;i<names.length;i++){
  const crop=size+'x'+size+'+'+size*(i%2)+'+'+size*Math.floor(i/2)
  const raw=im(join(root,sheet+'.webp'),'-crop',crop,'+repage','-depth','8','rgba:-')
  for(let j=0;j<raw.length;j+=4){
   let [r,g,b]=raw.subarray(j,j+3)
   const coverage=Math.max(0,Math.min(1,(Math.min(r,b)-g-54)/160))
   raw[j+3]=Math.round(255*(1-coverage))
   if(coverage>0) {
    raw[j]=Math.max(0,r-coverage*195)
    raw[j+2]=Math.max(0,b-coverage*195)
   }
  }
  execFileSync('convert',['-size',size+'x'+size,'-depth','8','rgba:-','-trim','+repage','-resize','480x480','-gravity','center','-background','none','-extent','500x500','-strip','App/Media/'+names[i]+'-normal.png'],{input:raw})
 }
}
// A fixed matte keeps the feet and antenna registered across the four PULSE emotions.
const src=join(root,'../PULSE-Concept-v2.webp')
const clip='M79,241 L79,213 Q80,166 122,166 L142,166 L135,151 C115,153 116,127 132,127 C144,125 149,139 141,147 L151,166 L374,166 Q415,166 415,211 L415,241 Q441,242 441,271 L441,336 Q441,358 415,360 L415,377 Q415,419 382,419 L313,419 L313,440 L355,440 L382,458 L382,468 L110,468 L110,458 L138,440 L181,440 L181,419 L115,419 Q79,419 79,378 L79,359 Q53,359 53,337 L53,264 Q53,242 79,241Z'
im('-size','450x490','xc:black','-fill','white','-draw',"path '"+clip+"'",'-alpha','off','.build/matte.png')
im(src,'-crop','450x490+0+0','+repage','.build/matte.png','-alpha','off','-compose','CopyOpacity','-composite','-crop','396x345+49+125','+repage','.build/base.png')
for(const [i,face] of ['normal','blink','happy','oops'].entries()){
 let args=['.build/base.png']
 if(i){
  im(src,'-crop','162x114+'+[0,414,707,996][i]+'+606','+repage','-resize','186x134!','-alpha','set','-channel','A','-virtual-pixel','transparent','-blur','0x5','+channel','.build/expression.png')
  args.push('.build/expression.png','-geometry','+87+104','-composite')
 }
 im(...args,'-resize','540x396!','-strip','App/Media/pulse-'+face+'.png')
}
