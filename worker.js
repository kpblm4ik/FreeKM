// Cloudflare Worker: прокси только для разрешённых легальных источников.
const ALLOW=['api.audius.co','audius.co','api.jamendo.com','api.openverse.org','archive.org'];
const cors={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Headers':'*'};

export default{async fetch(req){
 if(req.method==='OPTIONS')return new Response(null,{headers:cors});
 const u=new URL(req.url).searchParams.get('u');
 let t;try{t=new URL(u)}catch{return new Response('bad url',{status:400,headers:cors})}
 if(!ALLOW.some(h=>t.hostname===h||t.hostname.endsWith('.'+h)))return new Response('forbidden',{status:403,headers:cors});
 const r=await fetch(t,{headers:{Range:req.headers.get('Range')||''},redirect:'follow'});
 const h=new Headers(r.headers);Object.entries(cors).forEach(([k,v])=>h.set(k,v));
 return new Response(r.body,{status:r.status,headers:h});
}}
