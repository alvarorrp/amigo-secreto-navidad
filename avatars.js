// Personajes navideños originales (SVG animado, mismo estilo para todos).
// Cada uno comparte: cabeza redonda, ojos ovalados con brillo, mejillas rosadas,
// sombra y un accesorio navideño. Las clases .ab .eyes .wig .hat .tip se animan con CSS.
(function () {
  const INK = '#211d2b';
  let G = 0; // id único de gradiente por dibujo
  const eyes = (y = 64, dx = 11, r = 1) =>
    `<g class="eyes"><ellipse cx="${60 - dx}" cy="${y}" rx="${4.3 * r}" ry="${5.4 * r}" fill="${INK}"/><ellipse cx="${60 + dx}" cy="${y}" rx="${4.3 * r}" ry="${5.4 * r}" fill="${INK}"/>` +
    `<circle cx="${61.6 - dx}" cy="${y - 2.2}" r="${1.7 * r}" fill="#fff"/><circle cx="${61.6 + dx}" cy="${y - 2.2}" r="${1.7 * r}" fill="#fff"/></g>`;
  const cheeks = (y = 73, dx = 19) =>
    `<ellipse cx="${60 - dx}" cy="${y}" rx="5.5" ry="3.3" fill="#ff7a8a" opacity=".55"/><ellipse cx="${60 + dx}" cy="${y}" rx="5.5" ry="3.3" fill="#ff7a8a" opacity=".55"/>`;
  const mouth = (y = 76, c = INK) => `<path d="M55.5 ${y}q4.5 4.6 9 0" stroke="${c}" stroke-width="2.4" fill="none" stroke-linecap="round"/>`;
  const shadow = `<ellipse class="shd" cx="60" cy="116" rx="30" ry="3.6" fill="#000" opacity=".25"/>`;
  // Luz de estudio: brillo arriba a la izquierda, sombra suave abajo a la derecha (efecto volumen/3D)
  const vol = (cx, cy, r, ry) => `<ellipse cx="${cx}" cy="${cy}" rx="${r}" ry="${ry || r}" fill="url(#v${G})" pointer-events="none"/>`;
  const body = (c, extra = '') => `<ellipse cx="60" cy="104" rx="27" ry="14" fill="${c}"/>${vol(60, 104, 27, 14)}${extra}`;
  const head = (c, shade) => `<circle cx="60" cy="64" r="31" fill="${c}"/>` +
    `<path d="M33 78a31 31 0 0 0 54 0a31 29 0 0 1-54 0z" fill="${shade || '#000'}" opacity="${shade ? 1 : .08}"/>` +
    vol(60, 64, 31) +
    `<ellipse cx="45" cy="45" rx="8" ry="4.5" fill="#fff" opacity=".5" transform="rotate(-35 45 45)"/><circle cx="38" cy="54" r="2" fill="#fff" opacity=".45"/>`;
  const santa = (c = '#e5383b', band = '#fff8ec', pom = '#fff8ec', y = 41) =>
    `<g class="hat"><path d="M32 ${y}C34 ${y - 30} 70 ${y - 40} 93 ${y - 15}L101 ${y - 3}C92 ${y - 11} 86 ${y - 10} 88 ${y}Z" fill="${c}"/>` +
    `<path d="M40 ${y - 16}C52 ${y - 30} 72 ${y - 30} 86 ${y - 18}" stroke="#fff" stroke-width="3" opacity=".18" fill="none" stroke-linecap="round"/>` +
    `<rect x="28" y="${y - 5}" width="64" height="12" rx="6" fill="${band}"/><circle class="tip" cx="101" cy="${y - 3}" r="6.5" fill="${pom}"/></g>`;
  const scarf = (c, s = '#fff8ec') =>
    `<path d="M35 90q25 11 50 0v9q-25 11-50 0z" fill="${c}"/><path d="M45 94.5v8M55 96v8M65 96v8M75 94.5v8" stroke="${s}" stroke-width="2.5" opacity=".7"/>` +
    `<path class="tip" d="M70 97l8 18h-12z" fill="${c}"/>`;

  const A = [
    { id: 'copo', name: 'Copo', svg: () =>
      body('#fff8ec') + head('#fff8ec', '#e9e2d4') +
      `<circle cx="40" cy="38" r="6" fill="#fff8ec"/><circle cx="80" cy="38" r="6" fill="#fff8ec"/>` +
      `<ellipse cx="60" cy="68" rx="21" ry="16" fill="#9fc6d8"/>` + eyes(65) + cheeks(75, 21) +
      `<path d="M53 75q7 7 14 0z" fill="${INK}"/><path d="M56 75.5l2 3 2-3M61 75.5l2 3 2-3" fill="#fff"/>` +
      santa() + scarf('#1d6b52') },
    { id: 'reno', name: 'Canela', svg: () =>
      `<g class="wig"><path d="M44 38q-6-16-18-22M33 26q-10-2-14 4M38 32q-12 4-14 10M76 38q6-16 18-22M87 26q10-2 14 4M82 32q12 4 14 10" stroke="#6b4423" stroke-width="5" stroke-linecap="round" fill="none"/>` +
      `<ellipse cx="28" cy="55" rx="11" ry="5.5" fill="#8f5530" transform="rotate(-25 28 55)"/><ellipse cx="92" cy="55" rx="11" ry="5.5" fill="#8f5530" transform="rotate(25 92 55)"/></g>` +
      body('#a86b3c', `<ellipse cx="60" cy="108" rx="14" ry="8" fill="#ecd2ad"/>`) + head('#a86b3c') +
      `<ellipse cx="60" cy="77" rx="15" ry="10.5" fill="#ecd2ad"/><ellipse cx="60" cy="71.5" rx="6" ry="4.3" fill="#3b2417"/><circle cx="58" cy="70.5" r="1.5" fill="#fff" opacity=".6"/>` +
      eyes(60) + cheeks(70, 22) + mouth(80) + scarf('#e5383b') },
    { id: 'pingu', name: 'Témpano', svg: () =>
      `<ellipse cx="34" cy="104" rx="6" ry="11" fill="#1a2538" transform="rotate(25 34 104)"/><ellipse cx="86" cy="104" rx="6" ry="11" fill="#1a2538" transform="rotate(-25 86 104)"/>` +
      body('#24324a', `<ellipse cx="60" cy="108" rx="17" ry="10" fill="#fff"/>`) + head('#24324a') +
      `<path d="M60 52c-7-9-27-6-25 12 2 14 12 21 25 21s23-7 25-21c2-18-18-21-25-12z" fill="#fff"/>` +
      eyes(64, 10) + cheeks(73, 17) + `<path d="M54 71.5h12l-6 7z" fill="#ff9f1c"/>` + santa('#2fa37a') },
    { id: 'nieves', name: 'Nieves', svg: () =>
      body('#f4f7fb', `<circle cx="60" cy="100" r="2.6" fill="${INK}"/><circle cx="60" cy="108" r="2.6" fill="${INK}"/>`) + head('#f4f7fb', '#d6e4f0') +
      eyes(62) + cheeks(72, 20) + `<path d="M60 69l19 3.5-19 4.5z" fill="#ff8c2b"/>` +
      `<circle cx="51" cy="80" r="1.7" fill="${INK}"/><circle cx="56" cy="82.5" r="1.7" fill="${INK}"/><circle cx="62" cy="83" r="1.7" fill="${INK}"/><circle cx="68" cy="81" r="1.7" fill="${INK}"/>` +
      `<g class="hat"><rect x="39" y="14" width="42" height="24" rx="4" fill="#26222f"/><rect x="31" y="35" width="58" height="8" rx="4" fill="#26222f"/><rect x="39" y="29" width="42" height="6" fill="#e5383b"/>` +
      `<g class="tip"><ellipse cx="76" cy="29" rx="5" ry="3" fill="#2fa37a" transform="rotate(-30 76 29)"/><ellipse cx="83" cy="29" rx="5" ry="3" fill="#2fa37a" transform="rotate(30 83 29)"/><circle cx="79" cy="31" r="2.6" fill="#e5383b"/></g></g>` +
      scarf('#e5383b') },
    { id: 'polo', name: 'Polo', svg: () =>
      `<g class="wig"><circle cx="36" cy="40" r="9.5" fill="#f3efe6"/><circle cx="36" cy="40" r="4.8" fill="#e3d2bd"/><circle cx="84" cy="40" r="9.5" fill="#f3efe6"/><circle cx="84" cy="40" r="4.8" fill="#e3d2bd"/></g>` +
      body('#f3efe6') + head('#f3efe6', '#e2dbcd') +
      `<ellipse cx="60" cy="76" rx="13" ry="9.5" fill="#fffdf8"/><ellipse cx="60" cy="71.5" rx="4.8" ry="3.4" fill="${INK}"/>` +
      eyes(61) + cheeks(72, 20) + mouth(78) +
      `<g class="hat"><path d="M31 47a29 27 0 0 1 58 0z" fill="#4aa3df"/><rect x="29" y="42" width="62" height="9" rx="4.5" fill="#fff8ec"/><path d="M40 34l4 6M50 28l3 7M60 26v7M70 28l-3 7M80 34l-4 6" stroke="#fff" stroke-width="2.5" opacity=".45" stroke-linecap="round"/><circle class="tip" cx="60" cy="18" r="7" fill="#fff8ec"/></g>` +
      scarf('#4aa3df') },
    { id: 'michi', name: 'Michi', svg: () =>
      `<g class="wig"><path d="M32 48l3-27 20 15z" fill="#f2a65a"/><path d="M36 42l2-13 10 8z" fill="#ffb3c1"/><path d="M88 48l-3-27-20 15z" fill="#f2a65a"/><path d="M84 42l-2-13-10 8z" fill="#ffb3c1"/></g>` +
      body('#f2a65a', `<ellipse cx="60" cy="108" rx="13" ry="8" fill="#fff3e3"/>`) + head('#f2a65a') +
      `<path d="M55 36v9M60 34v11M65 36v9" stroke="#d9823a" stroke-width="3.2" stroke-linecap="round"/>` +
      `<ellipse cx="60" cy="76" rx="11" ry="7.5" fill="#fff3e3"/><path d="M56.5 71.5h7l-3.5 3.5z" fill="#ff7a8a"/>` +
      `<path d="M38 72h-12M38 77l-11 3M82 72h12M82 77l11 3" stroke="${INK}" stroke-width="1.4" opacity=".5" stroke-linecap="round"/>` +
      eyes(63) + cheeks(72, 20) + mouth(77) +
      `<path d="M46 91l14 6-14 6z" fill="#e5383b"/><path d="M74 91l-14 6 14 6z" fill="#e5383b"/><circle class="tip" cx="60" cy="98" r="4" fill="#f6c453"/>` },
    { id: 'zuri', name: 'Zuri', svg: () =>
      `<g class="wig"><path d="M30 50l2-32 24 18z" fill="#e8742f"/><path d="M33 30l-1-12 9 7z" fill="#3b2417"/><path d="M90 50l-2-32-24 18z" fill="#e8742f"/><path d="M87 30l1-12-9 7z" fill="#3b2417"/></g>` +
      body('#e8742f', `<ellipse cx="60" cy="108" rx="13" ry="8" fill="#fff3e3"/>`) + head('#e8742f') +
      `<path d="M29 66c10 4 21 15 31 15s21-11 31-15c-2 16-14 27-31 27S31 82 29 66z" fill="#fff3e3"/><circle cx="60" cy="79" r="3.6" fill="${INK}"/>` +
      eyes(64) + cheeks(76, 21) + `<path d="M56 84q4 3 8 0" stroke="${INK}" stroke-width="2.2" fill="none" stroke-linecap="round"/>` + scarf('#2fa37a') },
    { id: 'elfi', name: 'Elfi', svg: () =>
      `<g class="wig"><path d="M31 62L12 50l18 20z" fill="#f6c9a0"/><path d="M89 62l19-12-18 20z" fill="#f6c9a0"/></g>` +
      body('#2fa37a', `<path d="M36 94l6 7 6-7 6 7 6-7 6 7 6-7 6 7 6-7" stroke="#e5383b" stroke-width="5" fill="none" stroke-linejoin="round"/>`) + head('#f6c9a0', '#efb98c') +
      `<circle cx="47" cy="74" r="1.2" fill="#c27a4a"/><circle cx="44" cy="71" r="1.2" fill="#c27a4a"/><circle cx="73" cy="74" r="1.2" fill="#c27a4a"/><circle cx="76" cy="71" r="1.2" fill="#c27a4a"/>` +
      eyes(64) + cheeks(73, 21) + mouth(77) + santa('#2fa37a', '#e5383b', '#f6c453') },
    { id: 'jengi', name: 'Jengi', svg: () =>
      body('#c98544', `<circle cx="60" cy="99" r="3.2" fill="#e5383b"/><circle cx="60" cy="108" r="3.2" fill="#2fa37a"/>`) + head('#c98544', '#b5733a') +
      `<circle cx="60" cy="64" r="25.5" fill="none" stroke="#fff8ec" stroke-width="2.6" stroke-dasharray="6 5" stroke-linecap="round"/>` +
      eyes(61) + cheeks(71, 17) + mouth(75, '#fff8ec') +
      `<path d="M47 90l13 6-13 6zM73 90l-13 6 13 6z" fill="#e5383b"/><circle class="tip" cx="60" cy="96" r="3.5" fill="#f6c453"/>` +
      `<g class="hat"><path d="M44 36q16-12 32 0" stroke="#fff8ec" stroke-width="4" fill="none" stroke-linecap="round"/></g>` },
    { id: 'lulo', name: 'Lulo', svg: () =>
      `<g class="wig"><path d="M34 44l-6-20 18 12z" fill="#7a5c50"/><path d="M86 44l6-20-18 12z" fill="#7a5c50"/></g>` +
      body('#8d6e63', `<path d="M50 100q5 4 10 0q5 4 10 0M53 107q4 3 7 0q4 3 7 0" stroke="#f5e6d3" stroke-width="2.2" fill="none" stroke-linecap="round"/>`) + head('#8d6e63') +
      `<circle cx="47.5" cy="63" r="12.5" fill="#f5e6d3"/><circle cx="72.5" cy="63" r="12.5" fill="#f5e6d3"/>` +
      eyes(63, 12.5, 1.25) + cheeks(78, 22) + `<path d="M55.5 71h9l-4.5 8z" fill="#f6c453"/>` + scarf('#e5383b') },
    { id: 'toby', name: 'Toby', svg: () =>
      body('#e0b07a', `<ellipse cx="60" cy="108" rx="13" ry="8" fill="#fff3e3"/>`) + head('#e0b07a') +
      `<g class="wig"><path d="M33 44c-13 4-15 28-7 36 7 3 12-9 12-20z" fill="#8a5a35"/><path d="M87 44c13 4 15 28 7 36-7 3-12-9-12-20z" fill="#8a5a35"/></g>` +
      `<ellipse cx="60" cy="77" rx="13" ry="9.5" fill="#fff3e3"/><ellipse cx="60" cy="71.5" rx="5.5" ry="4" fill="${INK}"/>` +
      eyes(61) + cheeks(72, 18) + mouth(78) + `<path d="M57 80.5q3 6 6 0z" fill="#ff7a8a"/>` +
      `<path d="M37 90q23 9 46 0v7q-23 9-46 0z" fill="#e5383b"/><circle class="tip" cx="60" cy="100" r="4.2" fill="#f6c453"/>` + santa() },
    { id: 'dino', name: 'Dino', svg: () =>
      `<g class="wig"><path d="M42 38l5-12 6 9 7-12 7 12 6-9 5 12z" fill="#f6c453"/></g>` +
      body('#6cc070', `<ellipse cx="60" cy="108" rx="14" ry="8" fill="#c9eaa8"/>`) + head('#6cc070', '#5aa95e') +
      `<ellipse cx="60" cy="77" rx="16" ry="9" fill="#c9eaa8"/><circle cx="55" cy="73" r="1.4" fill="${INK}"/><circle cx="65" cy="73" r="1.4" fill="${INK}"/>` +
      eyes(60) + cheeks(70, 22) + mouth(79) + `<path d="M56.5 80l1.5 3 1.5-3M60.5 80l1.5 3 1.5-3" fill="#fff"/>` + scarf('#e5383b') },
  ];
  const byId = Object.fromEntries(A.map(a => [a.id, a]));
  window.AVATARS = A.map(a => ({ id: a.id, name: a.name }));
  window.avatarSVG = (id, cls = '') => {
    const a = byId[id];
    if (!a) return `<svg viewBox="0 0 120 120" class="avsvg q ${cls}" aria-hidden="true">${shadow}<g class="ab"><circle cx="60" cy="64" r="31" fill="#ffffff1f" stroke="#fff8ec" stroke-width="3" stroke-dasharray="7 6"/><text x="60" y="76" text-anchor="middle" font-family="Fredoka,sans-serif" font-weight="700" font-size="34" fill="#fff8ec">?</text></g></svg>`;
    G++;
    const defs = `<defs><radialGradient id="v${G}" cx="36%" cy="30%" r="78%"><stop offset="0" stop-color="#fff" stop-opacity=".38"/><stop offset=".28" stop-color="#fff" stop-opacity="0"/><stop offset=".7" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".3"/></radialGradient></defs>`;
    return `<svg viewBox="0 0 120 120" class="avsvg ${cls}" role="img" aria-label="${a.name}">${defs}${shadow}<g class="ab">${a.svg()}</g></svg>`;
  };
  window.avatarName = id => (byId[id] || {}).name || '';
})();
