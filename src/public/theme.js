// lu avant l'affichage pour éviter un éclair blanc
function lireTheme() { try { return localStorage.getItem("theme"); } catch { return null; } }
document.documentElement.dataset.theme = lireTheme() ?? "clair";
