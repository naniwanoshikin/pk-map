import { Controller } from "@hotwired/stimulus"
// (login/out, reviews, posts) (reviews/destroy.turbo_stream.erb)
export default class extends Controller {
  connect() {
    this.duration = 8000
    this.startTimer()
    // (layouts/_flash)_<div data-controller="flash-behavior">
    requestAnimationFrame(() => {
      // フワッと出現させる
      this.element.classList.add('is-visible')
    })
  }

  disconnect() {
    // console.log('タイマーをキャンセル&戻るボタンでの再表示防止');
    clearTimeout(this.autoDeleteTimer)
    clearTimeout(this.fadeOutTimer)
    this.element.remove()
  }

  startTimer() {
    // 8秒後に自動消去
    this.autoDeleteTimer = setTimeout(() => {
      this.close()
    }, this.duration)
  }

  // [×] ボタンが押されたときに実行
  close() {
    this.element.classList.remove('is-visible') // 表示スイッチをオフ
    clearTimeout(this.autoDeleteTimer)

    this.fadeOutTimer = setTimeout(() => {
      // console.log("[x]を押してから0.5秒後に削除");
      this.element.remove()
    }, 500)
  }
}
