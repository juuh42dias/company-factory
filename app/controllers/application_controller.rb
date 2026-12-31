class ApplicationController < ActionController::Base
  helper_method :current_company

  private

  def current_company
    @current_company ||= Organization.current
  end
end
