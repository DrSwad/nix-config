window.quteScrollFocus = (step) => {
  const MARK = "quteScrollFocus";

  const isScrollable = (el) => {
    const s = getComputedStyle(el);
    const y = el.scrollHeight > el.clientHeight + 1 && /auto|scroll|overlay/.test(s.overflowY);
    const x = el.scrollWidth > el.clientWidth + 1 && /auto|scroll|overlay/.test(s.overflowX);
    return x || y;
  };
  const isVisible = (el) => {
    const r = el.getBoundingClientRect();
    return r.width > 0 && r.height > 0 && r.bottom > 0 && r.right > 0 &&
      r.top < innerHeight && r.left < innerWidth;
  };

  const root = document.scrollingElement || document.documentElement;
  const els = [...document.body.querySelectorAll("*")]
    .filter((el) => el !== root && isScrollable(el) && isVisible(el));

  const prev = document.querySelector("[data-qute-scroll-focus]");
  const idx = prev ? els.indexOf(prev) : -1;
  if (prev) {
    const [outline, offset] = JSON.parse(prev.dataset[MARK]);
    prev.style.outline = outline;
    prev.style.outlineOffset = offset;
    delete prev.dataset[MARK];
  }

  const i = idx === -1 ? (step > 0 ? 0 : els.length - 1) : idx + step;
  const next = els[i];
  // Focusing the root (not just blur) resets Chromium's keyboard-scroll target.
  const target = next || root;
  if (!target.hasAttribute("tabindex")) target.tabIndex = -1;
  target.focus({ preventScroll: true });

  if (next) {
    next.dataset[MARK] = JSON.stringify([next.style.outline, next.style.outlineOffset]);
    next.style.outline = "2px solid #ff9e3b";
    next.style.outlineOffset = "-2px";
  }
};
