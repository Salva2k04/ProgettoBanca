trigger TaskTrigger on Task (
    before delete, 
    after insert, after update
    )
{

    switch on Trigger.operationType {
        when  BEFORE_DELETE{
            TaskTriggerHandler.primaDieliminazione(trigger.old);
          //  System.debug('siamo nel before delete');
        }
        when AFTER_UPDATE, AFTER_INSERT {
            TaskTriggerHandler.updateAccount(trigger.new);
            //System.debug('siamo nell'after insert e update');
        }
    }
}