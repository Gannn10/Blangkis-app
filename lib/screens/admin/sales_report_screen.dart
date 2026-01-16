import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SalesReportScreen extends StatefulWidget {
  final bool isGlobal;
  const SalesReportScreen({super.key, required this.isGlobal});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _salesData = [];
  bool _isLoading = false;
  
  // Default: Filter bulan ini jika Periodik
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _fetchSales();
  }

  Future<void> _fetchSales() async {
    setState(() => _isLoading = true);
    try {
      var query = _supabase.from('pesanan').select();

      // Filter Tanggal
      if (!widget.isGlobal && _selectedDateRange != null) {
        // Tambahkan filter jam agar mencakup seluruh hari (00:00 - 23:59)
        final start = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day, 0, 0, 0);
        final end = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);
        
        query = query
            .gte('created_at', start.toIso8601String())
            .lte('created_at', end.toIso8601String());
      }

      final response = await query.order('created_at', ascending: false);

      setState(() {
        _salesData = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error Fetch: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.brown),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDateRange = picked);
      _fetchSales(); 
    }
  }

  Future<void> _exportToPDF() async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoExtraLight();
    
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Column(
          children: [
            pw.Header(level: 0, child: pw.Text(widget.isGlobal ? "Laporan Global" : "Laporan Periodik", style: pw.TextStyle(font: font, fontSize: 24))),
             if (_selectedDateRange != null && !widget.isGlobal)
              pw.Text("Periode: ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.end)}", style: pw.TextStyle(font: font, fontSize: 14)),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headers: ['Order ID', 'Tanggal', 'Status', 'Total'],
              data: _salesData.map((e) => [
                e['order_id'] ?? '-',
                DateFormat('dd/MM/yy').format(DateTime.parse(e['created_at'])),
                e['status'] ?? '-',
                NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(e['total_harga'] ?? 0)
              ]).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: font),
              cellStyle: pw.TextStyle(font: font),
            ),
          ],
        );
      },
    ));
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  Future<void> _exportToExcel() async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Laporan'];
    
    sheetObject.appendRow([TextCellValue('Order ID'), TextCellValue('Tanggal'), TextCellValue('Status'), TextCellValue('Total')]);

    for (var row in _salesData) {
      sheetObject.appendRow([
        TextCellValue(row['order_id'] ?? '-'),
        TextCellValue(row['created_at'] ?? '-'),
        TextCellValue(row['status'] ?? '-'),
        IntCellValue((row['total_harga'] as num).toInt())
      ]);
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = "${directory.path}/Laporan_${DateTime.now().millisecondsSinceEpoch}.xlsx";
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(excel.encode()!);
      
      Fluttertoast.showToast(msg: "Excel tersimpan!");
      OpenFile.open(path); 
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal export Excel: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isGlobal ? 'Laporan Global' : 'Laporan Periodik'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // --- BAGIAN HEADER TANGGAL (Hanya muncul di Laporan Periodik) ---
          if (!widget.isGlobal)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.brown.shade50,
                border: Border(bottom: BorderSide(color: Colors.brown.shade200)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Colors.brown),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Filter Periode:", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(
                          _selectedDateRange == null 
                              ? "Semua Waktu" 
                              : "${DateFormat('dd MMM yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.end)}",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _pickDateRange,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white),
                    child: const Text("Ubah"),
                  )
                ],
              ),
            ),

          // --- LIST DATA ---
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _salesData.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey),
                            SizedBox(height: 10),
                            Text("Tidak ada transaksi pada periode ini."),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _salesData.length,
                        itemBuilder: (context, i) {
                          final data = _salesData[i];
                          final status = data['status'] ?? 'pending';
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: status == 'settlement' || status == 'success' ? Colors.green.shade100 : Colors.orange.shade100,
                                child: Icon(
                                  status == 'settlement' || status == 'success' ? Icons.check : Icons.access_time,
                                  color: status == 'settlement' || status == 'success' ? Colors.green : Colors.orange,
                                ),
                              ),
                              title: Text(data['order_id'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(data['created_at']))),
                              trailing: Text(
                                NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(data['total_harga'] ?? 0),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
                              ),
                            ),
                          );
                        },
                      ),
          ),
          
          // --- TOMBOL EXPORT ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black12, offset: Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _salesData.isEmpty ? null : _exportToPDF,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("PDF"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _salesData.isEmpty ? null : _exportToExcel,
                    icon: const Icon(Icons.table_view),
                    label: const Text("Excel"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}