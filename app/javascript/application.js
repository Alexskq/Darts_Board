// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

const hideSplashscreen = () => {
  const splash = document.getElementById("splashscreen")
  if (!splash) return

  if (sessionStorage.getItem("splashscreen_shown") === "true") {
    splash.remove()
    return
  }

  sessionStorage.setItem("splashscreen_shown", "true")

  window.setTimeout(() => {
    splash.classList.add("splashscreen--hide")
  }, 1600)

  window.setTimeout(() => {
    splash.remove()
  }, 2400)
}

const setupHomeModal = () => {
  const body = document.body
  if (!body || body.dataset.page !== "home") return

  const modal = document.getElementById("home-modal")
  if (!modal) return

  const storageKey = "home_modal_dismissed"
  if (localStorage.getItem(storageKey) === "true") return

  modal.classList.remove("hidden")

  const closeButtons = modal.querySelectorAll("[data-modal-close]")
  const dismissForever = modal.querySelector("[data-modal-dismiss-forever]")

  closeButtons.forEach((button) => {
    button.addEventListener("click", () => {
      modal.classList.add("hidden")
    })
  })

  if (dismissForever) {
    dismissForever.addEventListener("click", () => {
      localStorage.setItem(storageKey, "true")
      modal.classList.add("hidden")
    })
  }
}

document.addEventListener("turbo:load", () => {
  hideSplashscreen()
  setupHomeModal()
})

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("/service-worker")
  })
}
