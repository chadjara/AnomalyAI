// Compose 16-bar loops with a shared descending motif. No sample packs.
import {execFileSync} from 'node:child_process'
const rate=44100, tau=Math.PI*2
const wave=(f,t)=>Math.sin(tau*f*t)
for(let stage=1;stage<=5;stage++){
 const beat=60/(84+stage*6), n=Math.round(beat*64*rate), data=Buffer.alloc(2*n)
 const phrase=[0,7,12,15,14,7,5,3,0,12,7,17,15,10,7,5]
 for(let i=0;i<n;i++){
  const t=i/rate,b=t/beat,k=Math.floor(b*2),u=(b*2-k)*beat/2,step=(k>>3)%8
  const base=55*2**([0,0,-4,-4,3,3,-2,-2][step]/12), f=base*4*2**(phrase[k%16]/12)
  const envelope=Math.min(1,u*110)*Math.exp(-u*14)
  let sound=(wave(f,u)+.19*wave(3*f,u))*envelope*(k%2?.13:.22)
  sound+=wave(base,t)*Math.sin(Math.PI*(b%4)/4)*.22
  if(stage>=2) sound+=wave(60, b%1)*Math.exp(-8*(b%1))*.24
  if(stage>=3) sound+=(wave(base*3,t)+wave(base*3.02,t))*.085*Math.sin(Math.PI*(b%4)/4)
  if(stage>=4) sound+=.09*wave(f*1.5,u)*envelope+.1*wave(base/2,t)*Math.sin(Math.PI*(b%4)/4)
  if(stage===5) sound*=k%7===0?Math.sign(wave(33,t))*.64:1
  data.writeInt16LE(Math.round(25400*sound*Math.min(1,t*4,(n-i)/rate*4)),i*2)
 }
 execFileSync('ffmpeg',['-loglevel','error','-y','-f','s16le','-ar','44100','-ac','1','-i','pipe:0','-b:a','88k','App/Media/score'+stage+'.m4a'],{input:data})
}
