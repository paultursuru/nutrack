import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tabToday", "tabLast3Days", "tabLast30Days", "tabTodayButton", "tabLast3DaysButton", "tabLast30DaysButton"]
  static classes = ["active", "inactive"]

  static values = {
    tabs: { type: Array, default: ["tabToday", "tabLast3Days", "tabLast30Days"] }
  }

  connect() {
    this.showTabToday()
  }

  showTabToday() { this.#switchTo("tabToday") }
  showTabLast3Days() { this.#switchTo("tabLast3Days") }
  showTabLast30Days() { this.#switchTo("tabLast30Days") }

  #switchTo(activeTab) {
    this.tabsValue.forEach((tab) => {
      const panel = this[`${tab}Target`]
      const button = this[`${tab}ButtonTarget`]

      if (tab === activeTab) {
        panel.classList.remove("hidden")
        this.#activateButton(button)
      } else {
        panel.classList.add("hidden")
        this.#deactivateButton(button)
      }
    })
  }

  #activateButton(button) {
    button.classList.remove(...this.inactiveClasses)
    button.classList.add(...this.activeClasses)
  }

  #deactivateButton(button) {
    button.classList.remove(...this.activeClasses)
    button.classList.add(...this.inactiveClasses)
  }
}
