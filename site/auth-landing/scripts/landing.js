(function () {
  // Sticky header elevation on scroll
  var header = document.getElementById("site-header");
  if (header) {
    window.addEventListener(
      "scroll",
      function () {
        header.classList.toggle("is-scrolled", window.scrollY > 8);
      },
      { passive: true },
    );
  }

  // Interactive Phone Showcase Carousel
  var gallery = document.querySelector("[data-gallery]");
  if (gallery) {
    var track = gallery.querySelector(".gallery-track");
    var slides = gallery.querySelectorAll(".gallery-slide");
    var prev = gallery.querySelector(".gallery-prev");
    var next = gallery.querySelector(".gallery-next");
    var pillsHost = gallery.querySelector(".gallery-pills");
    var captionEl = gallery.querySelector(".gallery-caption");
    var index = 0;
    var count = slides.length;

    slides.forEach(function (slide, i) {
      var pill = document.createElement("button");
      pill.type = "button";
      pill.className = "gallery-pill";
      pill.setAttribute("role", "tab");
      pill.textContent = slide.getAttribute("data-label") || "Screen " + (i + 1);
      pill.addEventListener("click", function () {
        go(i);
      });
      if (pillsHost) pillsHost.appendChild(pill);
    });

    var pills = pillsHost ? pillsHost.querySelectorAll(".gallery-pill") : [];

    function go(i) {
      index = (i + count) % count;
      if (track) track.style.transform = "translateX(-" + index * 100 + "%)";
      pills.forEach(function (pill, j) {
        pill.setAttribute("aria-selected", j === index ? "true" : "false");
      });
      if (captionEl) captionEl.textContent = slides[index].getAttribute("data-caption") || "";
    }

    if (prev) prev.addEventListener("click", function () { go(index - 1); });
    if (next) next.addEventListener("click", function () { go(index + 1); });

    gallery.addEventListener("keydown", function (e) {
      if (e.key === "ArrowLeft") {
        e.preventDefault();
        go(index - 1);
      } else if (e.key === "ArrowRight") {
        e.preventDefault();
        go(index + 1);
      }
    });

    var touchStartX = null;
    gallery.addEventListener("touchstart", function (e) {
      touchStartX = e.changedTouches[0].clientX;
    }, { passive: true });
    gallery.addEventListener("touchend", function (e) {
      if (touchStartX == null) return;
      var dx = e.changedTouches[0].clientX - touchStartX;
      if (Math.abs(dx) > 40) go(dx < 0 ? index + 1 : index - 1);
      touchStartX = null;
    }, { passive: true });

    go(0);
  }

  // Interactive Living Dawn Landscape Canvas (mirrors iOS SunriseLandscape.swift)
  var canvas = document.getElementById("dawn-canvas");
  if (!canvas) return;
  var ctx = canvas.getContext("2d");
  if (!ctx) return;

  var pillEl = document.getElementById("atmosphere-pill");
  var descEl = document.getElementById("atmosphere-desc");
  var moodBtns = document.querySelectorAll(".mood-btn");
  var currentMood = "dawnLocked";
  var reduceMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  var MOODS = {
    dawnLocked: {
      pill: "Active gate · Dawn",
      desc: "During your protected window, the sun waits softly at the ridge. Complete your goal and the morning opens into bright clear light.",
      sky: ["#94b5d1", "#e3c9bd", "#facc9e", "#ffe3b3"],
      sunX: 0.56, sunY: 0.54, sunR: 0.12,
      sunCore: "#fffbe0", sunGlow: "rgba(255, 202, 117, 0.58)",
      farTop: "#9994a6", farBase: "#c7a699",
      mist: "rgba(255, 230, 199, 0.52)",
      midTop: "#57756e", midBase: "#406159",
      near: "#1f4236",
      water: ["#f5cc9e", "#a3abb0", "#4d6e6b"],
      shimmer: "#fff2c7",
      bird: "rgba(44, 52, 50, 0.65)",
      isNight: false,
    },
    morningUnlocked: {
      pill: "Goal complete · Morning",
      desc: "Once your morning goal is done, the sun climbs over the alpine ridge and your day opens cleanly—no noise left behind.",
      sky: ["#6badd9", "#abd4e6", "#f2e3bd", "#fff0c7"],
      sunX: 0.56, sunY: 0.32, sunR: 0.115,
      sunCore: "#fffde8", sunGlow: "rgba(255, 224, 140, 0.62)",
      farTop: "#7da1ad", farBase: "#a8bfb8",
      mist: "rgba(250, 242, 219, 0.48)",
      midTop: "#427869", midBase: "#306152",
      near: "#1a4536",
      water: ["#ebe0c2", "#78adbd", "#387078"],
      shimmer: "#fff8d6",
      bird: "rgba(26, 56, 50, 0.62)",
      isNight: false,
    },
    twilightInactive: {
      pill: "Resting · Outside window",
      desc: "Outside your morning window, the lake rests under a crescent moon and starlit sky while all your apps stay freely unlocked.",
      sky: ["#141c36", "#242e4f", "#3d4266", "#61597a"],
      sunX: 0.64, sunY: 0.27, sunR: 0.095,
      sunCore: "#faf5db", sunGlow: "rgba(189, 204, 242, 0.38)",
      farTop: "#29304d", farBase: "#383b57",
      mist: "rgba(143, 148, 189, 0.32)",
      midTop: "#1c263b", midBase: "#141c2e",
      near: "#0d141f",
      water: ["#4a4d6e", "#262e47", "#141a2e"],
      shimmer: "#e6ebff",
      bird: "rgba(255, 255, 255, 0.4)",
      isNight: true,
    },
  };

  moodBtns.forEach(function (btn) {
    btn.addEventListener("click", function () {
      var m = btn.getAttribute("data-mood");
      if (!MOODS[m]) return;
      currentMood = m;
      moodBtns.forEach(function (b) {
        var active = b === btn;
        b.classList.toggle("active", active);
        b.setAttribute("aria-selected", active ? "true" : "false");
      });
      if (pillEl) pillEl.textContent = MOODS[m].pill;
      if (descEl) descEl.textContent = MOODS[m].desc;
      if (reduceMotion) draw(4.2);
    });
  });

  function resize() {
    var dpr = Math.min(window.devicePixelRatio || 1, 2);
    var rect = canvas.getBoundingClientRect();
    canvas.width = Math.max(1, Math.floor(rect.width * dpr));
    canvas.height = Math.max(1, Math.floor(rect.height * dpr));
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  function interpY(fx, pts) {
    if (fx <= pts[0][0]) return pts[0][1];
    if (fx >= pts[pts.length - 1][0]) return pts[pts.length - 1][1];
    for (var i = 1; i < pts.length; i++) {
      if (fx <= pts[i][0]) {
        var t = (fx - pts[i - 1][0]) / (pts[i][0] - pts[i - 1][0]);
        return pts[i - 1][1] + (pts[i][1] - pts[i - 1][1]) * t;
      }
    }
    return pts[pts.length - 1][1];
  }

  function drawConifer(x, groundY, treeH, seed) {
    var baseHalfW = treeH * 0.24;
    var lean = ((seed % 5) - 2) * 0.5;
    var tiers = 4 + (seed % 2);
    ctx.moveTo(x + lean, groundY - treeH);
    for (var t = 1; t <= tiers; t++) {
      var p = t / tiers;
      var bY = groundY - treeH * (1 - p * 0.9);
      var bW = baseHalfW * (0.28 + 0.78 * p);
      ctx.quadraticCurveTo(x + bW * 0.58 + lean * (1 - p), bY - treeH * 0.035, x + bW + lean * (1 - p), bY);
      ctx.lineTo(x + bW * (t === tiers ? 0.44 : 0.54), bY + treeH * 0.042);
    }
    ctx.lineTo(x + baseHalfW * 0.16, groundY);
    ctx.lineTo(x - baseHalfW * 0.16, groundY);
    for (var t2 = tiers; t2 >= 1; t2--) {
      var p2 = t2 / tiers;
      var bY2 = groundY - treeH * (1 - p2 * 0.9);
      var bW2 = baseHalfW * (0.28 + 0.78 * p2);
      ctx.lineTo(x - bW2 * (t2 === tiers ? 0.44 : 0.54), bY2 + treeH * 0.042);
      ctx.quadraticCurveTo(x - bW2 * 0.74 + lean * (1 - p2), bY2 + treeH * 0.042, x - bW2 + lean * (1 - p2), bY2);
    }
    ctx.closePath();
  }

  function draw(time) {
    var rect = canvas.getBoundingClientRect();
    var w = rect.width;
    var h = rect.height;
    if (w < 2 || h < 2) return;
    var p = MOODS[currentMood];
    var waterY = h * 0.66;
    var sunX = w * p.sunX;
    var sunY = h * p.sunY;

    // 1. Sky
    var skyGrad = ctx.createLinearGradient(0, 0, 0, waterY);
    skyGrad.addColorStop(0, p.sky[0]);
    skyGrad.addColorStop(0.42, p.sky[1]);
    skyGrad.addColorStop(0.76, p.sky[2]);
    skyGrad.addColorStop(1, p.sky[3]);
    ctx.fillStyle = skyGrad;
    ctx.fillRect(0, 0, w, waterY + 2);

    // 2. Sun or Crescent Moon + Stars
    if (p.isNight) {
      var stars = [[0.09,0.34,1.2],[0.18,0.44,1.0],[0.29,0.28,1.4],[0.39,0.18,1.1],[0.48,0.24,1.0],[0.54,0.14,1.3],[0.76,0.36,1.2],[0.86,0.42,1.0],[0.92,0.32,1.2]];
      stars.forEach(function (s, idx) {
        var tw = 0.45 + 0.55 * (0.5 + 0.5 * Math.sin(time * 1.4 + idx));
        ctx.fillStyle = "rgba(255,255,255," + (tw * 0.85).toFixed(2) + ")";
        ctx.beginPath();
        ctx.arc(w * s[0], waterY * s[1], s[2], 0, Math.PI * 2);
        ctx.fill();
      });
      var mR = h * p.sunR;
      var mGlow = ctx.createRadialGradient(sunX, sunY, mR * 0.4, sunX, sunY, mR * 3.4);
      mGlow.addColorStop(0, p.sunGlow);
      mGlow.addColorStop(1, "rgba(189,204,242,0)");
      ctx.fillStyle = mGlow;
      ctx.beginPath();
      ctx.arc(sunX, sunY, mR * 3.4, 0, Math.PI * 2);
      ctx.fill();

      // Clean offscreen crescent moon
      var off = document.createElement("canvas");
      off.width = Math.ceil(mR * 3);
      off.height = Math.ceil(mR * 3);
      var octx = off.getContext("2d");
      var cx = off.width / 2, cy = off.height / 2;
      octx.fillStyle = p.sunCore;
      octx.beginPath();
      octx.arc(cx, cy, mR, 0, Math.PI * 2);
      octx.fill();
      octx.globalCompositeOperation = "destination-out";
      octx.beginPath();
      octx.arc(cx - mR * 0.42, cy - mR * 0.24, mR * 0.9, 0, Math.PI * 2);
      octx.fill();
      ctx.drawImage(off, sunX - cx, sunY - cy);
    } else {
      var pulse = 1 + 0.04 * Math.sin(time * 0.9);
      var halo = ctx.createRadialGradient(sunX, sunY, h * 0.05, sunX, sunY, h * 0.78 * pulse);
      halo.addColorStop(0, p.sunGlow);
      halo.addColorStop(0.45, "rgba(255,210,130,0.18)");
      halo.addColorStop(1, "rgba(255,210,130,0)");
      ctx.fillStyle = halo;
      ctx.beginPath();
      ctx.arc(sunX, sunY, h * 0.78 * pulse, 0, Math.PI * 2);
      ctx.fill();

      ctx.fillStyle = p.sunCore;
      ctx.beginPath();
      ctx.arc(sunX, sunY, h * p.sunR, 0, Math.PI * 2);
      ctx.fill();
    }

    // 3. Far Alpine Ridge
    var farPeaks = [[0, waterY - h*0.15],[0.1, waterY - h*0.24],[0.18, waterY - h*0.20],[0.30, waterY - h*0.31],[0.42, waterY - h*0.20],[0.52, waterY - h*0.23],[0.64, waterY - h*0.14],[0.76, waterY - h*0.19],[0.86, waterY - h*0.28],[0.95, waterY - h*0.21],[1, waterY - h*0.17]];
    var farGrad = ctx.createLinearGradient(0, waterY - h * 0.32, 0, waterY);
    farGrad.addColorStop(0, p.farTop);
    farGrad.addColorStop(1, p.farBase);
    ctx.fillStyle = farGrad;
    ctx.beginPath();
    ctx.moveTo(0, farPeaks[0][1]);
    for (var i = 1; i < farPeaks.length; i++) ctx.lineTo(w * farPeaks[i][0], farPeaks[i][1]);
    ctx.lineTo(w, waterY + 4);
    ctx.lineTo(0, waterY + 4);
    ctx.closePath();
    ctx.fill();

    // 4. Valley Mist
    var mistGrad = ctx.createLinearGradient(0, waterY - h * 0.18, 0, waterY + 4);
    mistGrad.addColorStop(0, "rgba(255,255,255,0)");
    mistGrad.addColorStop(0.55, p.mist);
    mistGrad.addColorStop(1, "rgba(255,255,255,0)");
    ctx.fillStyle = mistGrad;
    ctx.fillRect(0, waterY - h * 0.18, w, h * 0.2);

    // 5. Midground Boreal Foothills
    var midPts = [[0, waterY - h*0.12],[0.15, waterY - h*0.17],[0.30, waterY - h*0.10],[0.46, waterY - h*0.13],[0.62, waterY - h*0.05],[0.78, waterY - h*0.08],[0.90, waterY - h*0.15],[1, waterY - h*0.12]];
    var midGrad = ctx.createLinearGradient(0, waterY - h * 0.18, 0, waterY);
    midGrad.addColorStop(0, p.midTop);
    midGrad.addColorStop(1, p.midBase);
    ctx.fillStyle = midGrad;
    ctx.beginPath();
    ctx.moveTo(0, midPts[0][1]);
    for (var j = 1; j < midPts.length; j++) {
      var mx = w * (midPts[j - 1][0] + midPts[j][0]) * 0.5;
      var my = (midPts[j - 1][1] + midPts[j][1]) * 0.5;
      ctx.quadraticCurveTo(w * midPts[j - 1][0], midPts[j - 1][1], mx, my);
    }
    ctx.lineTo(w, midPts[midPts.length - 1][1]);
    ctx.lineTo(w, waterY + 4);
    ctx.lineTo(0, waterY + 4);
    ctx.closePath();
    ctx.fill();

    // 6. Near Forested Shoreline + Conifers
    var leftBank = [[0, waterY - h*0.11],[0.12, waterY - h*0.08],[0.26, waterY - h*0.03],[0.40, waterY + 1]];
    var rightBank = [[0.68, waterY + 1],[0.80, waterY - h*0.03],[0.92, waterY - h*0.09],[1, waterY - h*0.11]];
    ctx.fillStyle = p.near;
    ctx.beginPath();
    [leftBank, rightBank].forEach(function (bank) {
      ctx.moveTo(w * bank[0][0], bank[0][1]);
      for (var k = 1; k < bank.length; k++) ctx.lineTo(w * bank[k][0], bank[k][1]);
      ctx.lineTo(w * bank[bank.length - 1][0], waterY + 2);
      ctx.lineTo(w * bank[0][0], waterY + 2);
      ctx.closePath();
    });
    var trees = [
      [0.02,0.12,7],[0.045,0.09,13],[0.07,0.14,23],[0.095,0.10,31],[0.125,0.12,41],[0.155,0.085,47],[0.185,0.095,53],[0.22,0.07,67],[0.26,0.05,79],
      [0.76,0.045,17],[0.79,0.065,29],[0.825,0.085,43],[0.855,0.11,59],[0.885,0.08,71],[0.915,0.125,89],[0.945,0.095,97],[0.975,0.12,103]
    ];
    trees.forEach(function (tr) {
      var bank = tr[0] < 0.5 ? leftBank : rightBank;
      drawConifer(w * tr[0], interpY(tr[0], bank) + 3, h * tr[1], tr[2]);
    });
    ctx.fill();

    // 7. Lake Water + Full-Width Radial Glow + Broken Shimmer
    var lakeH = h - waterY;
    var wGrad = ctx.createLinearGradient(0, waterY, 0, h);
    wGrad.addColorStop(0, p.water[0]);
    wGrad.addColorStop(0.45, p.water[1]);
    wGrad.addColorStop(1, p.water[2]);
    ctx.fillStyle = wGrad;
    ctx.fillRect(0, waterY, w, lakeH);

    ctx.save();
    ctx.beginPath();
    ctx.rect(0, waterY, w, lakeH);
    ctx.clip();
    var wGlow = ctx.createRadialGradient(sunX, waterY + lakeH * 0.08, 2, sunX, waterY + lakeH * 0.08, lakeH * 1.45);
    wGlow.addColorStop(0, p.isNight ? "rgba(230,235,255,0.34)" : "rgba(255,245,205,0.38)");
    wGlow.addColorStop(0.48, p.isNight ? "rgba(230,235,255,0.10)" : "rgba(255,245,205,0.12)");
    wGlow.addColorStop(1, "rgba(255,245,205,0)");
    ctx.fillStyle = wGlow;
    ctx.fillRect(0, waterY, w, lakeH);

    var bands = 14;
    for (var b = 0; b < bands; b++) {
      var t = b / (bands - 1);
      var y = waterY + 3 + Math.pow(t, 1.6) * (lakeH - 6);
      var maxSpan = w * (0.04 + Math.pow(t, 1.3) * 0.16);
      var sub = b < 4 ? 2 : 3;
      for (var g = 0; g < sub; g++) {
        var seed = b * 17 + g * 29;
        var wave = Math.sin(time * 1.7 + seed * 0.43);
        var spread = (g - (sub - 1) / 2) * maxSpan * 0.34;
        var jx = wave * 5 * (0.35 + t * 0.75);
        var gw = maxSpan * (0.28 + 0.24 * (0.5 + 0.5 * Math.cos(time + seed))) * (g === 1 ? 1.15 : 0.8);
        var gh = Math.max(1, 1.1 + t * 1.8);
        var alpha = (0.58 - t * 0.34) * (0.65 + 0.35 * (0.5 + 0.5 * wave));
        ctx.fillStyle = p.shimmer;
        ctx.globalAlpha = Math.max(0.05, alpha);
        ctx.beginPath();
        ctx.roundRect(sunX + spread + jx - gw / 2, y + (g % 2) * 1.2, gw, gh, gh / 2);
        ctx.fill();
      }
    }
    ctx.restore();

    // 8. Gliding Birds
    if (!p.isNight) {
      ctx.strokeStyle = p.bird;
      ctx.lineCap = "round";
      [[0.29, 0.34, 8, 0], [0.35, 0.39, 5.5, 1.3], [0.24, 0.39, 4.8, 2.5]].forEach(function (bd) {
        var bx = w * bd[0] + Math.sin(time * 0.42 + bd[3]) * 8;
        var by = h * bd[1] + Math.cos(time * 0.55 + bd[3]) * 2.5;
        var flap = Math.sin(time * 2.6 + bd[3]) * bd[2] * 0.16;
        ctx.lineWidth = Math.max(1.2, bd[2] * 0.18);
        ctx.beginPath();
        ctx.moveTo(bx - bd[2], by + flap);
        ctx.quadraticCurveTo(bx - bd[2] * 0.42, by - bd[2] * 0.22 + flap * 0.4, bx, by + bd[2] * 0.26);
        ctx.quadraticCurveTo(bx + bd[2] * 0.42, by - bd[2] * 0.22 + flap * 0.4, bx + bd[2], by + flap);
        ctx.stroke();
      });
    }
  }

  resize();
  window.addEventListener("resize", function () {
    resize();
    if (reduceMotion) draw(4.2);
  });

  if (reduceMotion) {
    draw(4.2);
  } else {
    var start = performance.now();
    function tick(now) {
      draw((now - start) / 1000);
      requestAnimationFrame(tick);
    }
    requestAnimationFrame(tick);
  }
})();
