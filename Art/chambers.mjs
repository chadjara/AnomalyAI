// Run after render.mjs. Preserve the rail endpoints and perspective while replacing
// the room architecture and the emblem on the play surface.
import {readFileSync,writeFileSync} from 'node:fs'
import {execFileSync} from 'node:child_process'
const template=readFileSync('.build/art/court.svg','utf8')
const colors=['e2efff','66ffac','529fff','63ebff','10e1ff','b680ff','bceaff','ffab3d','ff4e58','ffdc88','ff612d']
const line=(d,c,w=1)=>`<path d="${d}" stroke="${c}" stroke-width="${w}" fill="none"/>`
const repeat=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('')
for(let n=2;n<=11;n++){
 const c='#'+colors[n-1]
 const rays=repeat(n+3,i=>`<g transform="rotate(${i*360/(n+3)} 195 82)">${line('M195 14v-94',c,1.3)}${line('M198 8v-78','#95b9d2',.5)}</g>`)
 const spires=repeat(7,i=>{
  let x=i*14+1,y=120-(i*37+n*21)%84
  return `<path d="M${x} 145V${y}l6 -8h5v130" fill="#111621" stroke="#43505c" stroke-width=".7"/>`+line('M'+(x+5)+' '+y+'v'+(132-y),c,i%3===0?2:.6)
 })
 let wing=n===2?repeat(21,i=>line('M0 '+(5+i*6)+'h93',c,.55)):
 n<5? repeat(9,i=>line('M'+i*10+' 0L0 '+(18+i*14)+'H85Z',c,.7)):
 n<7?repeat(6,i=>line('M0 '+i*26+'h39l27 27v80',c,2)+line('M0 '+(i*26+5)+'h34l27 27v80','#646970',3)):
 n<9?spires:n===9?repeat(12,i=>line('M'+8*i+' 0v'+i*6+'l-22 22v32l24 24',c,1)):
 n===10?repeat(7,i=>line('M'+i*12+' 0q-2 80 76 120',c,i%3?1:4)):repeat(34,i=>line('M'+i%6*9+' '+i*4+'h'+(9+(i*43)%45),i%4?c:'#56e5ff',i%5))
 let both=wing+`<g transform="translate(390) scale(-1 1)">${wing}</g>`
 const crown=repeat(n>6?4:2,i=>`<circle cx="195" cy="82" r="${79+8*i}" fill="none" stroke="${c}" stroke-width="${i===1?2:.6}" stroke-dasharray="${n*7} ${n+1}"/>`)
 let emblem=repeat(n+1,i=>`<g transform="rotate(${360*i/(n+1)} 195 334)">${line('M195 300l10 19 -10 12 -10 -12Z',c,1.5)}</g>`)
 const room=`<rect width="390" height="150" fill="#070b14"/><g opacity=".52">${both}${n>2?crown:''}${n>=7?rays:''}</g><ellipse cx="195" cy="92" rx="123" ry="82" fill="url(#haze)"/>`
 let body=template.replace(/>01<\/text>/g,'>'+String(n).padStart(2,'0')+'</text>').replace('M172 334h13l6-12 7 25 6-13h14','M195 334').replace('<rect x="76" y="134"',room+'<rect x="76" y="134"')
 .replace('#fafcff',c).replaceAll('#fafcff',c).replaceAll('#ffffff/0.85',c+'/0.85')
 .replaceAll('#41474f',n>7?'#373a46':'#303b46')
 .replace('</svg>',`<g opacity=".24">${emblem}</g><rect width="390" height="700" fill="${c}" opacity=".045"/></svg>`)
 .replaceAll('#eaf3ff',c).replaceAll('#d6e5fb',c).replaceAll('#dce8ff',c)
 writeFileSync('.build/art/room.svg',body)
 execFileSync('inkscape',['.build/art/room.svg','-w','936','-o','.build/art/room.png'],{stdio:'ignore'})
 execFileSync('convert',['.build/art/room.png','-quality','92','App/Media/court'+n+'.jpg'])
}
