
// Pont avec la coque iPhone. Dans un navigateur ordinaire, la page reste utilisable.
const versIOS=(action,texte,nom='')=>{let p=window.webkit?.messageHandlers?.orbite;if(!p)return false;p.postMessage({action,texte:String(texte),nom});return true}
{let attente=0;const garder=()=>{clearTimeout(attente);attente=setTimeout(envoi,400)},envoi=()=>{let d={};for(let i=0;i<localStorage.length;i++){let k=localStorage.key(i);d[k]=localStorage.getItem(k)}versIOS('garder',JSON.stringify(d))}
for(const f of ['setItem','removeItem']){const vrai=Storage.prototype[f];Storage.prototype[f]=function(...a){let r=vrai.apply(this,a);garder();return r}}
addEventListener('pagehide',envoi)}
if(window.webkit?.messageHandlers?.orbite)Object.defineProperty(navigator,'clipboard',{value:{writeText:async t=>{versIOS('copier',t)}},configurable:true})
