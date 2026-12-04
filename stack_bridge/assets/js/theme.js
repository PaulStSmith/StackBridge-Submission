// CSS follows system changes natively. The cookie also lets Phoenix render the
// saved override on the first response, before the deferred bundle loads.
const themes = new Set(["system", "light", "dark"])
const root = document.documentElement

/** Reflect the server-rendered preference in the selector after initial load or live navigation. */
function syncSelector() {
  const selector = document.getElementById("theme-selector")
  if (selector) selector.value = themes.has(root.dataset.theme) ? root.dataset.theme : "system"
}

/** Apply only supported appearance choices and persist them for the next HTML response. */
document.addEventListener("change", event => {
  if (event.target.id !== "theme-selector" || !themes.has(event.target.value)) return
  const theme = event.target.value
  root.dataset.theme = theme
  document.querySelector('meta[name="color-scheme"]').content = theme === "system" ? "light dark" : theme
  const secure = location.protocol === "https:" ? "; Secure" : ""
  // This is a non-sensitive preference cookie, readable by Phoenix before rendering.
  // The current page still changes if persistence is disabled by browser settings.
  document.cookie = `stackbridge_theme=${theme}; Path=/; Max-Age=31536000; SameSite=Lax${secure}`
})

syncSelector()
window.addEventListener("phx:page-loading-stop", syncSelector)
