// Show the result in the window that opened this tab, then close the tab.
export default function() {
  let target
  try {
    target = window.opener?.document.getElementById(this.getAttribute("target"))
  } catch {
    return
  }

  if (!target) return

  target.insertAdjacentHTML("beforeend", this.templateElement.innerHTML)
  window.close()
}
