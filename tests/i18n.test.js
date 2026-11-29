// Every catalog in i18n/ has the English keys (examples stay English and may
// be left out), no unknown keys, and the same placeholders as English.
const fs=require('fs');const path=require('path');const a=require('assert');
const dir=path.join(__dirname,'..','i18n');
const en=JSON.parse(fs.readFileSync(path.join(dir,'en.json'),'utf8'));
const marks=s=>(s.match(/%\d/g)||[]).sort().join(',');
const files=fs.readdirSync(dir).filter(f=>f.endsWith('.json')&&f!=='en.json');
for(const f of files){
  const t=JSON.parse(fs.readFileSync(path.join(dir,f),'utf8'));
  for(const k of Object.keys(en)){
    if(k.endsWith('.example')){a.ok(!(k in t)||t[k]===en[k],f+': '+k+' is input syntax, keep it English');continue}
    a.ok(typeof t[k]==='string'&&t[k].trim()!=='',f+': missing '+k);
    a.equal(marks(t[k]),marks(en[k]),f+': placeholders in '+k);
  }
  for(const k of Object.keys(t)) a.ok(k in en,f+': unknown key '+k);
}
console.log('ok, '+files.length+' languages');
