import { Controller } from "@hotwired/stimulus"

export default class extends Controller {

  // [地図(div id='pkmap'), 検索, ピン更新(shared/feed), 現在へジャンプボタン]
  static targets = ["canvas", "autocomplete", "feedUpdater", "currentLocationBtn"]

  // 型変換 HTMLの data-map-home-xxx-value から自動的に型変換
  static values = {
    userLat: Number,
    userLng: Number,
    userAddress: String,
    apiKey: String,
    feeds: Array
  }
  connect() {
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
    this.initMap()
  }

  initMap() {
    // console.log('地図初期化');
    // (home_login)_data-map-home-xxx-value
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

    // console.log('Places API (New)')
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
    // 現在地へジャンプボタンの配置場所
    if (this.hasCurrentLocationBtnTarget) {
      this.map.controls[google.maps.ControlPosition.RIGHT_BOTTOM].push(this.currentLocationBtnTarget)
    }
  }

  // ★ ピンだけを並べ替えるメソッド
  renderFeedMarkers() {
    // 地図の描画が遅いため初回はここで終了
    if (!this.map) return
    // console.log('---ピン更新---')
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
      // 新しいピン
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

  // ★ (shared/feed_paginate)_更新時
  feedUpdaterTargetConnected(element) {
    this.feedsValue = JSON.parse(element.dataset.feeds || "[]")
    // console.log('ピンの入れ替え') // （既存のピンを消して新しい feeds のピンに更新）
    this.renderFeedMarkers()
  }

  // ★ 1. 場所: 候補リストから選択されたとき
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

  // ★ 2. 候補リストから選ばず、Enterキーを押したとき (home_login)
  handleEnterSearch(event) {
    // 検索フォームのEnterキーによる暴発リロードを防止
    event.preventDefault()

    // 候補リストから選んだ直後のEnterならスキップ（二重検索の防止）
    setTimeout(() => {
      if (this.isSelectingFromList) return
      this.searchByText()
    }, 100)
  }


  // ★ 直接入力して検索 Places API (New)
  async searchByText() {
    if (!this.hasAutocompleteTarget) return

    // <gmp-place-autocomplete> の入力値
    const query = this.autocompleteTarget.value?.trim()
    // 2文字未満、または直前と同じ検索ワードの連続Enter実行では通信しない（節約）
    if (!query || query.length < 2 || this.lastSearchQuery === query) return

    try {
      console.log(query)
      // Googleマップと同じ高精度なテキスト検索を実行
      const { places } = await google.maps.places.Place.searchByText({
        textQuery: query,
        fields: ["location", "displayName"],
        region: "jp",
        maxResultCount: 1
      })

      const targetPlace = places?.[0]
      if (!targetPlace?.location) {
        alert("該当する場所が見つかりませんでした。候補から選択してみてください。")
        return
      }
      // 検索に成功したワードをメモしておく
      this.lastSearchQuery = query
      // 地図を移動+ピン立て
      this.moveMapAndSetMarker(targetPlace.location, targetPlace.displayName)
    } catch (error) {
      console.error("テキスト検索エラー:", error)
    }
  }

  // ★ 現在地へジャンプ（ブラウザ標準GPS機能のみ使用・API課金ゼロ）
  moveToCurrentLocation(event) {
    if (!navigator.geolocation) {
      alert('お使いのブラウザは現在地の取得に対応していません')
      return
    }

    // 押されたボタン
    const button = event.currentTarget
    const originalHtml = button.innerHTML
    // ボタンを読み込み中表示に切り替える
    button.disabled = true
    button.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> 現在地を取得中...'

    // ボタンを元の表示に戻す関数 成功失敗関わらず
    const resetButton = () => {
      button.disabled = false
      button.innerHTML = originalHtml
    }

    navigator.geolocation.getCurrentPosition(
      (position) => {
        // 箱も地図本体も揃っていなければ何もしない（Turbo対策）
        if (!this.hasCanvasTarget || !this.map) return

        const currentLocation = {
          lat: position.coords.latitude,
          lng: position.coords.longitude
        }

        // 地図を移動してピンを立てるメソッド
        this.moveMapAndSetMarker(currentLocation, '現在地')

        resetButton()
      },
      (error) => {
        console.warn('現在地取得エラー:', error.code, error.message)
        if (error.code === 1) {
          alert('位置情報の利用がブロックされています。位置情報を「許可」してください。')
        } else if (error.code === 2) {
          alert('現在地を特定できませんでした。Wi-Fiがオンになっているか、OSの位置情報サービスがオンか確認してください。')
        } else if (error.code === 3) {
          alert('現在地の取得がタイムアウトしました。もう一度お試しください。')
        } else {
          alert('現在地を取得できませんでした。')
        }
        resetButton()
      },
      {
        enableHighAccuracy: true, // できるだけ正確な位置を取る
        timeout: 10000            // 10秒待ってダメなら諦める
      }
    )
  }

  // ★ 地図を移動 + ピン立てメソッド
  moveMapAndSetMarker(location, title) {
    if (!this.map) return

    // GoogleのLatLngオブジェクト(.lat())と通常のオブジェクト(.lat)のどちらでも数値を取り出す
    const nextLat = typeof location.lat === 'function' ? location.lat() : location.lat
    const nextLng = typeof location.lng === 'function' ? location.lng() : location.lng

    // 直前の移動記録があり、ズームが同じ時
    if (this.lastMovedLocation && this.map.getZoom() === 15) {
      const isSameLat = Math.abs(this.lastMovedLocation.lat - nextLat) < 0.0001 // 10m以内
      const isSameLng = Math.abs(this.lastMovedLocation.lng - nextLng) < 0.0001
      // 直前に移動した場所とほぼ同じなら、このメソッドをスキップ
      if (isSameLat && isSameLng) return
    }

    // 今回の移動先をメモしておく
    this.lastMovedLocation = { lat: nextLat, lng: nextLng }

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
    return `<img src="https://maps.googleapis.com/maps/api/streetview?size=640x480&heading=160&fov=120&location=${lat},${lng}&key=${this.apiKeyValue}" width="640" height="480" loading="lazy">`
  }
}
