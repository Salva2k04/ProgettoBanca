import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class LoanCalculator extends LightningElement {

    loanAmount;
    interestRate;
    durationMonths;
    monthlyPayment;

    handleLoanAmountChange(event) {
        this.loanAmount = Number(event.target.value);
    }

    handleInterestRateChange(event) {
        this.interestRate = Number(event.target.value);
    }

    handleDurationMonthsChange(event) {
        this.durationMonths = Number(event.target.value);
    }

    calculateInstallment() {

        if (
            !this.loanAmount ||
            !this.interestRate ||
            !this.durationMonths
        ) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Errore',
                    message: 'Compilare tutti i campi prima di effettuare il calcolo.',
                    variant: 'error'
                })
            );
            return;
        }

        const monthlyRate = (this.interestRate / 100) / 12;
        const months = this.durationMonths;

        this.monthlyPayment =
            (
                this.loanAmount *
                monthlyRate *
                Math.pow(1 + monthlyRate, months)
            ) /
            (
                Math.pow(1 + monthlyRate, months) - 1
            );

        this.monthlyPayment =
            this.monthlyPayment.toFixed(2);
    }
}