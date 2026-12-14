#!/bin/sh
set -e
sed -i 's/forma propia de vivir el golf/una forma propia de vivir cada día/g' newmod-web/index.html
sed -i 's/una una forma/una forma/g' newmod-web/index.html
sed -i 's/The Art of the Game/The Art of Everyday/g' newmod-web/index.html
python3 - <<'PY'
from pathlib import Path
import re
p=Path('newmod-web/src/App.tsx'); s=p.read_text()
s,n=re.subn(r'\n\s*<section className="intro-strip">.*?(?=\n\s*<section className="collection)', '\n\n', s, count=1, flags=re.S)
if n: p.write_text(s)
s=p.read_text().replace('<img src={p.image} alt={p.name} loading="lazy"/>','<img src={p.image} alt={p.name} loading="lazy" decoding="async"/>')
p.write_text(s)
PY
printf '%s\n' 'html,body,#root{width:100%;max-width:100%;overflow-x:clip}*,*::before,*::after{min-width:0}img{max-width:100%}' '.hero-bg{background-image:linear-gradient(90deg,rgba(13,25,20,.76),rgba(13,25,20,.38) 46%,rgba(13,25,20,.08)),url("https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?auto=format&fit=crop&w=2000&q=90")!important;background-position:center 36%!important;background-size:cover!important;animation:castelierDrift 24s ease-in-out infinite alternate!important}' '@keyframes castelierDrift{from{transform:scale(1.015)}to{transform:scale(1.08) translateX(-1%)}}' '.collection.section-pad{padding-top:48px}.product-image{overflow:hidden}.product-image img{transition:transform .8s}.product-card:hover .product-image img{transform:scale(1.05)}' '@media(max-width:800px){.header{height:68px;padding-inline:16px;width:100%}.desktop-nav{display:none}.mobile-only{display:flex}.hero{width:100%;height:76svh;min-height:500px}.hero-content{padding-inline:20px}.hero-title{font-size:clamp(56px,15vw,100px)}.collection.section-pad{padding:48px 16px 64px}.product-grid{grid-template-columns:repeat(2,minmax(0,1fr));gap:24px 12px}}' '@media(max-width:560px){.header{padding-inline:12px}.bag-label{display:none}.hero{height:74svh;min-height:490px}.hero-title{font-size:clamp(52px,15vw,78px)}.product-grid{gap:22px 10px}.product-image{aspect-ratio:3/4}.filter-row{overflow-x:auto;max-width:100%}.filter{white-space:nowrap}}' '@media(prefers-reduced-motion:reduce){*,*::before,*::after{animation-duration:.01ms!important;transition-duration:.01ms!important}}' >> newmod-web/src/styles.css
printf '%s\n' '.admin-app{background:#f2f0eb;color:#191b18}.admin-sidebar{background:linear-gradient(165deg,#18221d,#101512);box-shadow:12px 0 34px #0f16120f}.admin-sidebar>button{transition:background .22s,transform .22s}.admin-sidebar>button:hover{transform:translateX(3px)}.admin-sidebar>button.active{background:#b79b7138;color:#fff}.admin-main{padding:34px clamp(18px,3vw,48px);max-width:1800px}' '.admin-metric,.admin-panel-card{background:#fff;border:1px solid #e8e4dc;border-radius:14px;box-shadow:0 7px 26px #23201909;transition:transform .25s,box-shadow .25s}.admin-metric:hover,.admin-panel-card:hover{transform:translateY(-2px);box-shadow:0 14px 34px #23201913}.admin-table-wrap{border:1px solid #e6e2d9;border-radius:12px;background:#fff;overflow:auto}.admin-table-wrap table{min-width:640px;width:100%}.admin-table-wrap th{background:#f7f5f0;color:#897657;position:sticky;top:0}.admin-primary{background:#1b2821;border-radius:8px}.admin-empty{border:1px dashed #d9d2c5;border-radius:10px;background:#faf9f6;padding:24px}.admin-modal-backdrop{backdrop-filter:blur(8px)}.admin-modal{border:1px solid #e8e1d6;border-radius:16px}' '@media(max-width:850px){.admin-app{display:block;overflow-x:clip}.admin-sidebar{position:sticky;top:0;z-index:60;width:100%;height:auto;min-height:0;padding:12px;display:flex;flex-direction:row;gap:8px;overflow-x:auto;white-space:nowrap}.admin-logo small,.admin-nav-label,.admin-sidebar-bottom{display:none}.admin-sidebar>button{flex:0 0 auto;padding:10px;font-size:11px;margin:0}.admin-main{padding:22px 16px 42px;width:100%;max-width:100%}.admin-metrics{grid-template-columns:repeat(2,minmax(0,1fr))}.admin-two-col{grid-template-columns:1fr}}' '@media(max-width:560px){.admin-main{padding:18px 12px 34px}.admin-topbar{flex-direction:column;align-items:stretch}.admin-metrics{gap:9px}.admin-metric{padding:14px}.admin-panel-card{padding:16px}.admin-table-wrap{max-width:calc(100vw - 24px)}.admin-modal{width:calc(100vw - 24px);max-width:calc(100vw - 24px)}}' >> newmod-web/src/admin.css

python3 - <<'PY'
from pathlib import Path
import re
p=Path('newmod-web/src/App.tsx'); s=p.read_text()
hero='''      <section className="hero golf-hero" id="home">
        <div className="hero-bg golf-hero-bg"></div>
        <div className="golf-hero-shade"></div>
        <div className="hero-grain"></div>
        <div className="golf-hero-center">
          <span className="golf-crest" aria-hidden="true">♛</span>
          <p className="golf-overline">GRAN CANARIA · EST. 2027</p>
          <h1 className="golf-title">CASTELIER</h1>
          <p className="golf-club-name">G O L F&nbsp; C L U B</p>
          <span className="golf-rule"></span>
          <p className="golf-tagline">MORE THAN A LIFESTYLE.</p>
          <a className="golf-enter" href="#collection">DISCOVER THE CLUB <ArrowUpRight size={15}/></a>
        </div>
        <div className="golf-hero-caption"><span>THE SPIRIT OF THE GAME</span><span>BANDAMA · CANARY ISLANDS</span></div>
        <a className="golf-shop-card" href="#collection">
          <span className="golf-card-kicker">THE CASTELIER EDIT</span>
          <span className="golf-card-title">A CLUB<br/>OF YOUR OWN.</span>
          <span className="golf-card-copy">Discover the collection, designed for life on and off the course.</span>
          <span className="golf-card-link">EXPLORE COLLECTION <ArrowUpRight size={14}/></span>
        </a>
        <div className="hero-index">001 / 001</div>
      </section>'''
s,n=re.subn(r'      <section className="hero(?: [^"]*)?" id="home">.*?      </section>',hero,s,count=1,flags=re.S)
if not n: raise SystemExit('Hero section not found; refusing to patch')
s=s.replace('A MORE REFINED WAY TO PLAY.','THE CASTELIER GOLF CLUB EXPERIENCE.')
s=s.replace('THE ART OF EVERYDAY.','MORE THAN A LIFESTYLE.')
p.write_text(s)
PY
cat >> newmod-web/src/styles.css <<'EOF'
/* CASTELIER GOLF CLUB — cinematic editorial entrance */
.golf-hero{position:relative;isolation:isolate;min-height:min(820px,calc(100svh - 96px));height:calc(100svh - 96px);overflow:hidden;background:#18231c;color:#f5f1e8}
.golf-hero-bg{position:absolute;inset:-2%;z-index:-3;background-image:url('https://images.unsplash.com/photo-1535131749006-b7f58c99034b?auto=format&fit=crop&w=2400&q=90')!important;background-position:center 52%!important;background-size:cover!important;animation:golfLandscape 32s ease-in-out infinite alternate!important;will-change:transform}
.golf-hero-shade{position:absolute;inset:0;z-index:-2;background:linear-gradient(90deg,rgba(8,19,14,.34),rgba(8,19,14,.10) 48%,rgba(8,19,14,.34)),linear-gradient(0deg,rgba(8,17,13,.44),transparent 30%,rgba(8,17,13,.2));pointer-events:none}
@keyframes golfLandscape{0%{transform:scale(1.02) translate3d(0,0,0)}100%{transform:scale(1.10) translate3d(-1.1%,-.5%,0)}}
.golf-hero-center{position:absolute;left:50%;top:48%;transform:translate(-50%,-50%);width:min(760px,75vw);text-align:center;display:flex;align-items:center;flex-direction:column;text-shadow:0 2px 24px #0005}
.golf-crest{font-family:Georgia,serif;font-size:clamp(34px,4vw,54px);line-height:1;margin-bottom:12px;color:#e8dfc9}
.golf-overline,.golf-club-name,.golf-tagline,.golf-hero-caption,.golf-card-kicker,.golf-card-link{font-size:10px;letter-spacing:.27em;font-weight:500}
.golf-overline{margin:0 0 17px;color:#eee8d8}
.golf-title{font-family:Georgia,'Times New Roman',serif;font-weight:400;letter-spacing:.11em;font-size:clamp(54px,9vw,116px);line-height:.95;margin:0;color:#fff}
.golf-club-name{margin:17px 0 0;letter-spacing:.48em;padding-left:.48em;font-size:12px;color:#f1eadb}
.golf-rule{height:1px;width:62px;background:#d9c9a4;margin:25px 0 20px}
.golf-tagline{margin:0 0 28px;letter-spacing:.32em;font-size:11px}
.golf-enter{display:inline-flex;align-items:center;gap:12px;padding:14px 22px;border:1px solid #e8e1d2a8;color:#fff;text-decoration:none;font-size:9px;letter-spacing:.2em;transition:background .25s,color .25s,border .25s}
.golf-enter:hover{background:#f4efe4;color:#1c2921;border-color:#f4efe4}
.golf-hero-caption{position:absolute;bottom:27px;left:34px;right:34px;display:flex;justify-content:space-between;color:#f5f1e8c9;font-size:8px;letter-spacing:.2em}
.golf-shop-card{position:absolute;right:clamp(24px,5vw,76px);top:50%;transform:translateY(-42%);width:220px;padding:25px 23px 22px;background:rgba(246,243,235,.94);color:#1b2821;text-decoration:none;display:flex;flex-direction:column;backdrop-filter:blur(12px);box-shadow:0 18px 55px #0002;transition:transform .35s,background .35s}
.golf-shop-card:hover{transform:translateY(calc(-42% - 5px));background:#fff}
.golf-card-kicker{font-size:8px;color:#8b795b;letter-spacing:.2em}
.golf-card-title{font-family:Georgia,serif;font-size:29px;line-height:1.04;letter-spacing:.025em;margin:28px 0 12px}
.golf-card-copy{font-size:11px;line-height:1.7;color:#686b60;max-width:170px}
.golf-card-link{display:flex;align-items:center;gap:8px;border-top:1px solid #ded9ce;margin-top:24px;padding-top:16px;font-size:8px;letter-spacing:.13em}
.golf-hero .hero-index{color:#f5f1e8;right:34px;bottom:27px}
@media(max-width:900px){.golf-shop-card{right:22px;width:190px;padding:20px}.golf-card-title{font-size:25px}.golf-hero-center{left:43%;width:70vw}.golf-title{font-size:clamp(48px,8vw,82px)}}
@media(max-width:640px){.golf-hero{height:calc(100svh - 70px);min-height:650px;max-height:820px}.golf-hero-bg{background-position:52% center!important}.golf-hero-shade{background:linear-gradient(180deg,rgba(7,17,12,.2),rgba(7,17,12,.12) 42%,rgba(7,17,12,.62))}.golf-hero-center{top:37%;left:50%;width:94vw}.golf-title{font-size:clamp(44px,13vw,74px);letter-spacing:.07em}.golf-crest{font-size:36px;margin-bottom:9px}.golf-overline{font-size:8px;letter-spacing:.2em}.golf-club-name{font-size:9px;margin-top:12px}.golf-tagline{font-size:9px;margin-bottom:17px}.golf-rule{margin:18px 0 15px}.golf-enter{padding:12px 16px;font-size:8px}.golf-shop-card{top:auto;bottom:64px;left:50%;right:auto;transform:translateX(-50%);width:calc(100% - 36px);max-width:360px;padding:15px 18px;display:grid;grid-template-columns:1fr auto;column-gap:12px;align-items:center}.golf-shop-card:hover{transform:translateX(-50%) translateY(-3px)}.golf-card-kicker{grid-column:1/-1}.golf-card-title{font-size:21px;margin:9px 0 4px}.golf-card-copy{font-size:10px;max-width:190px}.golf-card-link{grid-column:1/-1;margin-top:12px;padding-top:10px}.golf-hero-caption{left:16px;right:16px;bottom:23px;font-size:7px;letter-spacing:.12em}.golf-hero .hero-index{display:none}}
@media(prefers-reduced-motion:reduce){.golf-hero-bg{animation:none!important}}
EOF
