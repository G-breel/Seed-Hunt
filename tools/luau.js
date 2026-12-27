// Run a Luau file in Studio. usage: node tools/luau.js file.lua [Edit|Server|Client]
const fs=require('fs'),path=require('path'),os=require('os'),{execFileSync}=require('child_process');
const f=path.join(os.tmpdir(),'seedhunt-luau-'+process.pid+'.json');
fs.writeFileSync(f,JSON.stringify([{name:'execute_luau',arguments:{datamodel_type:process.argv[3]||'Edit',code:fs.readFileSync(process.argv[2],'utf8')}}]));
process.stdout.write(execFileSync('node',[path.join(__dirname,'studio.js'),f],{encoding:'utf8'}));
