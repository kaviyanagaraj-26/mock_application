const http=require('http'),fs=require('fs'),path=require('path');
const root=path.join(__dirname,'Source-Code','build','web');
const types={'.html':'text/html','.js':'application/javascript','.json':'application/json','.css':'text/css','.png':'image/png','.svg':'image/svg+xml','.ttf':'font/ttf','.otf':'font/otf','.wasm':'application/wasm','.ico':'image/x-icon'};
http.createServer((req,res)=>{
 let p=decodeURIComponent(req.url.split('?')[0]);
 let f=path.join(root,p==='/'?'index.html':p);
 if(!fs.existsSync(f)||fs.statSync(f).isDirectory()) f=path.join(root,'index.html');
 fs.readFile(f,(e,d)=>{if(e){res.writeHead(404);res.end();return;}res.writeHead(200,{'Content-Type':types[path.extname(f)]||'application/octet-stream'});res.end(d);});
}).listen(8080,'0.0.0.0',()=>console.log('CHARIVA preview: http://localhost:8080'));
