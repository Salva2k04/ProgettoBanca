public with sharing class LoanRequestTriggerHandler {

    private static final String STATUS_APPROVED = 'Approved';
    private static final String TASK_STATUS_COMPLETED = 'Completed';
    private static final String AUTO_CLOSE_NOTE = 'Chiuso automaticamente per approvazione pratica';

    public static void handleAfterUpdate(List<LoanRequest__c> newList, Map<Id, LoanRequest__c> oldMap) {

        Set<Id> approvedLoanRequestIds = new Set<Id>();

        for (LoanRequest__c newRecord : newList) {
            LoanRequest__c oldRecord = oldMap.get(newRecord.Id);

            Boolean hasTransitionedToApproved =
                newRecord.Status__c == STATUS_APPROVED &&
                oldRecord.Status__c != STATUS_APPROVED;

            if (hasTransitionedToApproved) {
                approvedLoanRequestIds.add(newRecord.Id);
            }
        }

        if (!approvedLoanRequestIds.isEmpty()) {
            closeRelatedOpenTasks(approvedLoanRequestIds);
        }
    }
    private static void closeRelatedOpenTasks(Set<Id> loanRequestIds) {

        List<Task> tasksToClose = [
            SELECT Id, Status, Description
            FROM Task
            WHERE WhatId IN :loanRequestIds
              AND Status != :TASK_STATUS_COMPLETED
        ];

        if (tasksToClose.isEmpty()) {
            return;
        }

        for (Task t : tasksToClose) {
            t.Status = TASK_STATUS_COMPLETED;
            t.Description = AUTO_CLOSE_NOTE;
        }
        Database.SaveResult[] results = Database.update(tasksToClose, false);

        logFailures(results, tasksToClose);
    }

    private static void logFailures(Database.SaveResult[] results, List<Task> tasksToClose) {
        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                for (Database.Error err : results[i].getErrors()) {
                    System.debug(LoggingLevel.ERROR,
                        'Errore aggiornamento Task Id=' + tasksToClose[i].Id +
                        ' | ' + err.getStatusCode() + ': ' + err.getMessage());
                }
            }
        }
    }
}