const http=require('http'),fs=require('fs'),path=require('path');
const roots=[path.join(__dirname,'CHARIVA','build','web'),path.join(__dirname,'Source-Code','build','web')];
const root=roots.find(r=>fs.existsSync(path.join(r,'index.html')))||roots[0];
const types={'.html':'text/html','.js':'application/javascript','.json':'application/json','.css':'text/css','.png':'image/png','.svg':'image/svg+xml','.ttf':'font/ttf','.otf':'font/otf','.wasm':'application/wasm','.ico':'image/x-icon'};
const port=Number(process.env.PORT||process.argv[2]||8080);
http.createServer((req,res)=>{
 let p=decodeURIComponent(req.url.split('?')[0]);
 let f=path.join(root,p==='/'?'index.html':p);
 if(!f.startsWith(root)||!fs.existsSync(f)||fs.statSync(f).isDirectory()) f=path.join(root,'index.html');
 fs.readFile(f,(e,d)=>{if(e){res.writeHead(404);res.end();return;}res.writeHead(200,{'Content-Type':types[path.extname(f)]||'application/octet-stream','Cache-Control':'no-cache'});res.end(d);});
const port=Number(process.env.PORT||process.argv[2]||8080);
}).listen(port,()=>console.log('CHARIVA preview: http://localhost:'+port+' serving '+root));
