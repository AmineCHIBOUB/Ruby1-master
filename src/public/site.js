document.addEventListener("click", (e) => {
  const bouton = e.target.closest("button");
  if (bouton?.dataset.confirmer && !bouton.accepte) { e.preventDefault(); confirmer(bouton); }
  if (bouton && "themeBascule" in bouton.dataset) {
    const suivant = document.documentElement.dataset.theme === "sombre" ? "clair" : "sombre";
    document.documentElement.dataset.theme = suivant;
    try { localStorage.setItem("theme", suivant); } catch { /* navigation privée */ }
  }
});

// Demande confirmation avant une suppression
function confirmer(bouton) {
  const creer = (balise, proprietes) => Object.assign(document.createElement(balise), proprietes);
  const dialogue = creer("dialog", {});
  const non = creer("button", { className: "bouton", textContent: "Garder" });
  const oui = creer("button", { className: "bouton danger", textContent: bouton.dataset.bouton });
  const actions = creer("div", { className: "actions" });
  actions.append(non, oui);
  dialogue.append(creer("p", { textContent: bouton.dataset.confirmer }), actions);
  dialogue.addEventListener("close", () => dialogue.remove());
  non.addEventListener("click", () => dialogue.close());
  oui.addEventListener("click", () => { dialogue.close(); bouton.accepte = true; bouton.form.requestSubmit(bouton); });
  document.body.append(dialogue);
  dialogue.showModal();
}

// Le fichier choisi part tout de suite
document.querySelectorAll("[data-envoi]").forEach((champ) => champ.addEventListener("change", () => champ.form.requestSubmit()));

// Survol de la courbe : la mesure la plus proche du pointeur
document.querySelectorAll("[data-courbe]").forEach((figure) => {
  const svg = figure.querySelector("svg");
  const bulle = figure.querySelector(".bulle");
  const points = [...svg.querySelectorAll("circle")];
  let actif;
  const quitter = () => { actif?.classList.remove("actif"); actif = null; bulle.hidden = true; };
  svg.addEventListener("pointermove", (e) => {
    const x = new DOMPoint(e.clientX, e.clientY).matrixTransform(svg.getScreenCTM().inverse()).x;
    const proche = points.reduce((a, b) => (Math.abs(b.cx.baseVal.value - x) < Math.abs(a.cx.baseVal.value - x) ? b : a));
    if (proche === actif) return;
    quitter();
    actif = proche;
    actif.classList.add("actif");
    bulle.textContent = actif.dataset.texte;
    bulle.hidden = false;
    const cadre = figure.getBoundingClientRect();
    const point = actif.getBoundingClientRect();
    const moitie = bulle.offsetWidth / 2;
    bulle.style.left = `${Math.min(cadre.width - moitie, Math.max(moitie, point.x - cadre.x))}px`;
    bulle.style.top = `${point.y - cadre.y}px`;
  });
  svg.addEventListener("pointerleave", quitter);
});
