fetch('https://unsplash.com/s/photos/maroon-dress').then(r=>r.text()).then(t=>{ const match = t.match(/"id":"([a-zA-Z0-9_-]{10,25})"/); if(match) console.log(match[1]); }).catch(e=>console.log(e));
