// Offline 16-bit mono effects, with attack and release to avoid clicks.
import {writeFileSync} from 'node:fs'
const rate = 44100
function tone(name, notes, seconds) {
 const n = Math.floor(rate*seconds)
 const buf = Buffer.alloc(44 + n*notes.length*2)
 buf.write('RIFF')
 buf.writeUInt32LE(buf.length-8,4)
 buf.write('WAVEfmt ',8)
 for(const [offset,value] of [[16,16],[24,rate],[28,2*rate],[40,buf.length-44]]) buf.writeUInt32LE(value,offset)
 for(const [offset,value] of [[20,1],[22,1],[32,2],[34,16]]) buf.writeUInt16LE(value,offset)
 buf.write('data',36)
 notes.forEach((freq,i)=>{
   for(let j=0;j<n;j++){
     const phase=2*Math.PI*freq*j/rate
     const env=Math.min(1,j/100,(n-1-j)/240)*Math.exp(-2*j/n)
     const wave=Math.sin(phase)+.18*Math.sin(phase*3)+.1*Math.sign(Math.sin(phase))
     buf.writeInt16LE(Math.round(13500*wave*env),44+2*(i*n+j))
   }
 })
 writeFileSync('App/Media/'+name+'.wav',buf)
}
tone('start',[392,523,784],.064)
tone('rail',[920],.046)
tone('return',[430,660],.044)
tone('reply',[252,334],.048)
tone('up',[660,988],.105)
tone('down',[330,196],.105)
tone('win',[523,659,784,1047,1319],.135)
tone('loss',[392,370,294,220],.16)
for(let n=1;n<=11;n++){
 const root = 220 * 2**((n*5%12)/12)
 tone('signal'+n,n===11?[110,660,73,294,110,123]:[root,root*1.5,root*(n%2?2:1.2),root*(n<5?1:0.5)],.055+n*.008)
}
tone('alarm',[130,208,130,208],.09)
