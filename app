<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover" />
  <title>Lucky 50 — Offline PWA</title>

  <!-- PWA: iOS support -->
  <meta name="apple-mobile-web-app-capable" content="yes" />
  <meta name="apple-mobile-web-app-title" content="Lucky 50" />
  <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent" />
  <link rel="apple-touch-icon" href="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M/wHwAEiAKm3s4tXwAAAABJRU5ErkJggg==" />

  <!-- PWA: inline manifest via data URL -->
  <link rel="manifest" href='data:application/manifest+json,{
    "name":"Lucky 50",
    "short_name":"Lucky 50",
    "start_url":"./",
    "display":"standalone",
    "background_color":"%230b0f1e",
    "theme_color":"%23a0e3ff",
    "icons":[
      {"src":"data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M/wHwAEiAKm3s4tXwAAAABJRU5ErkJggg==","sizes":"192x192","type":"image/png","purpose":"any"},
      {"src":"data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M/wHwAEiAKm3s4tXwAAAABJRU5ErkJggg==","sizes":"512x512","type":"image/png","purpose":"any"}
    ]
  }' />

  <meta name="theme-color" content="#0b0f1e" />

  <style>
    :root{
      --bg1:#0b0f1e; --bg2:#1b2a4a; --bg3:#0e2238; --accent:#a0e3ff; --accent2:#8ef6b7; --text:#ffffff;
      --muted:#9fb3c8; --danger:#ff6b6b;
    }
    *{box-sizing:border-box}
    html,body{height:100%}
    body{
      margin:0; color:var(--text); background: linear-gradient(120deg,var(--bg1),var(--bg2),var(--bg3));
      background-size: 300% 300%;
      font-family: ui-sans-serif, system-ui, -apple-system, Segoe UI, Roboto, Helvetica, Arial, "Apple Color Emoji","Segoe UI Emoji";
      -webkit-font-smoothing: antialiased; text-rendering: optimizeLegibility;
      display:grid; place-items:center;
      overflow:hidden;
      animation: bgShift 12s ease-in-out infinite;
    }
    @media (prefers-reduced-motion: reduce){
      body{animation:none}
    }
    @keyframes bgShift{
      0%{background-position:0% 50%}
      50%{background-position:100% 50%}
      100%{background-position:0% 50%}
    }

    .app{
      width:min(100vw, 760px);
      height:100vh;
      display:grid; grid-template-rows: auto 1fr auto;
      padding: clamp(12px, 2.5vh, 24px);
      gap: clamp(10px, 2vh, 18px);
    }

    header{
      display:flex; align-items:center; justify-content:space-between; gap:10px;
    }
    .title{
      font-weight:700; letter-spacing:.3px;
      color:var(--accent);
      text-shadow: 0 0 8px color-mix(in oklab, var(--accent) 60%, transparent);
    }
    .btn{
      appearance:none; border:1px solid color-mix(in oklab,var(--accent) 25%, #fff 0%);
      background: radial-gradient(120% 120% at 50% 0%, color-mix(in oklab, #fff 5%, var(--bg2)) 0%, color-mix(in oklab, #000 8%, var(--bg1)) 100%);
      color:#fff; padding:.7rem 1rem; border-radius:12px; font-weight:600; cursor:pointer;
      transition: transform .12s ease, box-shadow .12s ease, border-color .2s ease;
      box-shadow: 0 6px 20px rgba(0,0,0,.25), inset 0 0 0 1px rgba(255,255,255,.05);
    }
    .btn:hover{transform: translateY(-1px)}
    .btn:active{transform: translateY(0)}
    .btn:disabled{opacity:.5; cursor:not-allowed}

    main{
      display:grid; grid-template-rows: 1fr auto; align-items:center; justify-items:center; gap:16px;
    }

    .tap-area{
      width:100%; height:100%;
      display:grid; place-items:center; border-radius:24px;
      outline:1px solid rgba(255,255,255,.08);
      backdrop-filter: blur(6px) saturate(120%);
      background: linear-gradient(180deg, rgba(255,255,255,.05), rgba(255,255,255,.02));
      box-shadow: inset 0 0 0 1px rgba(255,255,255,.06), 0 30px 60px rgba(0,0,0,.35);
      position:relative; overflow:hidden; user-select:none; touch-action: manipulation;
    }

    /* big number */
    .num{
      font-size: clamp(96px, 16vw, 200px);
      font-weight: 900; line-height: 1; letter-spacing:-.03em;
      color:#fff;
      filter: drop-shadow(0 12px 24px rgba(0,0,0,.45));
      text-shadow:
        0 0 24px color-mix(in oklab, var(--accent) 40%, transparent),
        0 0 48px color-mix(in oklab, var(--accent2) 25%, transparent);
      will-change: transform, opacity;
    }
    .num.reveal{
      animation: reveal .35s cubic-bezier(.2,.9,.2,1);
    }
    @keyframes reveal{
      0%{transform: scale(.85) translateY(8px); opacity:0}
      100%{transform: scale(1) translateY(0); opacity:1}
    }

    .hint{
      color:var(--muted); font-size:.95rem; text-align:center; opacity:.9;
    }

    /* 50-dot grid */
    .grid{
      display:grid; grid-template-columns: repeat(25, minmax(0, 1fr));
      gap: 6px; width:100%;
    }
    @media (max-width:420px){
      .grid{grid-template-columns: repeat(10, 1fr)}
    }
    .dot{
      width:100%; aspect-ratio:1/1; border-radius:50%;
      background: radial-gradient(120% 120% at 50% 20%, rgba(255,255,255,.15), rgba(255,255,255,.05));
      outline:1px solid rgba(255,255,255,.08);
      position:relative; overflow:hidden;
    }
    .dot::after{
      content:""; position:absolute; inset:0; border-radius:inherit; opacity:0; transform: scale(.6);
      background: radial-gradient(100% 100% at 50% 30%, color-mix(in oklab, var(--accent) 60%, transparent), color-mix(in oklab, var(--accent2) 60%, transparent));
      transition: opacity .25s ease, transform .25s ease;
      box-shadow: inset 0 0 12px rgba(255,255,255,.35);
    }
    .dot.filled::after{opacity:1; transform:scale(1)}

    /* Toast / final message */
    .toast{
      position:absolute; bottom:18px; left:50%; transform:translateX(-50%);
      color:#fff; background: rgba(0,0,0,.35); padding:.5rem .75rem; border-radius:999px; font-weight:600;
      border:1px solid rgba(255,255,255,.15); backdrop-filter: blur(6px);
      opacity:0; transition: opacity .25s ease;
    }
    .toast.show{opacity:1}

    /* Canvas (confetti) covers tap area */
    canvas#fx{position:absolute; inset:0; pointer-events:none}

    /* Accessibility helpers */
    .sr-only{position:absolute!important; width:1px; height:1px; padding:0; margin:-1px; overflow:hidden; clip:rect(0,0,1px,1px); white-space:nowrap; border:0;}

    /* Focus styles */
    .tap-area:focus-visible, .btn:focus-visible{
      outline: 2px solid var(--accent); outline-offset: 2px;
    }
  </style>
</head>
<body>
  <div class="app">
    <header>
      <h1 class="title">Lucky 50</h1>
      <div style="display:flex; gap:8px; align-items:center">
        <button id="reset" class="btn" aria-label="Reset and reshuffle numbers">Reset</button>
      </div>
    </header>

    <main>
      <div id="tap" class="tap-area" role="button" tabindex="0" aria-label="Tap to draw a number">
        <canvas id="fx" aria-hidden="true"></canvas>
        <div id="num" class="num" aria-hidden="true">–</div>
        <div id="live" class="sr-only" aria-live="polite" aria-atomic="true"></div>
        <div id="toast" class="toast" role="status" aria-live="polite">Tap anywhere to draw</div>
      </div>
      <div class="grid" id="grid" aria-hidden="true"></div>
      <p class="hint">Tap anywhere (or press Space/Enter) to draw. No repeats until all 50 are shown.</p>
    </main>

    <footer style="text-align:center; color:var(--muted); font-size:.85rem;">
      Offline-ready • Haptics on supported devices • Accessible contrast
    </footer>
  </div>

  <script>
    (() => {
      'use strict';

      /*** State & helpers ***/
      const NUM_MAX = 50;
      let order = [];
      let index = 0;
      let finished = false;

      const $ = sel => document.querySelector(sel);
      const tap = $('#tap');
      const numEl = $('#num');
      const live = $('#live');
      const grid = $('#grid');
      const resetBtn = $('#reset');
      const toast = $('#toast');
      const canvas = $('#fx');
      const ctx = canvas.getContext('2d', { alpha: true });

      // Build the 50-dot grid
      function buildGrid(){
        grid.innerHTML = '';
        for(let i=1;i<=NUM_MAX;i++){
          const d = document.createElement('div');
          d.className = 'dot';
          d.dataset.n = i;
          grid.appendChild(d);
        }
      }

      // Fisher-Yates shuffle
      function shuffledArray(n){
        const arr = Array.from({length:n}, (_,i)=>i+1);
        for(let i=n-1;i>0;i--){
          const j = Math.floor(Math.random() * (i+1));
          [arr[i], arr[j]] = [arr[j], arr[i]];
        }
        return arr;
      }

      // Vibration utility
      function vibrate(pattern){
        if (navigator.vibrate) {
          try { navigator.vibrate(pattern); } catch(e){}
        }
      }

      // Number reveal animation
      function reveal(n){
        numEl.textContent = n;
        // accessibility announcement
        live.textContent = `Number ${n}`;
        numEl.classList.remove('reveal');
        // Force reflow to restart animation
        void numEl.offsetWidth;
        numEl.classList.add('reveal');
      }

      // Mark progress dot
      function fillDot(n){
        const d = grid.querySelector(`.dot[data-n="${n}"]`);
        if (d) d.classList.add('filled');
      }

      // Toast
      let toastTimer;
      function showToast(msg, ms=1400){
        toast.textContent = msg;
        toast.classList.add('show');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(()=>toast.classList.remove('show'), ms);
      }

      /*** Confetti (lightweight, no libs) ***/
      const confetti = (() => {
        let particles = [];
        let rafId = null;
        let startTime = 0;
       
