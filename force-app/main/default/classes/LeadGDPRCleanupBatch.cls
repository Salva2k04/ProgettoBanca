/**
 * Classe Batch Apex progettata per la pulizia dei dati in conformità con il GDPR.
 * Implementa 'Database.Batchable' per elaborare milioni di record in modo asincrono a blocchi (vincendo i limiti di memoria).
 * Implementa 'Schedulable' per permettere a Salesforce di avviare questa classe automaticamente a orari pianificati.
 */
public class LeadGDPRCleanupBatch implements Database.Batchable<sObject>, Schedulable {

    // =========================================================================
    // SEZIONE 1: INTERFACCIA SCHEDULABLE (Pianificazione)
    // =========================================================================
    
    /**
     * Questo metodo appartiene all'interfaccia 'Schedulable'.
     * Viene invocato automaticamente dal motore di Salesforce all'ora stabilita dalla pianificazione.
     */
    public void execute(SchedulableContext sc) {
        // Istanziarmo nuovamente la classe per utilizzarla nel contesto Batch
        LeadGDPRCleanupBatch batchJob = new LeadGDPRCleanupBatch();
        
        // Avviamo il Batch asincrono. Il secondo parametro (200) definisce lo "Scope",
        // ovvero quanti record verranno passati al metodo execute() ad ogni ciclo.
        Database.executeBatch(batchJob, 200);
    }

    // =========================================================================
    // SEZIONE 2: INTERFACCIA BATCHABLE (Elaborazione Massiva)
    // =========================================================================

    /**
     * METODO 1: START (Inizio del Batch)
     * Viene eseguito una sola volta all'inizio. Raccoglie tutti gli ID o i record da elaborare.
     * Utilizziamo QueryLocator perché permette di bypassare il limite standard di 50.000 record
     * delle query SOQL, consentendo di recuperare fino a 50 milioni di record.
     */
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Selezioniamo i Lead che hanno lo status 'Dead' (non convertiti/obsoleti)
        // e che sono stati creati più di un anno fa (365 giorni) rispetto a oggi.
        // LAST_N_DAYS è un data-literal nativo di Salesforce molto comodo.
        return Database.getQueryLocator([
            SELECT Id 
            FROM Lead 
            WHERE Status = 'Dead' 
            AND CreatedDate < LAST_N_DAYS:365
        ]);
    }

    /**
     * METODO 2: EXECUTE (Elaborazione dei singoli blocchi)
     * Questo metodo viene eseguito più volte in modo ciclico.
     * Se nello 'start' abbiamo trovato 1000 record e lo scope è 200, questo metodo
     * verrà eseguito esattamente 5 volte (1000 / 200 = 5 transazioni separate).
     * Ogni esecuzione ha i suoi Governor Limits azzerati!
     */
    public void execute(Database.BatchableContext bc, List<Lead> scope) {
        // Controlliamo per sicurezza che la lista ricevuta (scope) non sia vuota
        if (scope != null && !scope.isEmpty()) {
            try {
                // Eseguiamo la DML di cancellazione sul blocco corrente di record (max 200).
                // Questa operazione sposta i Lead nel Cestino (Recycle Bin) di Salesforce.
                delete scope;
                
                // OPZIONALE MA CONSIGLIATO PER IL GDPR: 
                // Per conformità totale, svuotiamo immediatamente il Cestino in modo che i dati
                // vengano eliminati definitivamente dai server senza aspettare i 15 giorni standard.
                DataBase.emptyRecycleBin(scope);
                
            } catch (DmlException e) {
                // In caso di errore (es. record bloccati da altri processi), intercettiamo l'errore
                System.debug('Errore critico durante la cancellazione massiva GDPR: ' + e.getMessage());
            }
        }
    }

    /**
     * METODO 3: FINISH (Fase di chiusura)
     * Viene eseguito una sola volta alla fine, dopo che TUTTI i blocchi del metodo 'execute'
     * sono stati lavorati con successo. Utile per inviare email di riepilogo o scrivere log.
     */
    public void finish(Database.BatchableContext bc) {
        // Stampiamo nei log di sistema la conferma dell'avvenuta pulizia
        System.debug('Operazione completata: Il Batch di pulizia GDPR ha terminato l\'elaborazione.');
    }
}