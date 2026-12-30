import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/invoice.dart';
import '../models/pdf_layout_config.dart';
import '../services/pdf_service.dart';

class InvoicePreviewDialog extends StatefulWidget {
  final Invoice invoice;
  final PdfLayoutConfig? layout;

  const InvoicePreviewDialog({
    super.key,
    required this.invoice,
    this.layout,
  });

  @override
  State<InvoicePreviewDialog> createState() => _InvoicePreviewDialogState();
}

class _InvoicePreviewDialogState extends State<InvoicePreviewDialog> {
  bool _isPrinting = false;

  Future<void> _handlePrint() async {
    if (_isPrinting) return;
    setState(() => _isPrinting = true);
    try {
      await PdfService.printInvoice(widget.invoice, layout: widget.layout);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open print dialog: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.invoice.docType} #${widget.invoice.invoiceNumber}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ElevatedButton.icon(
              icon: _isPrinting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.print, size: 18),
              label: Text(_isPrinting ? 'Preparing...' : 'Print'),
              onPressed: _isPrinting ? null : _handlePrint,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: PdfPreview(
        build: (format) => PdfService.generateInvoicePdf(
          widget.invoice,
          layout: widget.layout,
        ),
        allowPrinting: false,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        dynamicLayout: false,
        pdfFileName: PdfService.suggestedPdfFileName(widget.invoice),
        actions: [
          PdfPreviewAction(
            icon: const Icon(Icons.save_alt),
            onPressed: (context, build, pageFormat) async {
              final savedPath = await PdfService.savePdfAs(
                widget.invoice,
                layout: widget.layout,
              );
              if (savedPath != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Saved PDF to:\n$savedPath'),
                    backgroundColor: Colors.teal.shade800,
                    duration: const Duration(seconds: 4),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
