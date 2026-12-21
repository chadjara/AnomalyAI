// Original vector art for the PULSE playtest. Optional regeneration with Node + Inkscape.
import {execFileSync} from 'node:child_process'
import {writeFileSync, mkdirSync} from 'node:fs'
mkdirSync('.build/art',{recursive:true})
const repeat=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('')
function gradient(id,stops,mode='v'){
 const type=mode==='r'?'radialGradient':'linearGradient'
 return `<${type} id="${id}" ${mode==='v'?'x2="0" y2="100%"':''}>`+
 stops.split(' ').map((s,i,a)=>`<stop offset="${i/(a.length-1)}" stop-color="#${s.split('/')[0]}" stop-opacity="${s.split('/')[1]??1}"/>`).join('')+`</${type}>`
}
const defs=`<defs>
${gradient('plate','ffffff e7e9eb a1a6ab 717780')}
${gradient('bevel','575f69 25292f 090b0d 343a40')}
${gradient('chrome','545c67 e8ebee a9afb6 40464e 181c22','h')}
${gradient('glass','343942 191d23 080a0c','r')}
${gradient('haze','eaf3ff/0.55 bbcada/0.15 a7b9cf/0','r')}
${gradient('beam','ffffff/0.85 d6e5fb/0.21 c7ddff/0','r')}
${gradient('sky','080a0d 30353d 0d1015 050609')}
${gradient('surface','15181d 272c33 1b1f26 0c0f14')}
${gradient('edge','dce8ff/0.28 8899b6/0.06 8899b6/0','h')}
${gradient('orb','ffffff ffffff dce2e8 8c97a5','r')}
${gradient('shade','000000/0.9 000000/0.46 000000/0','r')}
<filter id="glow" x="-80%" y="-80%" width="260%" height="260%"><feGaussianBlur stdDeviation="2.4"/></filter>
</defs>`
function render(name,w,h,body,s=3,path='App/Media/'+name+'.png'){
 let file='.build/art/'+name+'.svg'
 writeFileSync(file,`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${defs}${body}</svg>`)
 execFileSync('inkscape',[file,...(['icon','court'].includes(name)?['--export-png-color-mode=RGB_8']:[]),'--export-width='+Math.round(w*s),'--export-filename='+path],{stdio:'inherit'})
}
const mirror=body=>body+`<g transform="translate(390) scale(-1 1)">${body}</g>`
const P=(d,fill='none',stroke='none',sw=1)=>`<path d="${d}" fill="${fill}" stroke="${stroke}" stroke-width="${sw}"/>`
const R=(x,y,w,h,r,f,stroke='none',sw=1)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${f}" stroke="${stroke}" stroke-width="${sw}"/>`
const E=(x,y,w,h,f)=>`<ellipse cx="${x}" cy="${y}" rx="${w}" ry="${h}" fill="${f}"/>`
const text=(x,y,sz,t,c='#fff')=>`<text x="${x}" y="${y}" text-anchor="middle" font-family="DejaVu Sans Mono" font-weight="bold" font-size="${sz}" letter-spacing="1" fill="${c}">${t}</text>`
const head=(face='normal')=>{
 const eye=face==='happy'?'M-8 3v-6h4v-4h8v4h4v6h-4v-5h-8v5Z':face==='blink'?'M-7 0h14v4h-14Z':'M-5 -9h10v3h2V6h-2v3H-5V6h-2V-6h2Z'
 const pixels=[61,103].map(x=>`<g transform="translate(${x} 63)">${P(eye,'#fff')}</g>`).join('')+
 P(face==='oops'?'M77 76h10v10H77Z':'M70 76h5v4h14v-4h5v5h-4v4H74v-4h-4Z','#fff')
 return `${P('M51 25L38 7','#000','#21242a',5)}${P('M51 25L38 7','none','#c9d0d7',2)}
 ${E(38,7,6,6,'#12151a')}${E(38,6,4.7,4.7,'url(#plate)')}${E(37,5,1.8,1.8,'white')}
 ${R(61,106,58,22,6,'url(#chrome)','#08090b',3)}
 ${repeat(4,i=>R(60,110+i*4,60,2,1,'#0b0d10'))}
 ${P('M29 131l9-9h104l9 9Z','url(#plate)','#0c0e10',2)}
 ${R(3,45,174,50,12,'url(#bevel)','#07090a',2)}
 ${[4,161].map(x=>R(x,48,15,43,6,'url(#plate)')+repeat(4,i=>R(x+3,57+i*7,9,3,1,'#1b2026'))).join('')}
 ${R(15,18,150,97,18,'url(#bevel)','#070809',3)}
 ${R(17,16,146,94,16,'url(#plate)','#404752',1.5)}
 ${P('M27 22Q29 19 37 19H143Q151 19 155 24','none','white',2)}
 ${R(24,24,116,78,14,'#92979c','#ebedef',1.5)}
 ${R(25,25,114,75,13,'url(#bevel)','#41454a',2)}
 ${R(31,31,102,63,12,'url(#glass)','#050608',3)}
 ${P('M34 52V43Q34 34 44 34H119L50 45Z','#ffffff16')}
 ${repeat(19,i=>R(33,36+i*3,98,0.65,0,'#ffffff14'))}
 <g filter="url(#glow)" opacity=".7">${pixels}</g>${pixels}
 ${repeat(7,i=>R(145,31+i*4,11,2.2,1,'#2c3136'))}
 ${[69,86].map(y=>E(150.5,y,7,7,'#363940')+E(150.5,y-1,5.5,5.5,'url(#plate)')+P('M148 '+(y+1)+'l5 -5','none','#404751',2)).join('')}
 ${R(145,97,11,3,1.5,'#202429')}${R(146,97.5,5,2,1,'#fff')}
 ${R(65,102,34,5,2,'#383c42')}${repeat(5,i=>R(70+i*5,103,2,3,1,'#a8adb2'))}`
}
for(const f of ['normal','blink','happy','oops'])render('pulse-'+f,180,132,head(f))
render('icon',256,256,R(0,0,256,256,0,'url(#sky)')+E(128,130,155,155,'url(#haze)')+
 `<g transform="translate(6 40) scale(1.36)">${head()}</g>`,4,'App/Assets.xcassets/AppIcon.appiconset/Icon.png')
const y=t=>150+466*t, w=t=>227.5+122.5*t, x=(t,u)=>195+(u-.5)*w(t)
const point=(t,u)=>x(t,u)+' '+y(t)
const stripe=(a,b,u,v,f)=>P('M'+point(a,u)+'L'+point(b,u)+' '+point(b,v)+' '+point(a,v)+'Z',f)
const room=R(0,0,390,700,0,'url(#sky)')+E(195,122,245,164,'url(#haze)')+mirror(`
 ${repeat(5,i=>R(6+i*23,0,18,166,1,'#101317','#393e45',.6)+R(8+i*23,0,3,160,0,'#24282c'))}
 ${P('M0 3L95 74V148H61L0 118Z','#0c0f12','#686e76',1)}
 ${repeat(7,i=>P('M0 '+(13+i*12)+'L87 '+(78+i*7),'none','#343940',2))}
 ${P('M0 30L68 77','none','#a4b2c6',5)}
 ${P('M0 30L68 77','none','white',2.4)}
 ${E(57,77,64,29,'url(#haze)')}
 ${R(73,0,27,145,2,'url(#bevel)','#454c57')}
 ${R(83,6,5,94,2,'#dee6f0')}${E(85,57,22,88,'url(#beam)')}
 ${P('M0 105L76 139H132L90 595L0 648Z','#111419','#535b65',1.3)}
 ${repeat(15,i=>P('M0 '+(133+26*i)+'L69 '+(155+12*i),'none','#323840',1))}
 ${P('M0 124L56 148L0 389Z','#090b0e','#4c545d',1)}
 ${repeat(8,i=>R(6+i*5,146+i*2,2,28-i*2,1,'#46505c'))}

 ${P('M0 235L28 156M8 278L46 158','none','#535960',2)}
 ${P('M0 263L40 164','none','#e3e6ee',2)}
 ${E(32,165,37,33,'url(#haze)')}
`)+R(76,134,238,21,4,'url(#bevel)','#9298a0')+R(98,141,194,2,1,'white')+E(195,142,140,12,'url(#beam)')
const markings=text(18,202,14,'01','#99a1ab')+text(372,202,14,'01','#99a1ab')
const field=stripe(0,1,0,1,'url(#surface)')+mirror(stripe(0,1,0,.13,'url(#edge)'))+
 repeat(9,i=>P('M'+point(0,(i+1)/10)+'L'+point(1,(i+1)/10),'none','#41474f',.55))+
 repeat(15,i=>{let t=(.65*(i+1))/(16-.35*(i+1));return P('M'+point(t,0)+'L'+point(t,1),'none','#41474f',.65)})+
 E(195,195,115,140,'url(#haze)')+
 `<g opacity=".5">${P('M55 333.6H335','none','#a2abb6',1)}<ellipse cx="195" cy="334" rx="52" ry="47" fill="none" stroke="#838c96" stroke-width="1.1"/>
 <ellipse cx="195" cy="334" rx="44" ry="40" fill="none" stroke="#747e89" stroke-dasharray="1 5" stroke-width="2"/>
 ${P('M172 334h13l6-12 7 25 6-13h14','none','#98a2ae',2)}</g>`+
 mirror(`
 ${P('M79 146L17 617L4 633L0 611L65 146Z','url(#chrome)','#08090b',1.5)}
 ${P('M74 148L10 616','none','#0a0b0e',8)}
 ${repeat(17,i=>{let t=i/17;return P('M'+(74-t*64)+' '+y(t)+'l-1 9','none',i%4===0?'#ffffff':'#777e85',3)})}
 ${stripe(0,1,-.009,0,'#fafcff')}
 ${repeat(5,i=>{let t=(i+.3)/5;return E(x(t,0),y(t),16,46,'url(#beam)')})}
 ${repeat(36,i=>{let t=i/36;return P('M'+point(t,.01)+'h'+(i%3===0?6:2),'none','#b0b8c2',.8)})}
`)+P('M17 616H373L386 631H4Z','url(#bevel)','#555d65')+R(50,619,290,1,0,'#737a80')+
 mirror(repeat(5,i=>P('M'+(36+i*7)+' 622l-3 5','none','#b8c0c9',2)))+
 R(116,660,158,1,0,'#59616b')+mirror(P('M107 655l-6 5 6 5M99 655l-6 5 6 5','none','#a3aab1',2))
render('court',390,700,room+field+markings)
function paddle(human){
 return R(0,0,96,14,7,human?'#fefefe':'#d3dae0')+R(1,1,94,12,6,human?'url(#plate)':'url(#bevel)')+
 R(6,3,84,2,1,human?'white':'#b0b6bd')+R(34,7,28,3,1.5,human?'#21262b':'white')+
 [10,78].map(x=>repeat(3,i=>P('M'+(x+i*3)+' 6l-1 5','none',human?'#454c54':'#9fa8b2',1))).join('')
}
render('human',96,14,paddle(true))
render('pulse',96,14,paddle(false))
render('orb',48,48,E(24,24,24,24,'url(#beam)')+E(24,24,8,8,'url(#orb)')+E(23,23,6,6,'white'))
render('reflection',110,26,E(55,13,55,13,'url(#beam)'))
render('shadow',110,26,E(55,13,55,13,'url(#shade)'))
