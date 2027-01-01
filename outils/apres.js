
// Réglages propres au téléphone
backup=()=>{let nom='Orbite-'+dayKey()+'.json',t=JSON.stringify(rows);if(!versIOS('partager',t,nom)){let a=document.createElement('a');a.href=URL.createObjectURL(new Blob([t],{type:'application/json'}));a.download=nom;a.click()}}
submitAI=async()=>{let t=reviewText.value.trim();if(!t)return;await navigator.clipboard.writeText(t).catch(()=>{});review.close();let q=msg.value.trim();msg.value='';if(q)say(branch,'Moi',q);say(branch,'Orbite','Ta demande est copiée. Colle-la dans ChatGPT, puis reviens coller sa réponse ici et touche « Garder une réponse ».');let a=document.createElement('a');a.href='https://chatgpt.com/';a.target='_blank';a.rel='noopener';a.click()}
lookup.placeholder='Rechercher une note, un client, un projet…'
{let h=review.querySelector('h2'),p=review.querySelector('p'),b=review.querySelector('.primary');h.textContent='Demander à ChatGPT';p.textContent='Vérifie ou modifie les extraits. Orbite copie la demande et ouvre ChatGPT.';b.textContent='Copier et ouvrir ChatGPT'
for(const e of review.querySelectorAll('nav a,nav button:last-of-type:not(.primary)'))e.remove()
let sm=talk.querySelector('small:last-of-type');if(sm)sm.textContent='Agenda local · ChatGPT'
for(const e of document.querySelectorAll('small'))if(e.textContent.startsWith('Les fiches restent'))e.textContent='Les fiches restent sur cet iPhone. Pour reprendre celles du PC, exporte une sauvegarde sur le PC, envoie-la dans l’app Fichiers, puis touche « Ajouter une sauvegarde ». Exporte une copie de temps en temps.'}
// pincer pour ouvrir ou refermer le cerveau
{let c=document.getElementById('network'),g=0;const d=e=>Math.hypot(e.touches[0].clientX-e.touches[1].clientX,e.touches[0].clientY-e.touches[1].clientY)
c.addEventListener('touchstart',e=>{if(e.touches.length===2)g=d(e)},{passive:true});c.addEventListener('touchmove',e=>{if(e.touches.length===2&&g){let n=d(e);if(Math.abs(n/g-1)>.12){(n>g?plusBtn:minusBtn).click();g=n}}},{passive:true})}
