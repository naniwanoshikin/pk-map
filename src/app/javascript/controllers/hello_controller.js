import { Controller } from "@hotwired/stimulus"

export default class extends Controller {

  static targets = [
    // this: コントローラー全体の持ち物 / let(メソッドの中だけのメモ)の代わり
    // "helloWorld", // document.getElementById("hello_world")の代わり
    // this.helloWorldTarget としてこのファイルで使える
  ]

  // このHTML要素が画面（DOM）に配置された瞬間に自動で1回だけ実行
  connect() {
    this.element.textContent = "Hello World!"
  }
  disconnect() {
    // 画面から消える瞬間に自動実行
  }
}
