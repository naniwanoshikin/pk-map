import { Controller } from "@hotwired/stimulus"

// (users/index) data-controller="debounce-search"
// 入力が止まってから指定ミリ秒後にフォームを自動送信
export default class extends Controller {
  static targets = ["input"]
  // 待ち時間 0.3秒
  static values = { delay: { type: Number, default: 300 } }

  connect() {
    this.timeout = null
  }
  disconnect() {
    clearTimeout(this.timeout)
  }
  // 検索欄に1文字打ち込むたびに呼ばれる処理
  search() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.element.requestSubmit() // 0.3秒止まったら送信！
    }, this.delayValue)
  }
  // [×] ボタンを押したときに呼ばれる処理
  clear() {
    clearTimeout(this.timeout)
    this.inputTarget.value = ''
    this.inputTarget.focus()
    this.element.requestSubmit()
  }
}
