# frozen_string_literal: true

module Users
  class SessionsController < Devise::SessionsController
    # before_action :configure_sign_in_params, only: [:create]

    # GET /resource/sign_in
    # def new
    #   super
    # end

    # POST /resource/sign_in
    # def create
    #   super
    # end

    # DELETE /resource/sign_out
    # def destroy
    #   super
    # end

    # ゲストログイン routes User(M)
    def guest0_in
      guest_sign_in(User.guest0, 'ジェイポです')
    end

    def guest1_in
      guest_sign_in(User.guest1, 'ゲストユーザーとしてログインしました。')
    end

    def guest2_in
      guest_sign_in(User.guest2, 'Tim champion')
    end

    protected

    # フレンドリーフォワーディング
    def after_sign_in_path_for(resource_or_scope)
      stored_location_for(resource_or_scope) || super # Application(C)
    end

    private

    def guest_sign_in(user, message)
      sign_in user
      # Rails 7 (Turbo) では POST 後のリダイレクトに (303) が必須
      redirect_to user, status: :see_other, notice: message
    end

    # If you have extra params to permit, append them to the sanitizer.
    # def configure_sign_in_params
    #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
    # end
  end
end
