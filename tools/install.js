// Sync src/ into Studio (stand-in for Rojo until it is set up).
// src/shared/X.lua -> ReplicatedStorage.Shared.X (ModuleScript)
// src/server/X.server.lua -> ServerScriptService.SeedHunt.X (Script); src/server/X.lua -> ModuleScript there
// src/client/X.client.lua -> StarterPlayer.StarterPlayerScripts.SeedHunt.X (LocalScript); src/client/X.lua -> ModuleScript there
// Folders are replaced wholesale, so files deleted from src/ disappear from Studio. Old ServerScriptService.KebunTomat is removed.
const fs=require('fs'),path=require('path'),os=require('os'),{execFileSync}=require('child_process');
const root=path.join(__dirname,'..','src');
const targets={shared:'game:GetService("ReplicatedStorage")',server:'game:GetService("ServerScriptService")',client:'game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")'};
const folderName={shared:'Shared',server:'SeedHunt',client:'SeedHunt'};
let code='local made = {}\nlocal old = game:GetService("ServerScriptService"):FindFirstChild("KebunTomat")\nif old then old:Destroy() end\n';
for(const side of Object.keys(targets)){
 const dir=path.join(root,side); if(!fs.existsSync(dir))continue;
 code+=`do local parent = ${targets[side]}\nlocal f = parent:FindFirstChild("${folderName[side]}") if f then f:Destroy() end\nf = Instance.new("Folder") f.Name = "${folderName[side]}"\n`;
 for(const file of fs.readdirSync(dir).filter(n=>n.endsWith('.lua')).sort()){
  const src=fs.readFileSync(path.join(dir,file),'utf8');
  const cls=file.endsWith('.server.lua')?'Script':file.endsWith('.client.lua')?'LocalScript':'ModuleScript';
  const name=file.replace(/\.(server|client)\.lua$|\.lua$/,'');
  let eq='='.repeat(4);while(src.includes(']'+eq+']'))eq+='=';
  code+=`do local s = Instance.new("${cls}") s.Name = "${name}" s.Source = [${eq}[${src}]${eq}] s.Parent = f table.insert(made, "${side}/${name}:${cls}") end\n`;
 }
 code+='f.Parent = parent end\n';
}
code+='return "installed: " .. table.concat(made, ", ")';
const f=path.join(os.tmpdir(),'seedhunt-install.json');
fs.writeFileSync(f,JSON.stringify([{name:'execute_luau',arguments:{datamodel_type:'Edit',code}}]));
process.stdout.write(execFileSync('node',[path.join(__dirname,'studio.js'),f],{encoding:'utf8'}));
