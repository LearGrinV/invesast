import 'dart:io';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final _db = DatabaseService();
  bool _isExporting = false;

  Future<void> _exportToExcel() async {
    setState(() => _isExporting = true);
    try {
      final products = _db.getAllProducts();
      final excel = Excel.createExcel();
      final sheet = excel['Inventario'];

      // Headers
      final headers = [
        'Nombre',
        'Descripción',
        'Núm. Serie Empresarial',
        'Núm. Serie Producto',
        'Clasificación',
        'Lugar de Almacenamiento',
        'Creado',
        'Actualizado',
      ];

      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#A8D5A2'),
          fontColorHex: ExcelColor.fromHexString('#1A3A1A'),
        );
      }

      // Data rows
      for (int row = 0; row < products.length; row++) {
        final p = products[row];
        final classificationName = p.classificationId != null
            ? _db.getClassification(p.classificationId!)?.name ?? ''
            : '';
        final locationName = p.storageLocationId != null
            ? _db.getLocation(p.storageLocationId!)?.name ?? ''
            : '';

        final data = [
          p.name,
          p.description,
          p.enterpriseSerialNumber,
          p.productSerialNumber ?? '',
          classificationName,
          locationName,
          _formatDate(p.createdAt),
          _formatDate(p.updatedAt),
        ];

        for (int i = 0; i < data.length; i++) {
          final cell = sheet.cell(
              CellIndex.indexByColumnRow(
                  columnIndex: i, rowIndex: row + 1));
          cell.value = TextCellValue(data[i]);
        }
      }

      // Auto-adjust column widths
      for (int i = 0; i < 8; i++) {
        sheet.setColumnWidth(i, 20);
      }

      final fileBytes = excel.encode();
      if (fileBytes == null) throw Exception('Error al generar Excel');

      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/inventario_invesast_${DateTime.now().millisecondsSinceEpoch}.xlsx');
      await file.writeAsBytes(fileBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Inventario Invesast',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Excel exportado correctamente'),
            backgroundColor: AppColors.lightGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: AppColors.lightRed,
          ),
        );
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _exportToPdf() async {
    setState(() => _isExporting = true);
    try {
      final products = _db.getAllProducts();
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          header: (pw.Context ctx) => pw.Text(
            'Inventario Invesast',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green700,
            ),
          ),
          footer: (pw.Context ctx) => pw.Text(
            'Página ${ctx.pageNumber}',
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey,
            ),
            textAlign: pw.TextAlign.center,
          ),
          build: (context) => [
            pw.SizedBox(height: 16),
            pw.Text(
              'Total de productos: ${products.length}',
              style: pw.TextStyle(
                fontSize: 13,
                color: PdfColors.grey700,
              ),
            ),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.green700,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
              },
              headers: [
                'Nombre',
                'Serie Empresarial',
                'Clasificación',
                'Ubicación',
              ],
              data: products.map((p) {
                final classificationName = p.classificationId != null
                    ? _db.getClassification(p.classificationId!)?.name ?? ''
                    : '—';
                final locationName = p.storageLocationId != null
                    ? _db.getLocation(p.storageLocationId!)?.name ?? ''
                    : '—';
                return [
                  p.name,
                  p.enterpriseSerialNumber,
                  classificationName,
                  locationName,
                ];
              }).toList(),
              border: const pw.TableBorder(
                horizontalInside: pw.BorderSide(
                    color: PdfColors.grey300, width: 0.5),
                verticalInside: pw.BorderSide(
                    color: PdfColors.grey300, width: 0.5),
              ),
            ),
          ],
        ),
      );

      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename:
            'inventario_invesast_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF exportado correctamente'),
            backgroundColor: AppColors.lightGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar PDF: $e'),
            backgroundColor: AppColors.lightRed,
          ),
        );
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exportar Datos'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            // Info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.lightGreen, width: 0.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: Color(0xFF1A3A1A)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Exporta el listado completo de productos inventariados en formato Excel o PDF.',
                      style: TextStyle(
                        fontSize: 13,
                        color: const Color(0xFF1A3A1A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Excel button
            _buildExportButton(
              icon: Icons.table_chart_outlined,
              title: 'Exportar a Excel',
              subtitle: 'Formato .xlsx compatible con hojas de cálculo',
              color: const Color(0xFF1A6B3A),
              onTap: _isExporting ? null : _exportToExcel,
            ),
            const SizedBox(height: 16),

            // PDF button
            _buildExportButton(
              icon: Icons.picture_as_pdf_outlined,
              title: 'Exportar a PDF',
              subtitle: 'Formato .pdf listo para compartir',
              color: const Color(0xFF8B3A3A),
              onTap: _isExporting ? null : _exportToPdf,
            ),

            if (_isExporting) ...[
              const SizedBox(height: 32),
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      color: AppColors.lightGreen,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Generando archivo...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExportButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
