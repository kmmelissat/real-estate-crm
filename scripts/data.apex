// Datos de prueba ficticios: 3 proyectos, 18 unidades y 10 leads.
// Ejecutar: sf apex run --file scripts/data.apex

// --- Proyectos ---
List<Proyecto__c> projects = new List<Proyecto__c>{
    new Proyecto__c(Name = 'Torres del Valle', Ciudad__c = 'San Salvador', Pais__c = 'SV',
        Desarrolladora__c = 'Grupo Cuscatlán Desarrollos', Estado__c = 'Construcción',
        Imagen_URL__c = 'https://picsum.photos/seed/torres-del-valle/800/500'),
    new Proyecto__c(Name = 'Vista Volcanes', Ciudad__c = 'Ciudad de Guatemala', Pais__c = 'GT',
        Desarrolladora__c = 'Inmobiliaria Quetzal', Estado__c = 'Preventa',
        Imagen_URL__c = 'https://picsum.photos/seed/vista-volcanes/800/500'),
    new Proyecto__c(Name = 'Marea Azul Residences', Ciudad__c = 'Ciudad de Panamá', Pais__c = 'PA',
        Desarrolladora__c = 'Istmo Properties', Estado__c = 'Entregado',
        Imagen_URL__c = 'https://picsum.photos/seed/marea-azul/800/500')
};
insert projects;

// --- Unidades (6 por proyecto) ---
// Formato: nombre, habitaciones, baños, área m2, precio USD
List<List<Object>> sv = new List<List<Object>>{
    new List<Object>{ 'A-101', 1, 1, 52.5, 98000 },
    new List<Object>{ 'A-203', 2, 2, 78.0, 135000 },
    new List<Object>{ 'A-305', 2, 2, 82.3, 142500 },
    new List<Object>{ 'B-402', 3, 2, 105.0, 189000 },
    new List<Object>{ 'B-504', 3, 3, 118.7, 215000 },
    new List<Object>{ 'PH-601', 4, 3, 160.0, 320000 }
};
List<List<Object>> gt = new List<List<Object>>{
    new List<Object>{ 'V-01', 1, 1, 48.0, 89000 },
    new List<Object>{ 'V-02', 2, 1, 70.5, 125000 },
    new List<Object>{ 'V-03', 2, 2, 85.0, 149000 },
    new List<Object>{ 'V-04', 3, 2, 110.0, 198000 },
    new List<Object>{ 'V-05', 3, 3, 125.4, 235000 },
    new List<Object>{ 'V-06', 4, 4, 180.0, 349000 }
};
List<List<Object>> pa = new List<List<Object>>{
    new List<Object>{ 'M-1A', 1, 1, 60.0, 165000 },
    new List<Object>{ 'M-2B', 2, 2, 95.0, 245000 },
    new List<Object>{ 'M-3C', 2, 2, 102.5, 268000 },
    new List<Object>{ 'M-4D', 3, 3, 140.0, 395000 },
    new List<Object>{ 'M-5E', 3, 3, 155.0, 440000 },
    new List<Object>{ 'M-PH', 4, 4, 230.0, 720000 }
};
List<List<List<Object>>> allUnits = new List<List<List<Object>>>{ sv, gt, pa };

Set<Integer> soldIdx = new Set<Integer>{ 2, 4, 5, 9, 13, 16 };
List<Unidad__c> units = new List<Unidad__c>();
for (Integer p = 0; p < projects.size(); p++) {
    for (List<Object> u : allUnits[p]) {
        units.add(new Unidad__c(
            Name = (String) u[0],
            Proyecto__c = projects[p].Id,
            Habitaciones__c = (Integer) u[1],
            Banos__c = (Integer) u[2],
            Area_m2__c = (Decimal) u[3],
            Precio__c = (Integer) u[4],
            Disponible__c = !soldIdx.contains(units.size()), // unidades vendidas/reservadas
            Imagen_URL__c = 'https://picsum.photos/seed/' + projects[p].Name.toLowerCase().replace(' ', '-') + '-' + (String) u[0] + '/600/400'
        ));
    }
}
insert units;

// --- Leads ---
List<Lead> leads = new List<Lead>{
    new Lead(FirstName = 'Carlos', LastName = 'Mejía', Company = 'Particular', Email = 'carlos.mejia@example.com', Phone = '+503 7012 3456', Presupuesto__c = 140000),
    new Lead(FirstName = 'Ana', LastName = 'Rivas', Company = 'Particular', Email = 'ana.rivas@example.com', Phone = '+503 7123 4567', Presupuesto__c = 100000),
    new Lead(FirstName = 'José', LastName = 'Hernández', Company = 'Particular', Email = 'jose.hernandez@example.com', Phone = '+503 7234 5678', Presupuesto__c = 330000),
    new Lead(FirstName = 'María', LastName = 'López', Company = 'Particular', Email = 'maria.lopez@example.com', Phone = '+502 5012 3456', Presupuesto__c = 130000),
    new Lead(FirstName = 'Luis', LastName = 'Morales', Company = 'Particular', Email = 'luis.morales@example.com', Phone = '+502 5123 4567', Presupuesto__c = 200000),
    new Lead(FirstName = 'Sofía', LastName = 'Castillo', Company = 'Particular', Email = 'sofia.castillo@example.com', Phone = '+502 5234 5678', Presupuesto__c = 350000),
    new Lead(FirstName = 'Diego', LastName = 'Batista', Company = 'Particular', Email = 'diego.batista@example.com', Phone = '+507 6012 3456', Presupuesto__c = 250000),
    new Lead(FirstName = 'Valeria', LastName = 'Arosemena', Company = 'Particular', Email = 'valeria.arosemena@example.com', Phone = '+507 6123 4567', Presupuesto__c = 450000),
    new Lead(FirstName = 'Ricardo', LastName = 'Pinto', Company = 'Inversiones RP', Email = 'ricardo.pinto@example.com', Phone = '+507 6234 5678', Presupuesto__c = 750000),
    new Lead(FirstName = 'Gabriela', LastName = 'Cruz', Company = 'Particular', Email = 'gabriela.cruz@example.com', Phone = '+503 7345 6789', Presupuesto__c = 220000)
};
// Unidad de interés: índices de units elegidos para que encajen con el presupuesto
List<String> statuses = new List<String>{ 'Working - Contacted', 'Open - Not Contacted', 'Qualified', 'Working - Contacted', 'Qualified', 'Open - Not Contacted', 'Working - Contacted', 'Qualified', 'Qualified', 'Open - Not Contacted' };
List<String> ratings = new List<String>{ 'Warm', 'Cold', 'Hot', 'Warm', 'Hot', 'Hot', 'Hot', 'Hot', 'Hot', 'Warm' };
List<String> sources = new List<String>{ 'Web', 'Phone Inquiry', 'Partner Referral', 'Web', 'Web', 'Phone Inquiry', 'Partner Referral', 'Web', 'Partner Referral', 'Phone Inquiry' };
List<Integer> interest = new List<Integer>{ 1, 0, 5, 7, 9, 11, 13, 16, 17, 4 };
for (Integer i = 0; i < leads.size(); i++) {
    leads[i].Unidad_Interes__c = units[interest[i]].Id;
    leads[i].Status = statuses[i];
    leads[i].Rating = ratings[i];
    leads[i].LeadSource = sources[i];
}
insert leads;

// --- Visitas (agendadas, realizadas y canceladas) ---
// Nota: desactivar el flow Lead_Nuevo_Seguimiento antes de correr este script.
List<Visita__c> visits = new List<Visita__c>();
List<String> vStates = new List<String>{ 'Realizada', 'Agendada', 'Realizada', 'Agendada', 'Cancelada', 'Agendada', 'Realizada', 'Agendada' };
for (Integer i = 0; i < vStates.size(); i++) {
    visits.add(new Visita__c(
        Lead__c = leads[i].Id,
        Unidad__c = units[interest[i]].Id,
        Estado__c = vStates[i],
        Fecha__c = vStates[i] == 'Realizada' ? Date.today().addDays(-3 - i) : Date.today().addDays(2 + i)
    ));
}
insert visits;

System.debug('Creados: ' + projects.size() + ' proyectos, ' + units.size() + ' unidades, ' + leads.size() + ' leads, ' + visits.size() + ' visitas.');
