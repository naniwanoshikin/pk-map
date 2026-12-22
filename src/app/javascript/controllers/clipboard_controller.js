import { Controller } from "@hotwired/stimulus"

// (posts/show)
export default class extends Controller {
  // HTML側から「コピーしたい文字」を受け取る設定
  static values = { content: String }

  // そのボタンが画面から消えるときにタイマーを片付ける（Turbo対策）
  disconnect() {
    clearTimeout(this.feedbackTimer)
  }

  copy(event) {
    // ボタンがリンクやフォームの中にあっても、ページ移動などを防ぐ
    event.preventDefault()

    // ブラウザの一時メモ帳（クリップボード）に文字を書き込む
    navigator.clipboard.writeText(this.contentValue).then(() => {
      // this.element: ボタン <button data-controller="clipboard"...>
      this.showFeedback(this.element)
    })
  }

  // ボタンを押した直後に「コピー完了」と伝える演出
  showFeedback(button) {
    const originalHTML = button.innerHTML
    button.innerHTML = '<i class="fas fa-copy"></i> コピー完了'
    button.disabled = true

    // すでにタイマーが動いていたらリセットする
    clearTimeout(this.feedbackTimer)

    // 2秒後に元のボタン表示に戻す
    this.feedbackTimer = setTimeout(() => {
      button.innerHTML = originalHTML
      button.disabled = false
    }, 2000)
  }
}
