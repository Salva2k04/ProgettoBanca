trigger LoanRequestTrigger on LoanRequest__c (after update) 
{

    switch on Trigger.operationType{
        when AFTER_UPDATE {
            LoanRequestTriggerHandler.handleAfterUpdate(trigger.new,trigger.oldMap);
        }
    }
}