# コンテナのポート確認
ps:
	docker-compose ps
# ログ
log:
	docker-compose logs
# 起動 だいぶ時間かかる時がある
build:
	docker-compose up --build -d
up:
	docker-compose up -d
# webpackを更新したらこれだけでいい
restart:
	docker-compose restart web
# 停止
stop:
	docker-compose stop
# 削除
down:
	docker-compose down
# 全削除
pr:
	docker system prune

# シェル ⇆ exit
bash:
	docker-compose run --rm web bash
# コンソール ⇆ exit
c:
	docker-compose exec web rails c
cs:
	docker-compose exec web rails c --sandbox
# mysql起動
db:
	docker-compose exec web rails db

# ルーティング
route:
	docker-compose exec web rails routes
routeu:
	docker-compose exec web rails routes | grep users
routep:
	docker-compose exec web rails routes | grep posts

m:
	docker-compose exec web rails db:migrate
# データの中身（テーブル）を削除
mr:
	docker-compose exec web rails db:schema:load
md:
	docker-compose exec web rails db:migrate:down VERSION=20220309035728
ms:
	docker-compose exec web rails db:migrate:status
# 開発環境
seed:
	docker-compose exec -e RAILS_ENV=development web rails db:seed:replant
# サンプル rails c ⇆ exit or cntrl + D
sample1:
	docker-compose exec web bin/rails runner '
		user = User.find_by!(email: 'example-26@traceur.org')
		user.posts.create!(
			address: '枇杷島',
			spot_quality: '悪い'
		)
		6.times do
			user.posts.create!(
				address: '栄生',
				spot_quality: '悪い'
			)
			user.posts.create!(
				address: '久屋大通',
				spot_quality: '普通'
			)
		end
	'
sample2:
	docker-compose exec web bin/rails runner '20.times { |i| User.create!(name: "鮫島 #{i + 1}", email: "samejima#{i + 1}@traceur.org", password: "parkour", password_confirmation: "parkour") }'



# 静的解析
rub:
	docker-compose exec web bundle exec rubocop
rubs:
	docker-compose exec web bundle exec rubocop db/seeds.rb
rubjs:
	docker-compose exec web bundle exec rubocop app/javascript/*
rub1:
	docker-compose exec web bundle exec rubocop app/controllers/*
rub2:
	docker-compose exec web bundle exec rubocop app/models/*

# テスト
rspec:
	docker-compose exec web bundle exec rspec
rspecr:
	docker-compose exec web bundle exec rspec spec/requests/users_spec.rb
rspecs:
	docker-compose exec web bundle exec rspec spec/system
rspecm:
	docker-compose exec web bundle exec rspec spec/models
rspech:
	docker-compose exec web bundle exec rspec spec/helpers


# -----------------------------------------------
# バージョン管理
p:
	git add .
	git commit -m "（マイグレーションのみ）複合インデックス（reviews・notificationsに各2つずつ）を追加・重複した単一インデックス7つ棚卸し"
	git push origin map
# ログ削除
	docker-compose down
	docker-compose up -d
# ▶︎GitHub上でプルリク開始 〜 マージ後
me:
	git co main
	git merge map
	git branch -d map
	git switch -c map
# ▶︎:wq 完了

# -----------------------------------------------
# slim をerbに変換 src/は消す slimは手動で削除せよ (バックアップ不可)
slim:
	docker-compose exec web bundle exec slimrb -e app/views/home_pages/aa.html.erb app/views/home_pages/aa.html.slim -d
