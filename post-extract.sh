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


# CASTELIER CLUB cinematic Bandama-inspired entrance.
mkdir -p newmod-web/public
cat > newmod-web/public/castelier-bandama.svg <<'CASTELIER_SVG'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1800 1000" preserveAspectRatio="xMidYMid slice">
<defs>
 <linearGradient id="sky" x2="0" y2="1"><stop stop-color="#b4a09a"/><stop offset=".46" stop-color="#e6a56d"/><stop offset=".72" stop-color="#f2c184"/><stop offset="1" stop-color="#65715b"/></linearGradient>
 <linearGradient id="sea" x2="0" y2="1"><stop stop-color="#6e7770"/><stop offset="1" stop-color="#263c37"/></linearGradient>
 <linearGradient id="fairway" x2="0" y2="1"><stop stop-color="#78865a"/><stop offset=".45" stop-color="#566943"/><stop offset="1" stop-color="#263a2c"/></linearGradient>
 <linearGradient id="shade" x2="0" y2="1"><stop stop-color="#101a17" stop-opacity=".08"/><stop offset="1" stop-color="#101a17" stop-opacity=".55"/></linearGradient>
 <filter id="soft"><feGaussianBlur stdDeviation="18"/></filter>
</defs>
<rect width="1800" height="1000" fill="url(#sky)"/>
<circle cx="1530" cy="320" r="115" fill="#ffd69b" opacity=".65" filter="url(#soft)"/>
<path d="M0 445 Q230 420 410 450 T780 440 T1180 430 T1800 450 V610 H0Z" fill="url(#sea)" opacity=".92"/>
<path d="M0 440 Q160 405 300 425 L470 388 650 414 800 360 970 390 1120 330 1290 370 1450 340 1640 390 1800 360 V520 H0Z" fill="#4a5145"/>
<path d="M0 465 Q260 450 470 468 T900 460 T1350 468 T1800 452 V555 H0Z" fill="#b9a17f" opacity=".3"/>
<!-- Bandama volcanic ridge -->
<path d="M0 520 L180 455 390 430 600 395 770 330 940 270 1090 252 1210 270 1360 330 1510 360 1680 410 1800 445 V670 H0Z" fill="#3c4239"/>
<path d="M700 380 Q900 260 1090 252 Q1240 250 1400 350 Q1220 300 1090 300 Q920 305 700 380Z" fill="#6b6554" opacity=".48"/>
<!-- scattered town lights / buildings -->
<g fill="#e8c89c" opacity=".62">
<path d="M90 485h28v18H90zm50-12h22v24h-22zm86 5h31v21h-31zm94-32h25v25h-25zm110-12h34v26h-34zm90-18h24v30h-24zm102-26h31v24h-31zm84-28h28v27h-28zm420 33h28v24h-28zm80 22h25v22h-25zm100 25h34v23h-34zm110 22h27v24h-27zm110 22h32v20h-32z"/>
</g>
<path d="M0 560 Q260 510 480 550 Q720 600 900 545 Q1120 480 1330 550 Q1580 610 1800 535 V1000 H0Z" fill="url(#fairway)"/>
<path d="M0 690 Q320 600 570 675 Q850 760 1090 660 Q1370 545 1800 665 V1000 H0Z" fill="#718052" opacity=".78"/>
<path d="M0 820 Q350 720 680 800 Q1000 875 1280 760 Q1530 665 1800 750 V1000 H0Z" fill="#344a32"/>
<path d="M0 910 Q420 805 760 885 T1400 840 T1800 850 V1000 H0Z" fill="#202f26" opacity=".75"/>
<!-- fairway mowing bands -->
<path d="M0 620 Q420 560 760 655 T1450 630 T1800 620" fill="none" stroke="#a5a16b" stroke-width="22" opacity=".13"/>
<path d="M0 760 Q420 680 820 770 T1600 720" fill="none" stroke="#c1b17a" stroke-width="26" opacity=".12"/>
<!-- bunker -->
<path d="M1260 680 Q1350 610 1455 642 Q1510 660 1540 705 Q1440 680 1360 720 Q1290 740 1260 680Z" fill="#d4c4a0"/>
<path d="M1260 680 Q1360 635 1455 660" fill="none" stroke="#f0dfb8" stroke-width="5" opacity=".7"/>
<!-- palms -->
<g fill="#1e3026">
 <path d="M120 570q8-75 0-130l-10 0q20 90-5 135z"/><path d="M110 445q-90-60-105-5 50-25 100 20-65-5-80 35 55-22 90-40-45 38-35 67 38-35 40-68 25 48 60 49-20-42-55-62 55 18 90-10-60-15-105 14z"/>
 <path d="M1660 590q5-85 0-140h-10q18 95-5 145z"/><path d="M1650 450q-90-60-110-4 55-25 105 18-68-5-83 36 58-22 94-42-44 40-32 70 35-37 40-70 25 48 60 48-20-42-55-60 55 18 90-10-60-15-109 14z"/>
 <path d="M330 610q5-55 0-100h-8q14 70-3 105z"/><path d="M323 510q-60-42-75-3 37-18 72 14-48-4-58 26 40-16 65-30-31 28-23 49 25-26 28-49 18 34 42 34-14-29-39-43 39 13 63-7-42-10-75 9z"/>
</g>
<!-- moving golf cart; no people -->
<g id="cart">
 <ellipse cx="0" cy="0" rx="76" ry="13" fill="#101712" opacity=".42"/>
 <path d="M-54-45 L-43-92 Q-38-104-24-104 H30 Q43-104 48-91 L60-45Z" fill="#c7c0ad" stroke="#222a24" stroke-width="5"/>
 <path d="M-40-88 H39 L50-48 H-50Z" fill="#4b5148" stroke="#202820" stroke-width="4"/>
 <path d="M-50-47 H58 L70-18 Q58-6 28-7 H-46 Q-70-12-68-26Z" fill="#18251e" stroke="#101813" stroke-width="5"/>
 <path d="M-48-38 H52" stroke="#bcae89" stroke-width="3"/>
 <circle cx="-42" cy="-2" r="17" fill="#151916" stroke="#8e8a7a" stroke-width="5"/>
 <circle cx="45" cy="-2" r="17" fill="#151916" stroke="#8e8a7a" stroke-width="5"/>
 <circle cx="-42" cy="-2" r="5" fill="#b8ae98"/><circle cx="45" cy="-2" r="5" fill="#b8ae98"/>
 <path d="M-25-49v-45 M27-49v-45" stroke="#262e27" stroke-width="6"/>
 <path d="M-58-54h116" stroke="#d7cdb5" stroke-width="7" stroke-linecap="round"/>
 <path d="M-67-28h12m108 0h12" stroke="#e9d7a8" stroke-width="5"/>
</g>
<g transform="translate(0 0)">
 <animateTransform attributeName="transform" type="translate" values="-180 805; 1900 805" dur="19s" repeatCount="indefinite"/>
 <use href="#cart"/>
</g>
<rect width="1800" height="1000" fill="url(#shade)"/>
</svg>
CASTELIER_SVG
python3 - <<'PY'
from pathlib import Path
p=Path('newmod-web/src/App.tsx')
s=p.read_text()
s=s.replace('G O L F&nbsp; C L U B','C L U B')
s=s.replace('DISCOVER THE CLUB','DISCOVER CASTELIER')
s=s.replace('A CLUB<br/>OF YOUR OWN.','YOUR NEW<br/>EVERYDAY.')
s=s.replace('THE SPIRIT OF THE GAME','THE CASTELIER SPIRIT')
s=s.replace('BANDAMA · CANARY ISLANDS','GRAN CANARIA · SPAIN')
s=s.replace('THE CASTELIER GOLF CLUB EXPERIENCE.','THE CASTELIER CLUB EXPERIENCE.')
p.write_text(s)
PY
cat >> newmod-web/src/styles.css <<'EOF'
/* CASTELIER CLUB: Bandama-inspired animated golf landscape */
.golf-hero-bg{background-image:url('/castelier-bandama.svg')!important;background-position:center center!important;background-size:cover!important;animation:golfCamera 38s ease-in-out infinite alternate!important}
@keyframes golfCamera{0%{transform:scale(1.015) translate3d(0,0,0)}100%{transform:scale(1.075) translate3d(-.7%,-.3%,0)}}
.golf-hero-shade{background:linear-gradient(90deg,rgba(8,18,14,.2),rgba(8,18,14,.06) 48%,rgba(8,18,14,.22)),linear-gradient(0deg,rgba(8,17,13,.4),transparent 30%,rgba(8,17,13,.16))!important}
.golf-hero-center{top:48%!important}
.golf-overline{display:none!important}
.golf-club-name{font-size:13px!important;letter-spacing:.42em!important;margin-top:18px!important}
.golf-tagline{display:none!important}
.golf-rule{margin:22px 0!important}
.golf-enter{margin-top:0}
@media(max-width:640px){.golf-hero-bg{background-position:54% center!important}.golf-hero-center{top:34%!important}.golf-club-name{font-size:10px!important}.golf-shop-card{bottom:62px!important}}
@media(prefers-reduced-motion:reduce){.golf-hero-bg{animation:none!important}}
EOF


# Rebrand every public-facing CASTELIER name to CASTEY after all source patches.
python3 - <<'PY'
from pathlib import Path
root = Path('newmod-web')
replacements = [
    ('CASTELIER CLUB', 'CASTEY CLUB'),
    ('CASTELIER GOLF CLUB', 'CASTEY CLUB'),
    ('CASTELIER', 'CASTEY'),
    ('Castelier Club', 'Castey Club'),
    ('Castelier', 'Castey'),
    ('castelier-bandama.svg', 'castey-bandama.svg'),
]
text_ext = {'.html','.htm','.tsx','.ts','.jsx','.js','.css','.svg','.json','.md','.txt','.xml'}
for p in root.rglob('*'):
    if not p.is_file() or p.suffix.lower() not in text_ext:
        continue
    try:
        s = p.read_text(encoding='utf-8')
    except (UnicodeDecodeError, OSError):
        continue
    original = s
    for old, new in replacements:
        s = s.replace(old, new)
    if s != original:
        p.write_text(s, encoding='utf-8')
old_asset = root / 'public' / 'castelier-bandama.svg'
new_asset = root / 'public' / 'castey-bandama.svg'
if old_asset.exists():
    old_asset.rename(new_asset)
PY


# Responsive premium storefront polish. Keep the existing Bandama/cart hero artwork untouched.
cat >> newmod-web/src/styles.css <<'CASTEY_POLISH'
:root{--castey-ink:#171b17;--castey-forest:#24372c;--castey-cream:#f6f3ec;--castey-sand:#e8e1d4;--castey-line:rgba(31,39,32,.13);--castey-ease:cubic-bezier(.22,.61,.36,1)}
html{scroll-behavior:smooth;scroll-padding-top:88px}
body{-webkit-font-smoothing:antialiased;text-rendering:optimizeLegibility}
img{height:auto}
button,a,[role=button]{-webkit-tap-highlight-color:transparent}
:where(button,a,[role=button],input,select,textarea):focus-visible{outline:2px solid #8a9b79;outline-offset:3px}
:where(button,.button,[class*="button"],[class*="btn"],a[class*="cta"]){transition:background-color .25s var(--castey-ease),color .25s var(--castey-ease),border-color .25s var(--castey-ease),transform .25s var(--castey-ease),box-shadow .25s var(--castey-ease)}
@media(hover:hover) and (pointer:fine){:where(button,.button,[class*="button"],[class*="btn"],a[class*="cta"]):hover{transform:translateY(-2px)}}
:where(article,[class*="product-card"],[class*="ProductCard"],[data-product]) img{transition:transform .65s var(--castey-ease),filter .45s var(--castey-ease)}
@media(hover:hover) and (pointer:fine){:where(article,[class*="product-card"],[class*="ProductCard"],[data-product]):hover img{transform:scale(1.035)}}
:where(article,[class*="product-card"],[class*="ProductCard"],[data-product]){min-width:0}
:where(input,select,textarea){max-width:100%;border-radius:2px}
::selection{background:#dce2d5;color:#18251d}
hr{border:0;border-top:1px solid var(--castey-line)}
:where(main section):not(.golf-hero){scroll-margin-top:90px}
:where(footer){background-color:#19251e;color:#f6f3ec}
:where(footer a){text-underline-offset:4px}
@media(min-width:641px) and (max-width:1024px){:where(main){overflow-x:clip}:where(.container,.content,.section-inner,[class*="container"]){max-width:100%;padding-left:clamp(22px,4vw,44px);padding-right:clamp(22px,4vw,44px)}}
@media(max-width:640px){
 html{scroll-padding-top:72px}body{overflow-x:hidden}
 :where(button,.button,[class*="button"],[class*="btn"],a[role="button"]){min-height:44px}
 :where(input,select,textarea){font-size:16px!important}
 :where(main){width:100%;overflow-x:clip}
 :where(.container,.content,.section-inner,[class*="container"]){max-width:100%;padding-left:18px;padding-right:18px}
 :where(.grid,[class*="product-grid"],[class*="products-grid"]){column-gap:10px;row-gap:22px}
 :where(article,[class*="product-card"],[class*="ProductCard"]){min-width:0}
 :where(article,[class*="product-card"],[class*="ProductCard"]) img{object-fit:cover}
 :where(h1){line-height:1.04;letter-spacing:-.035em}:where(h2){line-height:1.12;letter-spacing:-.025em}
 :where(p){line-height:1.65}
 :where(footer){padding-bottom:calc(24px + env(safe-area-inset-bottom))}
}
@media(hover:none){:where(article,[class*="product-card"],[class*="ProductCard"],[data-product]):active img{transform:scale(1.015)}}
@media(prefers-reduced-motion:reduce){html{scroll-behavior:auto}*,*::before,*::after{animation-duration:.01ms!important;animation-iteration-count:1!important;transition-duration:.01ms!important;scroll-behavior:auto!important}}
CASTEY_POLISH

# Minimal Spanish flag accents on the homepage hero and footer.
cat >> newmod-web/src/styles.css <<'CASTEY_SPAIN_FLAG'
.golf-hero-caption span:last-child{display:inline-flex;align-items:center;gap:9px}
.golf-hero-caption span:last-child::before{content:"";display:inline-block;width:19px;height:12px;flex:0 0 19px;border-radius:1px;background:linear-gradient(to bottom,#aa151b 0 25%,#f1bf00 25% 75%,#aa151b 75% 100%);box-shadow:0 0 0 1px rgba(255,255,255,.2)}
footer::before{content:"";display:block;width:21px;height:13px;margin:0 0 16px 0;border-radius:1px;background:linear-gradient(to bottom,#aa151b 0 25%,#f1bf00 25% 75%,#aa151b 75% 100%);opacity:.88}
@media(max-width:640px){.golf-hero-caption span:last-child{gap:7px}.golf-hero-caption span:last-child::before{width:16px;height:10px;flex-basis:16px}footer::before{width:18px;height:12px}}
CASTEY_SPAIN_FLAG

# CASTEY_SEO_BASE
# Establish the storefront's Spanish-language search metadata and crawl entry points.
python3 - <<'PYSEO'
from pathlib import Path
import re, json
root = Path("newmod-web")
html_path = root / "index.html"
html = html_path.read_text(encoding="utf-8")
title = "CASTEY CLUB | Moda premium y streetwear"
description = "Descubre CASTEY CLUB: prendas esenciales, camisetas y sudaderas con una identidad contemporánea inspirada en Gran Canaria. Explora la colección."
canonical = "https://castey-club.vercel.app/"
def set_meta(source, key, value, attr="name"):
    pattern = rf'<meta\s+{attr}=["\']{re.escape(key)}["\'][^>]*>'
    tag = f'<meta {attr}="{key}" content="{value}">'
    if re.search(pattern, source, flags=re.I):
        return re.sub(pattern, lambda _: tag, source, count=1, flags=re.I)
    return source.replace("</head>", f"  {tag}\n</head>", 1)
html = re.sub(r"<title>.*?</title>", f"<title>{title}</title>", html, count=1, flags=re.I|re.S)
if not re.search(r"<title>", html, flags=re.I):
    html = html.replace("</head>", f"<title>{title}</title>\n</head>", 1)
html = re.sub(r'<html([^>]*)lang=["\'][^"\']*["\']', r'<html\1lang="es"', html, count=1, flags=re.I)
if not re.search(r'<html[^>]*lang=', html, flags=re.I):
    html = re.sub(r"<html([^>]*)>", r'<html\1 lang="es">', html, count=1, flags=re.I)
for key, value in [("description", description), ("robots", "index,follow,max-image-preview:large,max-snippet:-1,max-video-preview:-1")]:
    html = set_meta(html, key, value)
for key, value in [("og:type","website"),("og:site_name","CASTEY CLUB"),("og:title",title),("og:description",description),("og:url",canonical),("og:locale","es_ES"),("twitter:card","summary_large_image"),("twitter:title",title),("twitter:description",description)]:
    html = set_meta(html, key, value, "property" if key.startswith("og:") else "name")
link = f'<link rel="canonical" href="{canonical}">'
if re.search(r'<link\s+rel=["\']canonical["\'][^>]*>', html, flags=re.I):
    html = re.sub(r'<link\s+rel=["\']canonical["\'][^>]*>', link, html, count=1, flags=re.I)
else:
    html = html.replace("</head>", f"  {link}\n</head>", 1)
structured = {
 "@context":"https://schema.org",
 "@graph":[
  {"@type":"Organization","@id":canonical+"#organization","name":"CASTEY CLUB","url":canonical,"description":description},
  {"@type":"WebSite","@id":canonical+"#website","url":canonical,"name":"CASTEY CLUB","inLanguage":"es-ES","publisher":{"@id":canonical+"#organization"}}
 ]
}
script = '<script type="application/ld+json">'+json.dumps(structured,ensure_ascii=False,separators=(",",":"))+'</script>'
if 'application/ld+json' not in html:
    html = html.replace("</head>", "  "+script+"\n</head>", 1)
html_path.write_text(html, encoding="utf-8")
public = root / "public"
public.mkdir(parents=True, exist_ok=True)
(public / "robots.txt").write_text("User-agent: *\nAllow: /\nSitemap: "+canonical+"sitemap.xml\n", encoding="utf-8")
(public / "sitemap.xml").write_text('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>'+canonical+'</loc></url></urlset>\n', encoding="utf-8")
PYSEO

# CASTEYEN_CLUB_GLOBAL_REBRAND
# Run after all source and SEO patches so the final storefront identity is consistent.
python3 - <<'PYCASTEYEN'
from pathlib import Path
root = Path("newmod-web")
replacements = [
    ("CASTEY", "CASTEYEN"),
    ("Castey", "Casteyen"),
    ("CASTELIER", "CASTEYEN"),
    ("Castelier", "Casteyen"),
]
extensions = {".html", ".htm", ".tsx", ".ts", ".jsx", ".js", ".css", ".svg", ".json", ".md", ".txt", ".xml"}
for path in root.rglob("*"):
    if not path.is_file() or path.suffix.lower() not in extensions:
        continue
    try:
        content = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    updated = content
    for old, new in replacements:
        updated = updated.replace(old, new)
    if updated != content:
        path.write_text(updated, encoding="utf-8")
PYCASTEYEN

# CASTEYEN_CLUB_VERCEL_DOMAIN
# Keep canonical URLs, Open Graph metadata, structured data and sitemap aligned
# with the free Vercel hostname; no paid custom domain is being registered.
python3 - <<'PYDOMAIN'
from pathlib import Path
root = Path("newmod-web")
for path in root.rglob("*"):
    if not path.is_file() or path.suffix.lower() not in {".html", ".xml", ".json", ".txt"}:
        continue
    try:
        content = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    updated = content.replace("https://castey-club.vercel.app", "https://casteyen-club.vercel.app")
    if updated != content:
        path.write_text(updated, encoding="utf-8")
PYDOMAIN

# CASTEYEN_MOBILE_HIDE_TAGLINE
# Hide only the requested two-line tagline on mobile; preserve desktop layout.
python3 - <<'PYMOBILE'
from pathlib import Path
import re
p = Path("newmod-web/src/App.tsx")
s = p.read_text(encoding="utf-8")
phrase = re.compile(r"Clásicos contemporáneos\.[\s\S]{0,180}?Diseñados para durar\.", re.I)
m = phrase.search(s)
if not m:
    raise SystemExit("Requested mobile tagline not found; refusing to publish an unmodified build")
start, end = m.span()
# Find the nearest enclosing paragraph/div/span with the phrase inside.
opening = list(re.finditer(r"<(p|div|span)\b([^>]*)>", s[:start], re.I))
if not opening:
    raise SystemExit("Could not identify tagline wrapper")
tag = opening[-1]
tagname = tag.group(1)
closing = re.search(rf"</{tagname}\s*>", s[end:], re.I)
if not closing:
    raise SystemExit("Could not identify tagline wrapper closing tag")
if "mobile-hide-tagline" not in tag.group(2):
    attrs = tag.group(2)
    if re.search(r'\\bclassName=["\\'][^"\\']*["\\']', attrs):
        attrs = re.sub(r'(\\bclassName=["\\'])([^"\\']*)(["\\'])',
                       lambda m: m.group(1) + m.group(2) + " mobile-hide-tagline" + m.group(3),
                       attrs, count=1)
    else:
        attrs += ' className="mobile-hide-tagline"'
    replacement = f'<{tagname}{attrs}>'
    s = s[:tag.start()] + replacement + s[tag.end():]
p.write_text(s, encoding="utf-8")
PYMOBILE
cat >> newmod-web/src/styles.css <<'EOF'
@media(max-width:640px){.mobile-hide-tagline{display:none!important}}
EOF
