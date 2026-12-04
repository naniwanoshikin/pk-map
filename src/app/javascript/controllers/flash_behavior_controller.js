import { Controller } from "@hotwired/stimulus"
// (layouts/_flash) (login/out, reviews, posts)
// (reviews/destroy.turbo_stream.erb)
export default class extends Controller {
  // このHTML要素が画面（DOM）に配置された瞬間に自動で1回だけ実行
  connect() {
    this.duration = 8000 // 8秒で自動消去
    this.startTimer()

    // (layouts/_flash) <div data-controller> を、
    // フワッと出現させる （is-visible）
    requestAnimationFrame(() => {
      this.element.classList.add('is-visible')
    })
  }

  // 画面から消える瞬間に自動実行（タイマーの漏れ防止）
  disconnect() {
    // console.log('clearTimeout');
    clearTimeout(this.autoDeleteTimer)
    clearTimeout(this.fadeOutTimer)
  }

  startTimer() {
    // ?秒後に自動実行
    this.autoDeleteTimer = setTimeout(() => {
      this.close()
    }, this.duration)
  }

  // [×] ボタンが押されたときに実行 (layouts/flash)_action
  close() {
    // console.log("[x]を押しました");
    this.element.classList.remove('is-visible') // 表示スイッチをオフ
    clearTimeout(this.autoDeleteTimer) // タイマーをキャンセル

    this.fadeOutTimer = setTimeout(() => {
      // console.log("0.5秒後にHTMLから削除");
      this.element.remove()
    }, 500) // 実行時間
  }
}
