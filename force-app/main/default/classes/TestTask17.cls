@isTest
private class TestTask17 {
        @isTest
    static void testTaskTriggerHandler() {
        // 1. Setup dati
        Id personAccountRtId = Schema.SObjectType.Account
            .getRecordTypeInfosByDeveloperName()
            .get('PersonAccount')
            .getRecordTypeId();
        Account acc = new Account(FirstName = 'Test Account',LastName='cognome test', RecordTypeId= personAccountRtId);
        insert acc;

        Task t = new Task(
            Subject = 'Task di prova',
            WhatId = acc.Id,
            Status = 'Not Started'
        );
        insert t;

        // 2. Test Scenario Positivo (Aggiornamento Account)
        Test.startTest();
        t.Status = 'Completed';
        update t;
        Test.stopTest();

        Account updatedAcc = [SELECT LastInteractionDate__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals(Date.today(), updatedAcc.LastInteractionDate__c, 'La data deve essere aggiornata a oggi');

        // 3. Test Scenario Eccezione (Blocco cancellazione)
        try {
            delete t;
            System.assert(false, 'Il metodo primaDieliminazione doveva sollevare un errore');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Impossibile eliminare interazione'), 'Messaggio di errore non corretto');
        }
    }
}