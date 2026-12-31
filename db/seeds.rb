# Carrega a Company Factory: organograma (ERP clássico), estatutos e um dia de ordens.
Company::Seeder.run!
puts "Company Factory semeada: #{Department.count} departamentos, #{Agent.count} agentes, #{WorkOrder.count} ordens."
