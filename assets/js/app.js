(function () {
  "use strict";

  /* ---------------------------------------------------------------------
     Mobile nav toggle
     --------------------------------------------------------------------- */
  var navToggle = document.getElementById("navToggle");
  var mainNav = document.getElementById("mainNav");
  navToggle.addEventListener("click", function () {
    var open = mainNav.classList.toggle("is-open");
    navToggle.setAttribute("aria-expanded", open ? "true" : "false");
  });

  /* ---------------------------------------------------------------------
     "Disciplinas" dropdown
     --------------------------------------------------------------------- */
  var discDropdown = document.querySelector(".nav-dropdown");
  var discTrigger = document.getElementById("discTrigger");
  discTrigger.addEventListener("click", function (e) {
    e.stopPropagation();
    var open = discDropdown.classList.toggle("is-open");
    discTrigger.setAttribute("aria-expanded", open ? "true" : "false");
  });
  document.addEventListener("click", function (e) {
    if (!discDropdown.contains(e.target)) {
      discDropdown.classList.remove("is-open");
      discTrigger.setAttribute("aria-expanded", "false");
    }
  });

  /* ---------------------------------------------------------------------
     Router
     Hashes handled:
       #/                                        -> inicio
       #/sobre #/publicacoes #/contato           -> simple views
       #/disciplinas/analise-dados               -> course view, tab=ementa
       #/disciplinas/analise-dados/<tab>          -> course view, given tab
       #/disciplinas/analise-dados/materiais/<aula> -> course view, materiais tab, given aula
     --------------------------------------------------------------------- */
  var views = document.querySelectorAll(".view");
  var navLinks = document.querySelectorAll(".mainnav > a[data-route]");

  function showView(id) {
    views.forEach(function (v) { v.classList.toggle("is-active", v.id === id); });
  }

  function setCurrentNav(routeName) {
    navLinks.forEach(function (a) {
      a.classList.toggle("is-current", a.getAttribute("data-route") === routeName);
    });
  }

  function setCourseTab(tabName) {
    var tabs = document.querySelectorAll("#courseTabs .course-tab");
    var panels = document.querySelectorAll(".course-panel");
    var found = false;
    tabs.forEach(function (t) {
      var active = t.getAttribute("data-tab") === tabName;
      t.classList.toggle("is-active", active);
      if (active) found = true;
    });
    panels.forEach(function (p) {
      p.classList.toggle("is-active", p.getAttribute("data-panel") === tabName);
    });
    if (!found) {
      tabs[0].classList.add("is-active");
      panels.forEach(function (p) { p.classList.toggle("is-active", p.getAttribute("data-panel") === "ementa"); });
    }
  }

  function setAulaTab(aulaName) {
    var tabs = document.querySelectorAll("#aulaTabs .aula-tab");
    var panels = document.querySelectorAll(".aula-panel");
    tabs.forEach(function (t) {
      t.classList.toggle("is-active", t.getAttribute("data-aula") === aulaName);
    });
    panels.forEach(function (p) {
      p.classList.toggle("is-active", p.getAttribute("data-aula-panel") === aulaName);
    });
  }

  function route() {
    var hash = location.hash.replace(/^#\/?/, "");
    var segments = hash.split("/").filter(Boolean);

    if (segments[0] === "disciplinas" && segments[1] === "analise-dados") {
      showView("view-analise-dados");
      setCurrentNav("analise-dados");
      var tab = segments[2] || "ementa";
      setCourseTab(tab);
      if (tab === "materiais") {
        setAulaTab(segments[3] || "aula01");
      }
      window.scrollTo({ top: 0, behavior: "auto" });
      return;
    }

    var simple = { "": "inicio", "sobre": "sobre", "publicacoes": "publicacoes", "contato": "contato" };
    var route = simple.hasOwnProperty(segments[0] || "") ? (segments[0] || "") : "";
    var viewId = "view-" + (simple[route] || "inicio");
    showView(viewId);
    setCurrentNav(simple[route] || "inicio");
    window.scrollTo({ top: 0, behavior: "auto" });
  }

  window.addEventListener("hashchange", route);
  document.addEventListener("DOMContentLoaded", route);

  /* ---------------------------------------------------------------------
     Course tabs / aula tabs — click handlers update the hash (keeps
     deep links shareable) rather than mutating the DOM directly.
     --------------------------------------------------------------------- */
  document.addEventListener("click", function (e) {
    var tabBtn = e.target.closest(".course-tab");
    if (tabBtn) {
      var tab = tabBtn.getAttribute("data-tab");
      location.hash = "#/disciplinas/analise-dados/" + tab;
    }
    var aulaBtn = e.target.closest(".aula-tab");
    if (aulaBtn && !aulaBtn.disabled) {
      var aula = aulaBtn.getAttribute("data-aula");
      location.hash = "#/disciplinas/analise-dados/materiais/" + aula;
    }
  });

  /* ---------------------------------------------------------------------
     PCA hero graphic — 3D point cloud (PC1/PC2/PC3) rendered in SVG via
     manual rotation + orthographic projection. Drag (mouse or touch) to
     orbit; releases with a little momentum. Idle auto-rotation when no
     one is interacting, skipped under prefers-reduced-motion (dragging
     itself is still allowed, since it's user-initiated, not automatic).
     --------------------------------------------------------------------- */
  function buildPcaHero() {
    var host = document.getElementById("pcaHero");
    if (!host) return;
    var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

    var W = 400, H = 400, CX = W / 2, CY = H / 2, SCALE = 2.1, AXIS_LEN = 92;

    var groups = [
      { color: "#C9A24B", n: 10, center: [-30, 10, 10] },
      { color: "#7FA98C", n: 9, center: [25, -15, -8] },
      { color: "#EDE6D2", n: 8, center: [5, 28, -20] }
    ];
    var points = [];
    groups.forEach(function (grp) {
      for (var i = 0; i < grp.n; i++) {
        points.push({
          x: grp.center[0] + (Math.random() - 0.5) * 34,
          y: grp.center[1] + (Math.random() - 0.5) * 34,
          z: grp.center[2] + (Math.random() - 0.5) * 34,
          color: grp.color,
          rBase: 4 + Math.random() * 2
        });
      }
    });

    var svgNS = "http://www.w3.org/2000/svg";
    var svg = document.createElementNS(svgNS, "svg");
    svg.setAttribute("viewBox", "0 0 " + W + " " + H);
    svg.setAttribute("width", "100%");
    svg.setAttribute("height", "100%");
    host.appendChild(svg);

    // axes: PC1 (x), PC2 (y), PC3 (z)
    var axisDefs = [
      { vec: [1, 0, 0], label: "PC1" },
      { vec: [0, 1, 0], label: "PC2" },
      { vec: [0, 0, 1], label: "PC3" }
    ];
    var axisLines = axisDefs.map(function () {
      var l = document.createElementNS(svgNS, "line");
      l.setAttribute("stroke", "#3F6B54");
      l.setAttribute("stroke-width", "1");
      l.setAttribute("opacity", "0.55");
      svg.appendChild(l);
      return l;
    });
    var axisLabels = axisDefs.map(function (a) {
      var t = document.createElementNS(svgNS, "text");
      t.setAttribute("font-family", "IBM Plex Mono, monospace");
      t.setAttribute("font-size", "11");
      t.setAttribute("fill", "#A9BEAE");
      t.textContent = a.label;
      svg.appendChild(t);
      return t;
    });

    var circles = points.map(function (p) {
      var c = document.createElementNS(svgNS, "circle");
      c.setAttribute("fill", p.color);
      svg.appendChild(c);
      return c;
    });

    var angleY = 0.5;   // orbit left/right
    var angleX = -0.35; // orbit up/down

    function rotate(p) {
      // rotate around Y
      var cosY = Math.cos(angleY), sinY = Math.sin(angleY);
      var x1 = p[0] * cosY + p[2] * sinY;
      var z1 = -p[0] * sinY + p[2] * cosY;
      var y1 = p[1];
      // rotate around X
      var cosX = Math.cos(angleX), sinX = Math.sin(angleX);
      var y2 = y1 * cosX - z1 * sinX;
      var z2 = y1 * sinX + z1 * cosX;
      return [x1, y2, z2];
    }

    function render() {
      // points, depth-sorted so nearer ones draw on top
      var projected = points.map(function (p, i) {
        var r = rotate([p.x, p.y, p.z]);
        return { i: i, sx: CX + r[0] * SCALE, sy: CY - r[1] * SCALE, z: r[2], rBase: p.rBase };
      });
      projected.sort(function (a, b) { return a.z - b.z; });
      projected.forEach(function (pp) {
        var depthT = (pp.z + 40) / 80; // ~0..1
        depthT = Math.max(0, Math.min(1, depthT));
        var c = circles[pp.i];
        c.setAttribute("cx", pp.sx.toFixed(1));
        c.setAttribute("cy", pp.sy.toFixed(1));
        c.setAttribute("r", (pp.rBase * (0.7 + depthT * 0.6)).toFixed(1));
        c.setAttribute("opacity", (0.55 + depthT * 0.45).toFixed(2));
        svg.appendChild(c); // reorder for correct depth stacking
      });

      axisDefs.forEach(function (a, i) {
        var r = rotate([a.vec[0] * AXIS_LEN, a.vec[1] * AXIS_LEN, a.vec[2] * AXIS_LEN]);
        var ex = CX + r[0] * SCALE, ey = CY - r[1] * SCALE;
        axisLines[i].setAttribute("x1", CX); axisLines[i].setAttribute("y1", CY);
        axisLines[i].setAttribute("x2", ex.toFixed(1)); axisLines[i].setAttribute("y2", ey.toFixed(1));
        axisLabels[i].setAttribute("x", (ex + (r[0] >= 0 ? 6 : -26)).toFixed(1));
        axisLabels[i].setAttribute("y", ey.toFixed(1));
      });
    }

    // ---- interaction: drag to orbit, small momentum on release ----
    var dragging = false, lastX = 0, lastY = 0, velY = 0, velX = 0;

    function pointerPos(e) {
      if (e.touches && e.touches.length) return { x: e.touches[0].clientX, y: e.touches[0].clientY };
      return { x: e.clientX, y: e.clientY };
    }

    function onDown(e) {
      dragging = true;
      host.classList.add("is-dragging");
      var p = pointerPos(e);
      lastX = p.x; lastY = p.y;
      velX = 0; velY = 0;
    }
    function onMove(e) {
      if (!dragging) return;
      var p = pointerPos(e);
      var dx = p.x - lastX, dy = p.y - lastY;
      velY = dx * 0.006;
      velX = -dy * 0.006;
      angleY += velY;
      angleX = Math.max(-1.3, Math.min(1.3, angleX + velX));
      lastX = p.x; lastY = p.y;
      e.preventDefault();
    }
    function onUp() {
      dragging = false;
      host.classList.remove("is-dragging");
    }

    host.addEventListener("mousedown", onDown);
    window.addEventListener("mousemove", onMove);
    window.addEventListener("mouseup", onUp);
    host.addEventListener("touchstart", onDown, { passive: true });
    window.addEventListener("touchmove", onMove, { passive: false });
    window.addEventListener("touchend", onUp);

    function tick() {
      if (!dragging) {
        if (Math.abs(velY) > 0.0002 || Math.abs(velX) > 0.0002) {
          // momentum decay after release
          velY *= 0.94; velX *= 0.94;
          angleY += velY;
          angleX = Math.max(-1.3, Math.min(1.3, angleX + velX));
        } else if (!reduceMotion) {
          // gentle idle drift
          angleY += 0.0022;
        }
      }
      render();
      requestAnimationFrame(tick);
    }
    render();
    requestAnimationFrame(tick);
  }

  document.addEventListener("DOMContentLoaded", buildPcaHero);
})();
