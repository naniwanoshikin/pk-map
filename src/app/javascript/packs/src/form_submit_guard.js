// フォームの二重送信防止（ボタンを無効化+ 「送信中...」にする）
// 送信中
document.addEventListener('submit', (event) => {
  // 箱全体 form_with
  const form = event.target;

  // 検索フォーム（GET）なら何もしない
  if (form.method === 'get') return;

  // すでに送信中なら、2回目をストップ
  if (form.dataset.submitting) {
    event.preventDefault(); // 送信取り消し
    return;
  }

  // 「送信中」の付箋を貼る
  form.dataset.submitting = 'true';

  // 送信ボタン f.submitとか
  const btn = form.querySelector('[type="submit"]');
  if (!btn) return;

  // 一瞬だけ遅らせて実行
  setTimeout(() => {
    // 送信ボタンを押せなく（無効化）
    btn.disabled = true;

    // INPUT型(f.submit "投稿")か、BUTTON型(f.button や button_to)
    if (btn.tagName === 'INPUT') {
      // 元の文字をメモ
      btn.dataset.originalText = btn.value;
      btn.value = '送信中...';
      // <input type="submit" value="送信中..." data-original-text="投稿" disabled>
    } else {
      btn.dataset.originalText = btn.innerHTML;
      btn.textContent = '送信中...';
    }
  }, 10);
});

// 送信後(エラーで戻った時含む)、後片付け
document.addEventListener('turbo:submit-end', (event) => {
  const form = event.target;
  // フォームに貼っていた、メモ「送信中」を剥がす
  delete form.dataset.submitting;

  const btn = form.querySelector('[type="submit"]');
  if (!btn) return;

  btn.disabled = false; // ロック解除
  if (btn.dataset.originalText) {
    if (btn.tagName === 'INPUT') {
      // 元の文字に戻す
      btn.value = btn.dataset.originalText;
    } else {
      btn.innerHTML = btn.dataset.originalText;
    }
    delete btn.dataset.originalText; // メモを解除
    // <input type="submit" value="投稿">
  }
});
