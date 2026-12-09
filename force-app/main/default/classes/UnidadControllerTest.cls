@IsTest
private class UnidadControllerTest {

    @TestSetup
    static void setup() {
        List<Proyecto__c> projects = new List<Proyecto__c>{
            new Proyecto__c(Name = 'Proyecto A', Pais__c = 'SV'),
            new Proyecto__c(Name = 'Proyecto B', Pais__c = 'GT')
        };
        insert projects;
        insert new List<Unidad__c>{
            new Unidad__c(Name = 'A-1', Proyecto__c = projects[0].Id, Precio__c = 100000, Habitaciones__c = 2),
            new Unidad__c(Name = 'A-2', Proyecto__c = projects[0].Id, Precio__c = 200000, Habitaciones__c = 3),
            new Unidad__c(Name = 'B-1', Proyecto__c = projects[1].Id, Precio__c = 150000, Habitaciones__c = 3)
        };
    }

    @IsTest
    static void returnsAllWithoutFilters() {
        System.assertEquals(3, UnidadController.getUnidades(null, null, null).size());
    }

    @IsTest
    static void filtersByProject() {
        Id projectId = [SELECT Id FROM Proyecto__c WHERE Name = 'Proyecto A'].Id;
        System.assertEquals(2, UnidadController.getUnidades(projectId, null, null).size());
    }

    @IsTest
    static void filtersByMaxPriceAndBedrooms() {
        List<Unidad__c> byPrice = UnidadController.getUnidades(null, 150000, null);
        System.assertEquals(2, byPrice.size());
        System.assertEquals('A-1', byPrice[0].Name, 'Ordenado por precio ascendente');

        List<Unidad__c> byBedrooms = UnidadController.getUnidades(null, null, 3);
        System.assertEquals(2, byBedrooms.size());

        Id projectId = [SELECT Id FROM Proyecto__c WHERE Name = 'Proyecto B'].Id;
        System.assertEquals(1, UnidadController.getUnidades(projectId, 160000, 3).size());
        System.assertEquals(0, UnidadController.getUnidades(projectId, 100000, 3).size());
    }

    @IsTest
    static void getsUnitsByIds() {
        List<Unidad__c> all = [SELECT Id FROM Unidad__c LIMIT 2];
        List<Id> ids = new List<Id>{ all[0].Id, all[1].Id };
        System.assertEquals(2, UnidadController.getUnidadesByIds(ids).size());
        System.assertEquals(0, UnidadController.getUnidadesByIds(null).size());
        System.assertEquals(0, UnidadController.getUnidadesByIds(new List<Id>()).size());
    }

    @IsTest
    static void listsProjectsOrderedByName() {
        List<Proyecto__c> projects = UnidadController.getProyectos();
        System.assertEquals(2, projects.size());
        System.assertEquals('Proyecto A', projects[0].Name);
    }
}
