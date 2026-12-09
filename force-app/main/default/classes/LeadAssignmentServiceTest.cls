@IsTest
private class LeadAssignmentServiceTest {

    @TestSetup
    static void setup() {
        // Independiente del idioma de la org: perfil estándar sin permisos de administrador
        Id profileId = [
            SELECT Id FROM Profile
            WHERE UserType = 'Standard' AND PermissionsCustomizeApplication = false AND PermissionsModifyAllData = false
            ORDER BY Name LIMIT 1
        ].Id;
        Id permSetId = [SELECT Id FROM PermissionSet WHERE Name = 'CRM_Inmobiliario' LIMIT 1].Id;

        List<User> users = new List<User>();
        for (Integer i = 1; i <= 4; i++) {
            users.add(buildUser('agent' + i, profileId, i != 4)); // el 4 es inactivo
        }
        insert users;

        List<PermissionSetAssignment> assignments = new List<PermissionSetAssignment>();
        for (User u : users) {
            assignments.add(new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = permSetId));
        }
        insert assignments;
    }

    @IsTest
    static void assignsToUserWithFewestOpenLeads() {
        List<User> agents = activeAgents();
        LeadAssignmentService.poolOverride = new Map<Id, User>(agents).keySet();

        // Agentes 0 y 1 con 2 leads abiertos cada uno, agente 2 con 0
        List<Lead> seed = buildLeads(4);
        insert seed;
        seed[0].OwnerId = agents[0].Id;
        seed[1].OwnerId = agents[0].Id;
        seed[2].OwnerId = agents[1].Id;
        seed[3].OwnerId = agents[1].Id;
        update seed;

        Lead fresh = buildLeads(1)[0];
        Test.startTest();
        insert fresh;
        Test.stopTest();

        System.assertEquals(agents[2].Id, [SELECT OwnerId FROM Lead WHERE Id = :fresh.Id].OwnerId);
    }

    @IsTest
    static void bulkInsertBalancesLoadAndSkipsInactiveUsers() {
        List<User> agents = activeAgents();
        User inactive = [SELECT Id FROM User WHERE Username LIKE 'agent4%' LIMIT 1];
        Set<Id> pool = new Set<Id>(new Map<Id, User>(agents).keySet());
        pool.add(inactive.Id);
        LeadAssignmentService.poolOverride = pool;

        Test.startTest();
        insert buildLeads(200);
        Test.stopTest();

        Map<Id, Integer> counts = new Map<Id, Integer>();
        for (AggregateResult ar : [SELECT OwnerId o, COUNT(Id) c FROM Lead GROUP BY OwnerId]) {
            counts.put((Id) ar.get('o'), (Integer) ar.get('c'));
        }
        System.assertEquals(null, counts.get(inactive.Id), 'El usuario inactivo no debe recibir leads');
        for (User u : agents) {
            Integer c = counts.get(u.Id);
            System.assert(c >= 66 && c <= 67, 'Reparto desbalanceado: ' + c);
        }
    }

    @IsTest
    static void keepsOwnerWhenPoolIsEmpty() {
        LeadAssignmentService.poolOverride = new Set<Id>();
        Lead l = buildLeads(1)[0];
        insert l;
        System.assertEquals(UserInfo.getUserId(), [SELECT OwnerId FROM Lead WHERE Id = :l.Id].OwnerId);
    }

    @IsTest
    static void handlesNullAndEmptyInput() {
        LeadAssignmentService.assign(null);
        LeadAssignmentService.assign(new List<Lead>());
        System.assertEquals(0, [SELECT COUNT() FROM Lead]);
    }

    private static List<User> activeAgents() {
        return [SELECT Id FROM User WHERE Username LIKE 'agent_@leadtest.example.com' AND IsActive = true ORDER BY Id];
    }

    private static User buildUser(String alias, Id profileId, Boolean active) {
        return new User(
            Alias = alias, Username = alias + '@leadtest.example.com', Email = alias + '@leadtest.example.com',
            LastName = alias, ProfileId = profileId, IsActive = active,
            TimeZoneSidKey = 'America/El_Salvador', LocaleSidKey = 'es_SV',
            EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US'
        );
    }

    private static List<Lead> buildLeads(Integer n) {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < n; i++) {
            leads.add(new Lead(LastName = 'Prueba ' + i, Company = 'Particular'));
        }
        return leads;
    }
}
