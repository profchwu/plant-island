import fs from 'node:fs';
import zlib from 'node:zlib';
const url='https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz';
const size=1281349702;
async function range(a,b){const r=await fetch(url,{headers:{Range:`bytes=${a}-${b}`}});if(r.status!==206)throw Error('Expected partial response: '+r.status);return Buffer.from(await r.arrayBuffer());}
const tail=await range(size-65536,size-1);let end=-1;for(let i=tail.length-22;i>=0;i--)if(tail.readUInt32LE(i)===0x06054b50){end=i;break;}if(end<0)throw Error('ZIP directory missing');
const centralSize=tail.readUInt32LE(end+12),centralOffset=tail.readUInt32LE(end+16);const central=await range(centralOffset,centralOffset+centralSize-1);let pos=0,entries=[];
while(pos<central.length&&central.readUInt32LE(pos)===0x02014b50){const nameLen=central.readUInt16LE(pos+28),extra=central.readUInt16LE(pos+30),comment=central.readUInt16LE(pos+32);const name=central.subarray(pos+46,pos+46+nameLen).toString();if(name.includes('web'))entries.push({name,method:central.readUInt16LE(pos+10),length:central.readUInt32LE(pos+20),offset:central.readUInt32LE(pos+42)});pos+=46+nameLen+extra+comment;}
console.log(entries);
for(const e of entries.filter(e=>e.name.includes('nothreads')&&e.name.includes('release'))){const header=await range(e.offset,e.offset+29);const start=e.offset+30+header.readUInt16LE(26)+header.readUInt16LE(28);const data=await range(start,start+e.length-1);const output=e.method===8?zlib.inflateRawSync(data):data;const out='templates/'+e.name.split('/').pop();fs.writeFileSync(out,output);console.log('Saved '+out+' '+output.length);}
