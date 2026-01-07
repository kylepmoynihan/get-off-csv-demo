import { LightningElement, track } from 'lwc';
import processCSV from '@salesforce/apex/CSVParserController.processCSV';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CsvUploader extends LightningElement {
    @track fileName = '';
    @track isLoading = false;
    @track successMessage = '';
    @track errorMessage = '';

    handleDragOver(event) {
        event.preventDefault();
        event.dataTransfer.dropEffect = 'copy';
    }

    handleDragEnter(event) {
        event.preventDefault();
        event.target.classList.add('drag-over');
    }

    handleDragLeave(event) {
        event.preventDefault();
        event.target.classList.remove('drag-over');
    }

    handleDrop(event) {
        event.preventDefault();
        event.stopPropagation();
        event.target.classList.remove('drag-over');

        const files = event.dataTransfer.files;
        if (files.length > 0) {
            this.processFile(files[0]);
        }
    }

    handleUploadFinished(event) {
        // This is called when using the file upload button
        const uploadedFiles = event.detail.files;
        if (uploadedFiles.length > 0) {
            // Get the file from the upload component's documentId
            // For direct file processing, we need to use the dropped file instead
            // Note: lightning-file-upload stores files in Salesforce, which isn't ideal for CSV parsing
            // We'll handle this via drag-drop primarily
        }
    }

    processFile(file) {
        if (!file.name.endsWith('.csv')) {
            this.showError('Please upload a CSV file.');
            return;
        }

        this.fileName = file.name;
        this.isLoading = true;
        this.successMessage = '';
        this.errorMessage = '';

        const reader = new FileReader();

        reader.onload = (e) => {
            const csvContent = e.target.result;
            this.parseCSV(csvContent);
        };

        reader.onerror = () => {
            this.showError('Error reading file.');
            this.isLoading = false;
        };

        reader.readAsText(file);
    }

    parseCSV(csvContent) {
        processCSV({ csvContent: csvContent })
            .then(result => {
                this.isLoading = false;
                this.successMessage = result;
                this.showToast('Success!', result, 'success');
            })
            .catch(error => {
                this.isLoading = false;
                const errorMsg = error.body ? error.body.message : 'Unknown error occurred';
                this.errorMessage = errorMsg;
                this.showToast('Error', errorMsg, 'error');
            });
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }

    showError(message) {
        this.errorMessage = message;
        this.showToast('Error', message, 'error');
    }
}
