Rails.application.routes.draw do
  root "dashboard#show"

  get "departamentos", to: "departments#index", as: :departments
  get "departamentos/:code", to: "departments#show", as: :department
  get "departamentos/:code/maquina-de-vendas", to: "sales_machines#show", as: :department_sales_machine

  get "ordens", to: "work_orders#index", as: :work_orders
  get "ordens/nova", to: "work_orders#new", as: :new_work_order
  post "ordens", to: "work_orders#create"
  get "ordens/:code", to: "work_orders#show", as: :work_order
  post "ordens/:code/transicao", to: "work_orders#transition", as: :transition_work_order

  get "politicas", to: "pages#policies", as: :policies
end
