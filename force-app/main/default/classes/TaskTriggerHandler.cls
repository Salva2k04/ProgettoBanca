public with sharing class TaskTriggerHandler {
    public static void updateAccount(List<Task> tasks)
    {
        Map<Id,Date> accountToDate= new Map<Id,Date>();
        for (Task t : tasks) {
            if(t.Status=='Completed' && t.WhatId != null && t.WhatId.getSobjectType()== Account.sObjectType)
                accountToDate.put(t.WhatId, Date.today());
                //System.debug('ciao sono temporaneo');
 }
        if(!accountToDate.isEmpty())
        {
            List<Account> accountToupdate=[SELECT Id FROM Account WHERE Id IN :accountToDate.keySet() ];
            for(Account acc: accountToupdate)
            {
                acc.LastInteractionDate__c=accountToDate.get(acc.id);
            }
            update accountToupdate;
        }
    }
    public static void primaDieliminazione(List<Task> tasks)
    {
        for(Task t: tasks)
          if(t.Status == 'Completed')
            t.addError('Impossibile eliminare interazione');
    }
}