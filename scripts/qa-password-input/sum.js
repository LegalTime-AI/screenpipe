const D=require("C:/qa/pw/node_modules/better-sqlite3"),fs=require("fs");const R="C:/qa/pw/r";
for(const d of fs.readdirSync(R)){try{const db=new D(R+"/"+d+"/data/db.sqlite",{readonly:true});const ev=fs.readFileSync(R+"/"+d+"/progress.log","utf8").split(/\r?\n/).filter(Boolean).map(l=>l.replace(/^\uFEFF/,"").split("\t"));
if(!ev.some(e=>e[1]==="done")){console.log(d,"unfinished");continue}
const ms=t=>Date.parse(/Z|[+]/.test(t)?t:t+"Z");const rows=db.prepare("select * from ui_events order by id").all();
const o={typed:0,whole:0,part:0,none:0,pasted:0,pasteSaved:0,notes:0,notesKept:0,notePastes:0,notePastesSaved:0},det=[];
for(const [t,m] of ev){let x=/^note (\w+)$/.exec(m);if(x){o.notes++;if(rows.some(r=>r.event_type==="text"&&String(r.text_content).includes("lease memo "+x[1])))o.notesKept++;continue}
x=/^npaste (\w+)$/.exec(m);if(x){o.notePastes++;if(rows.some(r=>r.event_type==="clipboard"&&String(r.text_content).includes("clause "+x[1])))o.notePastesSaved++;continue}
x=/^pw (\w)(\d)$/.exec(m);if(!x)continue;const k=x[1]+x[2],pw="Zq7Kx"+k+"9Wm",t1=+ev.find(e=>e[1]==="pw-end "+k)[0];
const all=rows.map(r=>String(r.text_content||"")+"|"+String(r.element_value||"")).join("\n");const whole=all.includes(pw);
if(x[1]==="G"){o.pasted++;if(whole)o.pasteSaved++;continue}
o.typed++;const keys=rows.filter(r=>r.event_type==="key"&&ms(r.timestamp)>=+t-50&&ms(r.timestamp)<=t1+50&&r.text_content&&r.text_content.length===1).map(r=>r.text_content).join("");
const keyLen=keys.length;let best=0;const txt=rows.filter(r=>r.event_type==="text"&&ms(r.timestamp)>=+t-50&&ms(r.timestamp)<=t1+1500).map(r=>r.text_content).join("\n")+"\n"+keys;for(let i=0;i<pw.length;i++)for(let j=pw.length;j>i+best;j--)if(txt.includes(pw.slice(i,j)))best=j-i;
if(whole||best===pw.length)o.whole++;else if(best>=2)o.part++;else o.none++;det.push(k+":"+best+"/"+pw.length)}
console.log(d,ev.find(e=>/^browser/.test(e[1]))[1].split("\\").pop(),JSON.stringify(o),det.join(" "))}catch(e){console.log(d,"ERR",e.message)}}
