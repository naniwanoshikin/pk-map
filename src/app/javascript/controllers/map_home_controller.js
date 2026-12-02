import { Controller } from "@hotwired/stimulus"

export default class extends Controller {

  // 検索① ターゲット
  static targets = ["canvas", "autocomplete", "feedUpdater"]

  // 型変換 HTMLの data-map-home-xxx-value から自動的に型変換
  static values = {
    userLat: Number,
    userLng: Number,
    userAddress: String,
    apiKey: String,
    feeds: Array
  }

  connect() {
    // this.feedMarkers = [] // フィードのピンを管理する配列
    this.initMapOnLoad()
  }
  // this: コントローラー全体の持ち物 / let(メソッドの中だけのメモ)の代わり
  // this.element: <div id='pkmap'>のこと
  // Google Maps API のロード完了を待って初期化
  initMapOnLoad() {
    if (typeof window.google === 'undefined' || !window.google.maps || !window.google.maps.marker) {
      setTimeout(() => this.initMapOnLoad(), 100)
      return
    }
    // 地図初期化
    this.initMap()
    // console.log('Places API (New)')
  }

  initMap() {
    // console.log('home 地図初期化');
    // (home_pages/home_map)_data-map-home-xxx-value
    // static values の値を取得 (this.userLatValue のようにアクセス)
    // 自身の住所
    const userLat = this.userLatValue || 0
    const userLng = this.userLngValue || 0
    const user_LatLng = { lat: userLat, lng: userLng }
    const userAddress = this.userAddressValue
    const feeds = this.feedsValue

    // ⚠️ 座標が正常に取得できない場合
    if (isNaN(userLat) || isNaN(userLng) || (userLat === 0 && userLng === 0)) {
      console.warn("警告: 自身の座標が取得できません")
      return;
    }

    // 最新フィードの住所を判定
    let latest_feed_address = null
    if (feeds && feeds.length > 0) {
      const feedLat = parseFloat(feeds[0].latitude)
      const feedLng = parseFloat(feeds[0].longitude)
      // 緯度経度が有効な数値（NaNでない）場合
      if (!isNaN(feedLat) && !isNaN(feedLng)) {
        latest_feed_address = { lat: feedLat, lng: feedLng }
      }
    }

    // 右側: グローバル(Google が用意したスクリプト)
    // 左側: ローカルで使える短い「あだ名」をつけた 設計図 分割代入
    // {地図, 吹き出し}
    const { Map, InfoWindow } = google.maps
    // {ピン, デザイン}
    const { AdvancedMarkerElement, PinElement } = google.maps.marker

    // 地図の生成 中心位置を表示
    this.map = new Map(this.canvasTarget, {
      // 最新フィード なければあなた自身の住所
      center: latest_feed_address || user_LatLng,
      zoom: 12,
      mapTypeControl: false, // 地図|写真
      streetViewControl: false, // ストリートビューマーク
      mapId: 'DEMO_MAP_ID', // AdvancedMarkerElement に必要
      // mapTypeId: 'hybrid', // 航空写真とか..
    })

    // ピン要素のデザイン グリーン
    const pinGreen = new PinElement({
      background: "#34A853", // マップ公式の鮮やか緑
      borderColor: "#137333", // 枠線のディープグリーン
      glyphColor: "#ffffff",  // ピンの中央のドット色
    })

    // 自分の住所マーカー
    const userMarker = new AdvancedMarkerElement({
      map: this.map,
      position: user_LatLng,
      title: "自身の位置",
      content: pinGreen,
      gmpClickable: true, // gmp-click を機能させる為
    })

    // 吹き出しの生成 実物(インスタンス)
    this.infowindow = new InfoWindow()

    // ★ ピンを並べる（初回表示）
    this.renderFeedMarkers()

    // 自分のピンをクリックしたとき
    userMarker.addEventListener('gmp-click', (event) => {
      // 他のフィードのクリックイベントと衝突・相殺を防ぐ
      event.stopPropagation();
      if (this.matchedFeed) {
        // 吹き出しを表示
        this.openBalloon(userMarker, this.matchedFeed)
      } else {
        // 投稿データがまだ無い場合、current_user から住所を表示（クラッシュを防止）
        this.infowindow.setContent(`
          <div class="infowindow">
            <span>${userAddress}</span>
            ${this.streetViewImgTag(user_LatLng.lat, user_LatLng.lng)}
          </div>
        `)
        // 吹き出しを表示
        this.infowindow.open({ anchor: userMarker, map: this.map })
      }
    })
  }

  // ★ ピンだけを並べ替えるメソッド（地図は作り直さない）
  renderFeedMarkers() {
    // 地図の描画が遅いため初回はここで終了
    if (!this.map) return
    // console.log('---ピンを更新---')
    // 前回のピンが箱に入っていたら、全部片付ける
    if (this.feedMarkers) {
      this.feedMarkers.forEach(marker => { marker.map = null })
    }
    // 立てたピンをしまっておく箱
    this.feedMarkers = []
    // 自分の住所と一致するフィードを控えておくメモ
    this.matchedFeed = null

    const feeds = this.feedsValue || []
    const userAddress = this.userAddressValue
    const { AdvancedMarkerElement } = google.maps.marker

    // （新しいピンを並べる）
    feeds.forEach(feed => {
      // 自身の位置と全く同じ座標(住所)のフィードを1つメモ
      if (feed.address === userAddress) {
        this.matchedFeed = feed
        return
      }
      console.log(feed.address)
      // 自身の住所とフィードが違っている場合、
      const feedLat = parseFloat(feed.latitude)
      const feedLng = parseFloat(feed.longitude)

      if (isNaN(feedLat) || isNaN(feedLng)) {
        console.warn(`${feed.address} (feedID ${feed.id}) の座標が不正で表示できません`)
        return
      }
      const targetMarker = new AdvancedMarkerElement({
        map: this.map,
        position: { lat: feedLat, lng: feedLng },
        title: feed.address,
        gmpClickable: true,
      })
      // 作ったピンを箱にしまっておく
      this.feedMarkers.push(targetMarker)

      targetMarker.addEventListener('gmp-click', (event) => {
        event.stopPropagation();
        // 吹き出しを表示
        this.openBalloon(targetMarker, feed)
      })
    })
  }


  // ★ (shared/feed_paginate)_更新時 「ピンの入れ替え」実行
  feedUpdaterTargetConnected(element) {
    this.feedsValue = JSON.parse(element.dataset.feeds || "[]")
    // console.log('ピンの更新')
    // ピンの入れ替え（既存のピンを消して新しい feeds のピンに更新）
    this.renderFeedMarkers()
  }

  // ★ 1. 候補から場所が選択されたとき
  // (home_login)_(gmp-select)
  async handlePlaceSelect(event) {
    // 候補選択が動いたフラグを立てる（Enterキーとの二重実行防止）
    this.isSelectingFromList = true

    // 1. 選択された候補(placePrediction)をPlaceオブジェクトに変換
    const place = event.placePrediction.toPlace()
    // 2. 座標と名前をGoogleからAPIにリクエスト（課金最小化）
    await place.fetchFields({
      fields: ["location", "displayName"]
    });
    if (place.location) {
      this.moveMapAndSetMarker(place.location, place.displayName)
    }
    // 少し待ってからフラグを戻す
    setTimeout(() => { this.isSelectingFromList = false; }, 300)
  }

  // ★ 2. 候補リストから選ばず、Enterキーを押したとき
  handleEnterSearch(event) {
    // 検索フォームのEnterキーによる暴発リロードを防止
    event.preventDefault()

    // 候補リストから選んだ直後のEnterならスキップ（二重検索の防止）
    setTimeout(() => {
      if (this.isSelectingFromList) return
      this.searchByText()
    }, 100)
  }


  // ★ 3. 入力テキストから直接検索 Places API (New)
  async searchByText() {
    if (!this.hasAutocompleteTarget) return

    // <gmp-place-autocomplete> の入力値
    const query = this.autocompleteTarget.value?.trim()
    // 空文字や1文字だけの誤爆Enterでは通信しない（節約）
    if (!query || query.length < 2) return

    try {
      console.log(query)
      // Googleマップと同じ高精度なテキスト検索を実行
      const { places } = await google.maps.places.Place.searchByText({
        textQuery: query,
        fields: ["location", "displayName"],
        region: "jp",
        maxResultCount: 1
      })

      if (places?.[0]?.location) {
        this.moveMapAndSetMarker(places[0].location, places[0].displayName)
      } else {
        alert("該当する場所が見つかりませんでした。候補から選択してみてください。")
      }
    } catch (error) {
      console.error("テキスト検索エラー:", error)
    }
  }

  // ★ 4. 地図の移動 + ピン立て 共通
  moveMapAndSetMarker(location, title) {
    if (!this.map) return
    // 選択された位置へスムース移動＆ズーム
    this.map.panTo(location)
    this.map.setZoom(15)

    // 4. 既存の検索ピンがあれば消してから新しく立てる
    if (this.searchMarker) {
      this.searchMarker.map = null
    }
    this.searchMarker = new google.maps.marker.AdvancedMarkerElement({
      map: this.map,
      position: location,
      title: title
    })
  }


  // 吹き出し表示 共通
  openBalloon(targetMarker, feedData) {
    console.log(feedData.address + 'ピン')
    this.infowindow.setContent(`
      <div class="infowindow">
        <a href="/posts/${feedData.id}">${feedData.address}</a>
        ${this.streetViewImgTag(feedData.latitude, feedData.longitude)}
      </div>
    `);
    // 表示
    this.infowindow.open({
      anchor: targetMarker,
      map: this.map,
    });
  }

  // Street View画像のHTMLを作る共通部品
  streetViewImgTag(lat, lng) {
    return `<img src="https://maps.googleapis.com/maps/api/streetview?size=640x480&heading=160&fov=120&location=${lat},${lng}&key=${this.apiKeyValue}" loading="lazy">`
  }
}
