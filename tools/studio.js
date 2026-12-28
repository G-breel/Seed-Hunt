// Roblox Studio MCP caller for agents (this session has no direct MCP tools).
// usage: node tools/studio.js calls.json   where calls.json = [{"name":"execute_luau","arguments":{...}}, {"list":["tool"]}]
// studio_id is filled in automatically (first open Studio) when missing. Images are saved next to calls.json.
const {spawn}=require('child_process'),fs=require('fs'),path=require('path');
const ver=fs.readdirSync(path.join(process.env.LOCALAPPDATA,'Roblox/Versions')).map(v=>path.join(process.env.LOCALAPPDATA,'Roblox/Versions',v,'StudioMCP.exe')).find(fs.existsSync);
const p=spawn(ver,[],{stdio:['pipe','pipe','ignore']});
let buf='',id=0;const wait={};
p.stdout.on('data',d=>{buf+=d;let i;while((i=buf.indexOf('\n'))>=0){const l=buf.slice(0,i);buf=buf.slice(i+1);try{const m=JSON.parse(l);wait[m.id]?.(m)}catch{}}});
const rpc=(method,params,ms=600000)=>new Promise((res,rej)=>{const n=++id;wait[n]=res;setTimeout(()=>rej(new Error('timeout '+method)),ms);p.stdin.write(JSON.stringify({jsonrpc:'2.0',id:n,method,params})+'\n')});
(async()=>{
 await rpc('initialize',{protocolVersion:'2024-11-05',capabilities:{},clientInfo:{name:'seedhunt-tools',version:'1'}});
 p.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n');
 await new Promise(r=>setTimeout(r,4000));
 const st=await rpc('tools/call',{name:'list_roblox_studios',arguments:{}});
 const studios=JSON.parse(st.result.content[0].text).studios;
 const sid=(studios.find(s=>s.mode!=='Unavailable')||studios[0])?.id;
 const file=process.argv[2];
 for(const c of JSON.parse(fs.readFileSync(file,'utf8'))){
  if(c.list){const r=await rpc('tools/list',{});for(const t of r.result.tools.filter(t=>(c.list.includes(t.name)||c.list[0]==='*')))console.log(t.name,JSON.stringify(t.inputSchema));continue}
  if(c.name!=='list_roblox_studios'&&!c.arguments.studio_id)c.arguments.studio_id=sid;
  const r=await rpc('tools/call',c);
  if(r.error){console.log(c.name,'ERROR',JSON.stringify(r.error));continue}
  (r.result.content||[]).forEach((x,i)=>{if(x.type==='image'){const f=path.join(path.dirname(file),`${c.name}-${Date.now()}-${i}.${x.mimeType.split('/')[1]}`);fs.writeFileSync(f,Buffer.from(x.data,'base64'));console.log('image:',f)}else console.log(c.name+(r.result.isError?' ERROR':''),x.text)});
 }
 p.kill();process.exit(0);
})().catch(e=>{console.log(e.message);p.kill();process.exit(1)});
