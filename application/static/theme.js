(function () {
  'use strict';
  var root = document.documentElement;
  var key = 'faith-connect-theme';
  var saved;
  try { saved = localStorage.getItem(key); } catch (e) {}
  var mode = saved === 'dark' || saved === 'light' ? saved :
    (window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
  root.setAttribute('data-theme', mode);
  document.addEventListener('DOMContentLoaded', function () {
    var toggle = document.querySelector('.theme-toggle');
    var menu = document.querySelector('.menu-toggle');
    var sidebar = document.getElementById('sidebar');
    function updateTheme() {
      root.setAttribute('data-theme', mode);
      if (!toggle) return;
      var dark = mode === 'dark';
      toggle.setAttribute('aria-pressed', String(dark));
      toggle.setAttribute('aria-label', dark ? 'Switch to light mode' : 'Switch to dark mode');
      toggle.querySelector('.theme-symbol').textContent = dark ? '☀' : '☾';
      toggle.querySelector('.theme-label').textContent = dark ? 'Light mode' : 'Dark mode';
    }
    if (toggle) {
      toggle.hidden = false;
      updateTheme();
      toggle.addEventListener('click', function () {
        mode = mode === 'dark' ? 'light' : 'dark';
        try { localStorage.setItem(key, mode); } catch (e) {}
        updateTheme();
      });
    }
    if (menu && sidebar) {
      menu.hidden = false;
      root.classList.add('nav-enhanced');
      function setMenu(open) {
        sidebar.classList.toggle('is-open', open);
        menu.setAttribute('aria-expanded', String(open));
      }
      menu.addEventListener('click', function () { setMenu(!sidebar.classList.contains('is-open')); });
      document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && sidebar.classList.contains('is-open')) { setMenu(false); menu.focus(); }
      });
      sidebar.querySelectorAll('nav a').forEach(function (a) {
        a.addEventListener('click', function () { setMenu(false); });
      });
    }
  });
}());
